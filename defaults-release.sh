package: defaults-release
version: v1
env:
  CXXFLAGS: "-fPIC -g -O2 -std=c++20"
  CFLAGS: "-fPIC -g -O2 -std=gnu17"
  CMAKE_BUILD_TYPE: "RELEASE"
  CMAKE_CXX_STANDARD: "20"
  CXXSTD: "20"
  # CMake >= 4 refuses projects declaring cmake_minimum_required(VERSION < 3.5),
  # which many HEP packages still do. This makes CMake treat them as 3.5.
  CMAKE_POLICY_VERSION_MINIMUM: "3.5"
disable:
  - AliEn-Runtime
  - MonALISA-gSOAP-client
  - AliEn-CAs
  - ApMon-CPP
  - DDS
---
# This file is included in any build recipe and it's only used to set
# environment variables. Which file to actually include can be defined by the
# "--defaults" option of alibuild.
# Python: activate the virtualenv before running aliBuild; the Python and
# Python-modules recipes pick it up from PATH. See README.md.
