package: pythia
version: "%(tag_basename)s"
tag: pythia8319
source: https://gitlab.com/Pythia8/releases
requires:
  - lhapdf
  - HepMC
  - boost
build_requires:
  - alibuild-recipe-tools
env:
  PYTHIA8DATA: "$PYTHIA_ROOT/share/Pythia8/xmldoc"
  PYTHIA8: "$PYTHIA_ROOT"
---
#!/bin/bash -e
rsync -a --exclude '**/.git' $SOURCEDIR/ ./

# SND@LHC patch (was the SND-LHC/pythia8 sndsw-pythia8309 branch), needed by
# sndsw's FixedTargetGenerator: EvtGenDecays can reuse an existing EvtGen
# instance (which it then does not delete), and the plugin is not wrapped in
# namespace Pythia8 because sndsw forward-declares EvtGenDecays globally.
patch -p1 <<'PATCH'
--- a/include/Pythia8Plugins/EvtGen.h
+++ b/include/Pythia8Plugins/EvtGen.h
@@ -20,7 +20,7 @@
 #include "EvtGenBase/EvtDecayBase.hh"
 #include "EvtGenExternal/EvtExternalGenList.hh"
 
-namespace Pythia8 {
+using namespace Pythia8;
 
 //==========================================================================
 
@@ -90,13 +90,14 @@
 
   // Constructor.
   EvtGenDecays(Pythia *pythiaPtrIn, string decayFile, string particleDataFile,
+    EvtGen *evtPtr = 0,
     EvtExternalGenList *extPtrIn = 0, EvtAbsRadCorr *fsrPtrIn = 0,
     int mixing = 1, bool xml = false, bool limit = true,
     bool extUse = true, bool fsrUse = true);
 
   // Destructor.
   ~EvtGenDecays() {
-    if (evtgen) delete evtgen;
+    if (evtOwner && evtgen) delete evtgen;
     if (extOwner && extPtr) delete extPtr;
     if (fsrOwner && fsrPtr) delete fsrPtr;
   }
@@ -161,6 +162,7 @@
 
   // The EvtGen object.
   EvtGen *evtgen;
+  bool evtOwner{true};
 
   // Set of particle IDs to include and exclude decays with EvtGen.
   set<int> incIds, excIds;
@@ -220,10 +222,10 @@
 //   fsrUse:           flag to use radiative correction engine with EvtGen.
 
 EvtGenDecays::EvtGenDecays(Pythia *pythiaPtrIn, string decayFile,
-  string particleDataFile, EvtExternalGenList *extPtrIn,
+  string particleDataFile, EvtGen *evtPtr, EvtExternalGenList *extPtrIn,
   EvtAbsRadCorr *fsrPtrIn, int mixing, bool xml, bool limit,
   bool extUse, bool fsrUse) : extPtr(extPtrIn), fsrPtr(fsrPtrIn),
-  signalSuffix("_SIGNAL"), pythiaPtr(pythiaPtrIn), rndm(&pythiaPtr->rndm),
+  evtgen(evtPtr), evtOwner(evtPtr == 0), signalSuffix("_SIGNAL"), pythiaPtr(pythiaPtrIn), rndm(&pythiaPtr->rndm),
   updated(false) {
 
   // Initialize EvtGen.
@@ -237,8 +239,9 @@
   if (fsrPtr) fsrOwner = false;
   else {fsrOwner = true; fsrPtr = extPtr->getPhotosModel();}
   models = extPtr->getListOfModels();
-  evtgen = new EvtGen(decayFile.c_str(), particleDataFile.c_str(),
-    &rndm, fsrUse ? fsrPtr : 0, extUse ? &models : 0, mixing, xml);
+  if (!evtgen)
+    evtgen = new EvtGen(decayFile.c_str(), particleDataFile.c_str(),
+      &rndm, fsrUse ? fsrPtr : 0, extUse ? &models : 0, mixing, xml);
 
   // Get the Pythia decay limits.
   if (!pythiaPtr) return;
@@ -616,6 +619,6 @@
 
 //==========================================================================
 
-} // end namespace Pythia8
+// end namespace Pythia8
 
 #endif // end Pythia8_EvtGen_H
PATCH

./configure --prefix=$INSTALLROOT \
            --enable-shared \
            --with-hepmc2=${HEPMC_ROOT} \
            ${BOOST_ROOT:+--with-boost="$BOOST_ROOT"} \
            ${LHAPDF_ROOT:+--with-lhapdf6="$LHAPDF_ROOT"}

make ${JOBS+-j $JOBS}
make install
chmod a+x $INSTALLROOT/bin/pythia8-config

# Modulefile
mkdir -p "$INSTALLROOT/etc/modulefiles"
alibuild-generate-module --bin --lib > "$INSTALLROOT/etc/modulefiles/$PKGNAME"
cat >> "$INSTALLROOT/etc/modulefiles/$PKGNAME" <<EoF
setenv PYTHIA_ROOT \$PKG_ROOT
setenv PYTHIA8DATA \$PKG_ROOT/share/Pythia8/xmldoc
setenv PYTHIA8 \$PKG_ROOT
EoF
