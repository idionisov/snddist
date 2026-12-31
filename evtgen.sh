package: EvtGen
version: "%(tag_basename)s"
tag: R02-02-03
source: https://gitlab.cern.ch/evtgen/evtgen
requires:
  - HepMC3
  - pythia
  - Tauolapp
  - PHOTOSPP
env:
  EVTGENDATA: "$EVTGEN_ROOT/share/EvtGen"
build_requires:
  - CMake
  - alibuild-recipe-tools
---
#!/bin/sh

# Pinned to the newest EvtGen 2.x on purpose. EvtGen R03 changed its API
# (EvtRandomEngine gained pure virtual setSeed()/lastSeed(), and
# EvtDecayTable::getInstance() returns a reference), but Pythia's
# Pythia8Plugins/EvtGen.h (still in 8.319), which sndsw's FixedTargetGenerator
# uses, is written for EvtGen 2.x and does not compile against R03.

# Detect dependency paths from config tools when *_ROOT vars are not set
: "${PYTHIA_ROOT:=$(pythia8-config --prefix 2>/dev/null)}"

rsync -a $SOURCEDIR/* .

cmake $SOURCEDIR -DCMAKE_INSTALL_PREFIX=$INSTALLROOT \
      -DCMAKE_INSTALL_LIBDIR=lib \
      -DEVTGEN_HEPMC3=ON \
      ${HEPMC3_ROOT:+-DHEPMC3_ROOT_DIR=$HEPMC3_ROOT} \
      -DEVTGEN_PYTHIA=ON \
      ${PYTHIA_ROOT:+-DPYTHIA8_ROOT_DIR=$PYTHIA_ROOT} \
      -DEVTGEN_PHOTOS=ON \
      ${PHOTOSPP_ROOT:+-DPHOTOSPP_ROOT_DIR=$PHOTOSPP_ROOT} \
      -DEVTGEN_TAUOLA=ON \
      ${TAUOLAPP_ROOT:+-DTAUOLAPP_ROOT_DIR=$TAUOLAPP_ROOT} \
      -DEVTGEN_SUPPRESS_DEPRECATION_WARNINGS=ON \
      -DCMAKE_CXX_STANDARD=$CMAKE_CXX_STANDARD
make ${JOBS:+-j$JOBS} install


TARGETS_CMAKE="$INSTALLROOT/share/EvtGen/cmake/EvtGenTargets.cmake"
if [ -f "$TARGETS_CMAKE" ]; then
    [ -n "$HEPMC3_ROOT" ]   && sed -i "s|${HEPMC3_ROOT}|\$ENV{HEPMC3_ROOT}|g"     "$TARGETS_CMAKE"
    [ -n "$PYTHIA_ROOT" ]   && sed -i "s|${PYTHIA_ROOT}|\$ENV{PYTHIA_ROOT}|g"     "$TARGETS_CMAKE"
    [ -n "$PHOTOSPP_ROOT" ] && sed -i "s|${PHOTOSPP_ROOT}|\$ENV{PHOTOSPP_ROOT}|g" "$TARGETS_CMAKE"
    [ -n "$TAUOLAPP_ROOT" ] && sed -i "s|${TAUOLAPP_ROOT}|\$ENV{TAUOLAPP_ROOT}|g" "$TARGETS_CMAKE"
fi

# Modulefile
mkdir -p "$INSTALLROOT/etc/modulefiles"
alibuild-generate-module --lib > "$INSTALLROOT/etc/modulefiles/$PKGNAME"
cat >> "$INSTALLROOT/etc/modulefiles/$PKGNAME" <<EoF
setenv EVTGENDATA \$PKG_ROOT/share/EvtGen
EoF
