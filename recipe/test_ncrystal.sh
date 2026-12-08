#!/usr/bin/env bash

# NOTICE: Keep synchronized with test_ncrystal.bat

set -eux

python -m pip list
python -m pip check
python -m pip show ncrystal-python
python -m pip show ncrystal-core
python -m pip show ncrystal

ncrystal-config --help
ncrystal-config -s

test -f "$(ncrystal-config --show libpath)"
test -f "$(ncrystal-config --show shlibpath)"
test -d "$(ncrystal-config --show includedir)"
test -f "$(ncrystal-config --show includedir)/NCrystal/NCrystal.hh"
test -f "$(ncrystal-config --show includedir)/NCrystal/ncrystal.h"
test -f "$(ncrystal-config --show includedir)/NCrystal/ncapi.h"

python -c 'import NCrystal; NCrystal.test()'
python -m "NCrystal.test" cmdline
nctool --help
ncrystal_atomdb --help
ncrystal_browse --help
ncrystal_cif2ncmat --help
ncrystal_endf2ncmat --help
ncrystal_hfg2ncmat --help
ncrystal_mcstasunion --help
ncrystal_ncmat2cpp --help
ncrystal_ncmat2hkl --help
ncrystal_vdos2ncmat --help
nctool --test
cmake --find-package -DNAME=NCrystal -DCOMPILER_ID=GNU -DLANGUAGE=CXX -DMODE=EXIST

python -m pip install ./src/ncrystal_pypluginmgr -vv --no-deps --no-build-isolation
python -m pip check

python -m pip install ./src/examples/plugin -vv --no-deps --no-build-isolation
python -m pip check
ncrystal-pluginmanager --test DummyPlugin
nctool -d plugins::DummyPlugin/somefile.ncmat

python -m pip install ./src/examples/plugin_dataonly -vv --no-deps --no-build-isolation
python -m pip check
ncrystal-pluginmanager --test DummyDataPlugin
nctool -d plugins::DummyDataPlugin/dummy.ncmat

