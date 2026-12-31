package: ROOT
version: "%(tag_basename)s"
tag: v6-42-02
source: https://github.com/root-project/root
requires:
  - GSL
  - opengl
  - Xdevel
  - FreeType
  - Python-modules
  - zlib
  - lzma
  - zstd
  - libxml2
  - libpng
  - OpenSSL
  - XRootD
  - pythia
  - FFTW3
  - GCC-Toolchain
build_requires:
  - CMake
  - ninja
  - Python
  - alibuild-recipe-tools
env:
  ROOTSYS: "$ROOT_ROOT"
prepend_path:
  PYTHONPATH: "$ROOTSYS/lib"
incremental_recipe: |
  cmake --build . ${JOBS+-j$JOBS} --target install
  mkdir -p $INSTALLROOT/etc/modulefiles && rsync -a --delete etc/modulefiles/ $INSTALLROOT/etc/modulefiles
---
#!/bin/bash -e
unset ROOTSYS

# ROOT takes its C++ standard from CMAKE_CXX_STANDARD; the remaining global
# flags (-g in particular) make the LLVM build too heavy on small machines.
unset CXXFLAGS CFLAGS LDFLAGS

PYTHON_EXECUTABLE=$(python3 -c 'import sys; print(sys.executable)')

# Small dependencies that are not part of this recipe set are taken from
# ROOT's own builtins (ROOT >= 6.40 no longer falls back to them silently).
# Everything else comes from the aliBuild packages above or from the system
# (prefer_system: zlib, lzma, zstd, libpng, FreeType, OpenSSL, libxml2).
cmake "$SOURCEDIR"                                         \
  -G Ninja                                                 \
  -DCMAKE_BUILD_TYPE="$CMAKE_BUILD_TYPE"                   \
  -DCMAKE_INSTALL_PREFIX="$INSTALLROOT"                    \
  -DCMAKE_CXX_STANDARD="$CMAKE_CXX_STANDARD"               \
  -DCMAKE_C_COMPILER=gcc                                   \
  -DCMAKE_CXX_COMPILER=c++                                 \
  -DPython3_EXECUTABLE="$PYTHON_EXECUTABLE"                \
  -Dpyroot=ON                                              \
  -Dgdml=ON                                                \
  -Dgeombuilder=ON                                         \
  -Dhttp=ON                                                \
  -Dmathmore=ON                                            \
  -Dopengl=ON                                              \
  -Droofit=ON                                              \
  -Dsoversion=ON                                           \
  -Dssl=ON                                                 \
  -Dvdt=ON                                                 \
  -Dxml=ON                                                 \
  -Dxrootd=ON                                              \
  -DXRootD_ROOT="$XROOTD_ROOT"                             \
  ${PYTHIA_ROOT:+-Dpythia8=ON -DPYTHIA8_DIR="$PYTHIA_ROOT"} \
  -Dfftw3=ON                                               \
  ${FFTW3_ROOT:+-DFFTW_DIR="$FFTW3_ROOT"}                  \
  ${GSL_ROOT:+-DGSL_DIR="$GSL_ROOT"}                       \
  -Dcurl=OFF                                               \
  -Ddavix=OFF                                              \
  -Dfitsio=OFF                                             \
  -Dsqlite=OFF                                             \
  -Dtmva-pymva=OFF                                         \
  -Dbuiltin_civetweb=ON                                    \
  -Dbuiltin_ftgl=ON                                        \
  -Dbuiltin_gif=ON                                         \
  -Dbuiltin_gl2ps=ON                                       \
  -Dbuiltin_jpeg=ON                                        \
  -Dbuiltin_lz4=ON                                         \
  -Dbuiltin_nlohmannjson=ON                                \
  -Dbuiltin_tbb=ON                                         \
  -Dbuiltin_tiff=ON                                        \
  -Dbuiltin_vdt=ON                                         \
  -Dbuiltin_xxhash=ON                                      \
  -DCMAKE_PREFIX_PATH="$FREETYPE_ROOT;$GSL_ROOT;$ZLIB_ROOT;$LZMA_ROOT;$ZSTD_ROOT;$LIBPNG_ROOT;$OPENSSL_ROOT;$LIBXML2_ROOT;$FFTW3_ROOT;$XROOTD_ROOT"

FEATURES="pyroot xml ssl opengl http gdml mathmore fftw3 roofit soversion vdt
          ${PYTHIA_ROOT:+pythia8} xrootd"

# Check that the features we rely on are really enabled
bin/root-config --features
for FEATURE in $FEATURES; do
  bin/root-config --has-$FEATURE | grep -q yes || { echo "ROOT feature $FEATURE is missing"; exit 1; }
done

cmake --build . ${JOBS+-j$JOBS} --target install

# Modulefile
mkdir -p etc/modulefiles
alibuild-generate-module --bin --lib > etc/modulefiles/$PKGNAME
cat >> etc/modulefiles/$PKGNAME <<EoF
setenv ROOT_RELEASE \$version
setenv ROOT_BASEDIR \$::env(BASEDIR)/$PKGNAME
setenv ROOTSYS \$PKG_ROOT
prepend-path PYTHONPATH \$PKG_ROOT/lib
EoF
mkdir -p $INSTALLROOT/etc/modulefiles && rsync -a --delete etc/modulefiles/ $INSTALLROOT/etc/modulefiles
