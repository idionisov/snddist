package: Python
version: "%(tag_basename)s"
tag: v3.15.3
# Python is not built by aliBuild. It comes from the virtualenv that is active
# (first python3 in PATH) when aliBuild runs. See README.md for how to create
# it. The check below prints the Python minor version (e.g. python3.15), which
# becomes this package's version: every package depending on Python is rebuilt
# when the virtualenv's Python minor version changes.
prefer_system: ".*"
prefer_system_check: |
  #!/bin/bash -e
  if [ -z "$VIRTUAL_ENV" ]; then
    echo "No Python virtualenv is active. Activate it before running aliBuild:"
    echo "  source <path-to-venv>/bin/activate"
    exit 1
  fi
  python3 -c 'import sys; sys.exit(0 if sys.prefix != sys.base_prefix else 1)' || {
    echo "python3 in PATH ($(command -v python3)) is not the virtualenv's Python"; exit 1; }
  python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)' || {
    echo "Python >= 3.11 is required (ROOT 6.42)"; exit 1; }
  python3 -m pip --version > /dev/null
  INC=$(python3 -c 'import sysconfig; print(sysconfig.get_path("include"))')
  [ -f "$INC/Python.h" ] || {
    echo "Python headers not found ($INC/Python.h). Install python3.X-devel."; exit 1; }
  python3 -c 'import sys; print(f"alibuild_system_replace: python{sys.version_info.major}.{sys.version_info.minor}")'
  echo "alibuild_system_replace_track_env: PYTHON_EXECUTABLE=$(python3 -c 'import sys; print(sys.executable)')"
prefer_system_replacement_specs:
  "python3.*":
    version: "%(key)s"
    env:
      # Python is in PATH (virtualenv), so PYTHON_ROOT is a placeholder that
      # keeps "$PYTHON_ROOT/bin" from becoming "/bin" in PATH.
      PYTHON_ROOT: "/dummy-python-folder"
      PYTHON_REVISION: ""
---
#!/bin/bash -e
echo "Python is not built by aliBuild: activate the Python virtualenv"
echo "(source <path-to-venv>/bin/activate) and run aliBuild again."
exit 1
