package: boost
version: "v1.93.0"
requires:
  - GCC-Toolchain
build_requires:
  - lzma
  - bz2
  - zlib
  - alibuild-recipe-tools
prepend_path:
  ROOT_INCLUDE_PATH: "$BOOST_ROOT/include"
---
#!/bin/bash -e
BOOST_VERSION=${PKGVERSION#v}
BOOST_TARBALL=boost_${BOOST_VERSION//./_}.tar.bz2
curl -fsSL -o "$BOOST_TARBALL" "https://archives.boost.io/release/$BOOST_VERSION/source/$BOOST_TARBALL"
tar xjf "$BOOST_TARBALL"
cd "boost_${BOOST_VERSION//./_}"

./bootstrap.sh --without-icu --with-toolset=gcc
./b2 -q                                              \
     ${JOBS+-j $JOBS}                                \
     --prefix="$INSTALLROOT"                         \
     --build-dir="$BUILDDIR/build-boost"             \
     --with-serialization                            \
     --with-program_options                          \
     --with-filesystem                               \
     --with-system                                   \
     --with-thread                                   \
     --with-chrono                                   \
     --with-date_time                                \
     --with-regex                                    \
     --with-iostreams                                \
     -sNO_ZSTD=1                                     \
     ${BZ2_ROOT:+-sBZIP2_INCLUDE="$BZ2_ROOT/include"}  \
     ${BZ2_ROOT:+-sBZIP2_LIBPATH="$BZ2_ROOT/lib"}      \
     ${ZLIB_ROOT:+-sZLIB_INCLUDE="$ZLIB_ROOT/include"} \
     ${ZLIB_ROOT:+-sZLIB_LIBPATH="$ZLIB_ROOT/lib"}     \
     ${LZMA_ROOT:+-sLZMA_INCLUDE="$LZMA_ROOT/include"} \
     ${LZMA_ROOT:+-sLZMA_LIBPATH="$LZMA_ROOT/lib"}     \
     toolset=gcc                                     \
     link=shared                                     \
     threading=multi                                 \
     variant=release                                 \
     cxxstd=${CXXSTD:-20}                            \
     install

# Modulefile
mkdir -p "$INSTALLROOT/etc/modulefiles"
alibuild-generate-module --bin --lib > "$INSTALLROOT/etc/modulefiles/$PKGNAME"
cat >> "$INSTALLROOT/etc/modulefiles/$PKGNAME" <<\EoF
prepend-path ROOT_INCLUDE_PATH $PKG_ROOT/include
EoF
