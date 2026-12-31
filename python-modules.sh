package: Python-modules
version: "1.0"
requires:
  - Python
build_requires:
  - alibuild-recipe-tools
---
#!/bin/bash -e
# The Python modules used by sndsw are installed into the active virtualenv
# (the same one that provides Python, see python.sh), not into $INSTALLROOT.
# Modules already present in the virtualenv are left untouched, so you are free
# to upgrade them with pip. The modulefile written below re-activates this
# virtualenv whenever sndsw is loaded with alienv.
if [ -z "$VIRTUAL_ENV" ]; then
  echo "No Python virtualenv active: source <path-to-venv>/bin/activate"
  exit 1
fi

# Unpinned on purpose: pip picks the newest releases supporting this Python.
python3 -m pip install --disable-pip-version-check \
  numpy scipy matplotlib pandas pyyaml scikit-learn \
  pymongo mongoengine future six pytest requests \
  uproot awkward tqdm setuptools wheel

# Fail now, not at runtime, if something is not importable with this Python.
python3 -c 'import numpy, scipy, matplotlib, pandas, yaml, sklearn, pymongo, mongoengine, past, six, pytest, requests, uproot, awkward, tqdm'
python3 -m pip freeze > "$INSTALLROOT/requirements-frozen.txt"

# Modulefile
mkdir -p "$INSTALLROOT/etc/modulefiles"
alibuild-generate-module > "$INSTALLROOT/etc/modulefiles/$PKGNAME"
cat >> "$INSTALLROOT/etc/modulefiles/$PKGNAME" <<EoF
# Activate the Python virtualenv used to build this software stack
setenv VIRTUAL_ENV $VIRTUAL_ENV
prepend-path PATH $VIRTUAL_ENV/bin
unsetenv PYTHONHOME
EoF
