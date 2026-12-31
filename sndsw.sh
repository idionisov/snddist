package: sndsw
version: master
source: https://github.com/SND-LHC/sndsw
tag: master
requires:
  - generators
  - simulation
  - FairRoot
  - FairLogger
  - fmt
  - GENIE
  - GEANT4
  - PHOTOSPP
  - EvtGen
  - ROOT
  - ROOTEGPythia6
  - VMC
  - alpaca
  - XRootD
  - boost
  - Python-modules
build_requires:
  - CMake
  - FairCMakeModules
  - alibuild-recipe-tools
incremental_recipe: |
  #!/bin/bash -e
  export CPATH="$ROOTEGPYTHIA6_ROOT/include${CPATH:+:$CPATH}"
  export LIBRARY_PATH="$ROOTEGPYTHIA6_ROOT/lib${LIBRARY_PATH:+:$LIBRARY_PATH}"
  rsync -ar $SOURCEDIR/ $INSTALLROOT/
  cmake --build . ${JOBS:+-j$JOBS} --target install
  rsync -a $BUILDDIR/bin $INSTALLROOT/
  # to be sure all header files are there
  rsync -a $INSTALLROOT/*/*.h $INSTALLROOT/include
  rsync -a $INSTALLROOT/genfit/core/include/*.h $INSTALLROOT/include
  # The hash is stored in the modulefile at full builds; refresh it here
  SNDSW_HASH=$(git -C "$SOURCEDIR" rev-parse HEAD)
  mkdir -p $INSTALLROOT/etc/modulefiles && rsync -a --delete etc/modulefiles/ $INSTALLROOT/etc/modulefiles
  sed -i "s|^setenv SNDSW_HASH .*|setenv SNDSW_HASH $SNDSW_HASH|" $INSTALLROOT/etc/modulefiles/$PKGNAME
---
#!/bin/bash -e

# Making sure people do not have SIMPATH set when they build fairroot.
# Unfortunately SIMPATH seems to be hardcoded in a bunch of places in
# fairroot, so this really should be cleaned up in FairRoot itself for
# maximum safety.
unset SIMPATH

# TPythia6 (ROOT < 6.32 had it built in) now comes from ROOTEGPythia6. sndsw's
# CMake does not look for it, so make its header and library visible to the
# compiler and linker.
export CPATH="$ROOTEGPYTHIA6_ROOT/include${CPATH:+:$CPATH}"
export LIBRARY_PATH="$ROOTEGPYTHIA6_ROOT/lib${LIBRARY_PATH:+:$LIBRARY_PATH}"

rsync -a $SOURCEDIR/ $INSTALLROOT/

cmake $SOURCEDIR                                                 \
      -DFAIRBASE="$FAIRROOT_ROOT/share/fairbase"                 \
      -DFAIRROOTPATH="$FAIRROOTPATH"                             \
      -DFAIRROOT_INCLUDE_DIR="$FAIRROOT_ROOT/include"            \
      -DFAIRROOT_LIBRARY_DIR="$FAIRROOT_ROOT/lib"                \
      -DFAIRLOGGER_INCLUDE_DIR="$FAIRLOGGER_ROOT/include"        \
      -DFMT_INCLUDE_DIR="$FMT_ROOT/include"                      \
      -DFairCMakeModules_ROOT="$FAIRCMAKEMODULES_ROOT"           \
      -DCMAKE_CXX_FLAGS="$CXXFLAGS"                              \
      -DCMAKE_CXX_STANDARD="$CMAKE_CXX_STANDARD"                 \
      -DCMAKE_BUILD_TYPE=$CMAKE_BUILD_TYPE                       \
      -DROOT_DIR=$ROOT_ROOT                                      \
      -DHEPMC_DIR=$HEPMC_ROOT                                    \
      -DHEPMC_INCLUDE_DIR=$HEPMC_ROOT/include/HepMC              \
      -DEVTGEN_INCLUDE_DIR=$EVTGEN_ROOT/include                  \
      -DEVTGEN_LIBRARY_DIR=$EVTGEN_ROOT/lib                      \
      -DPYTHIA8_DIR=$PYTHIA_ROOT                                 \
      -DPYTHIA8_INCLUDE_DIR=$PYTHIA_ROOT/include                 \
      -DXROOTD_INCLUDE_DIR=$XROOTD_ROOT/include/xrootd           \
      -DGEANT4_ROOT=$GEANT4_ROOT                                 \
      -DGEANT4_INCLUDE_DIR=$GEANT4_ROOT/include/Geant4           \
      -DGEANT4_VMC_INCLUDE_DIR=$GEANT4_VMC_ROOT/include/geant4vmc \
      ${CMAKE_VERBOSE_MAKEFILE:+-DCMAKE_VERBOSE_MAKEFILE=ON}     \
      ${BOOST_ROOT:+-DBOOST_ROOT=$BOOST_ROOT}                    \
      -DCMAKE_INSTALL_PREFIX=$INSTALLROOT
cmake --build . ${JOBS:+-j$JOBS} --target install

rsync -a $BUILDDIR/bin $INSTALLROOT/
# to be sure all header files are there
rsync -a $INSTALLROOT/*/*.h $INSTALLROOT/include
rsync -a $INSTALLROOT/genfit/core/include/*.h $INSTALLROOT/include

#Get the current git hash
SNDSW_HASH=$(git -C "$SOURCEDIR" rev-parse HEAD)

# Modulefile
mkdir -p etc/modulefiles
alibuild-generate-module --bin --lib > etc/modulefiles/$PKGNAME
cat >> etc/modulefiles/$PKGNAME <<EoF
# Our environment
setenv EOSSHIP root://eospublic.cern.ch/
setenv SNDSW_ROOT \$PKG_ROOT
setenv FAIRSHIP \$PKG_ROOT
setenv FAIRSHIP_ROOT \$PKG_ROOT
setenv SNDSW_HASH $SNDSW_HASH
setenv FAIRSHIP_HASH $SNDSW_HASH
setenv VMCWORKDIR \$PKG_ROOT
setenv GEOMPATH \$PKG_ROOT/geometry
setenv CONFIG_DIR \$PKG_ROOT/gconfig
setenv GALGCONF \$PKG_ROOT/shipgen/genie_config
setenv FAIRLIBDIR \$PKG_ROOT/lib
prepend-path ROOT_INCLUDE_PATH \$PKG_ROOT/include
append-path ROOT_INCLUDE_PATH $GEANT4_ROOT/include
append-path ROOT_INCLUDE_PATH $GEANT4_ROOT/include/Geant4
append-path ROOT_INCLUDE_PATH $PYTHIA_ROOT/include
append-path ROOT_INCLUDE_PATH $PYTHIA_ROOT/include/Pythia8
append-path ROOT_INCLUDE_PATH $GEANT4_VMC_ROOT/include
append-path ROOT_INCLUDE_PATH $GEANT4_VMC_ROOT/include/geant4vmc
append-path ROOT_INCLUDE_PATH \$PKG_ROOT/genfit/core/include
prepend-path PYTHONPATH \$PKG_ROOT/python
append-path PYTHONPATH \$PKG_ROOT/shipLHC/scripts
append-path PYTHONPATH \$PKG_ROOT/shipLHC/rawData
EoF
mkdir -p $INSTALLROOT/etc/modulefiles && rsync -a --delete etc/modulefiles/ $INSTALLROOT/etc/modulefiles
