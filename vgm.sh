package: vgm
version: "%(tag_basename)s"
tag: "v5-5-2"
source: https://github.com/vmc-project/vgm.git
requires:
  - ROOT
  - GEANT4
  - XercesC
build_requires:
  - CMake
  - alibuild-recipe-tools
prefer_system_check: |
  #!/bin/bash -e
  [[ -v VGM_ROOT ]] && \
  ls $VGM_ROOT/include > /dev/null && \
  ls $VGM_ROOT/include/BaseVGM > /dev/null && \
  ls $VGM_ROOT/include/ClhepVGM > /dev/null && \
  ls $VGM_ROOT/include/Geant4GM > /dev/null && \
  ls $VGM_ROOT/include/RootGM > /dev/null && \
  ls $VGM_ROOT/include/VGM > /dev/null && \
  ls $VGM_ROOT/include/XmlVGM > /dev/null && \
  ls $VGM_ROOT/lib > /dev/null && \
  ls $VGM_ROOT/lib/libBaseVGM.a > /dev/null && \
  ls $VGM_ROOT/lib/libClhepVGM.a > /dev/null && \
  ls $VGM_ROOT/lib/libGeant4GM.a > /dev/null && \
  ls $VGM_ROOT/lib/libRootGM.a > /dev/null && \
  ls $VGM_ROOT/lib/libXmlVGM.a > /dev/null
---
#!/bin/bash -e
rsync -a --delete --exclude '**/.git' "$SOURCEDIR"/ "$BUILDDIR/src/"
# SND@LHC patch (was SND-LHC/vgm v5-0-snd): qualify ISolid in Geant4GM::MultiUnion
sed -i -e 's|virtual ISolid\* ConstituentSolid(G4int index) const;|virtual VGM::ISolid* ConstituentSolid(G4int index) const;|' \
       -e 's|#include "G4Transform3D.hh"|#include "G4Transform3D.hh"\n#include "G4Types.hh"|' \
  "$BUILDDIR/src/packages/Geant4GM/include/Geant4GM/solids/MultiUnion.h"
mkdir -p "$BUILDDIR/build" && cd "$BUILDDIR/build"
cmake "$BUILDDIR/src" \
  -DCMAKE_BUILD_TYPE=${CMAKE_BUILD_TYPE} \
  -DCMAKE_INSTALL_LIBDIR="lib"           \
  -DCMAKE_INSTALL_PREFIX="$INSTALLROOT"  \
  -DWITH_EXAMPLES=OFF                \
  -DWITH_TEST=OFF                     \
  ${XERCESC_ROOT:+-DXercesC_ROOT=$XERCESC_ROOT} \
  -DCMAKE_POLICY_DEFAULT_CMP0074=NEW \
  -DCMAKE_POLICY_DEFAULT_CMP0144=NEW \
  -DBUILD_SHARED_LIBS=OFF
#  ${XERCESC_ROOT:+-DXercesC_INCLUDE_DIR=$XERCESC_ROOT/include -DXercesC_LIBRARY=$XERCESC_ROOT/lib} \

make ${JOBS+-j $JOBS} install

# Modulefile
mkdir -p "$INSTALLROOT/etc/modulefiles"
alibuild-generate-module --lib > "$INSTALLROOT/etc/modulefiles/$PKGNAME"
cat >> "$INSTALLROOT/etc/modulefiles/$PKGNAME" <<EoF
setenv VGM_ROOT \$PKG_ROOT
EoF
