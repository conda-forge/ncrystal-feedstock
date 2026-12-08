@REM NOTICE: Keep synchronized with test_core.sh

setlocal enableextensions
if errorlevel 1 echo Unable to enable extensions

ncrystal-config --help
if %errorlevel% neq 0 exit /b %errorlevel%

ncrystal-config -s
if %errorlevel% neq 0 exit /b %errorlevel%

for /f "usebackq delims=" %%i in (`ncrystal-config --show libpath`) do set "NC_LIBPATH=%%i"
if not exist "%NC_LIBPATH%" (echo Missing libpath: "%NC_LIBPATH%" & exit /b 1)

for /f "usebackq delims=" %%i in (`ncrystal-config --show shlibpath`) do set "NC_SHLIBPATH=%%i"
if not exist "%NC_SHLIBPATH%" (echo Missing shlibpath: "%NC_SHLIBPATH%" & exit /b 1)

@REM The shared library must be found via PATH (Windows has no RPATH), and the
@REM first one found must be the one ncrystal-config reports:
for %%f in ("%NC_SHLIBPATH%") do set "NC_SHLIBNAME=%%~nxf"
set "NC_SHLIB_INPATH="
for /f "usebackq delims=" %%i in (`where "$PATH:%NC_SHLIBNAME%"`) do if not defined NC_SHLIB_INPATH set "NC_SHLIB_INPATH=%%i"
if not defined NC_SHLIB_INPATH (echo %NC_SHLIBNAME% is not found via PATH & exit /b 1)
for %%a in ("%NC_SHLIB_INPATH%") do for %%b in ("%NC_SHLIBPATH%") do if /i not "%%~fa"=="%%~fb" (echo First %NC_SHLIBNAME% in PATH is "%%~fa", not "%%~fb" & exit /b 1)

for /f "usebackq delims=" %%i in (`ncrystal-config --show includedir`) do set "NC_INCDIR=%%i"
if not exist "%NC_INCDIR%\NCrystal\NCrystal.hh" (echo Missing NCrystal.hh in "%NC_INCDIR%" & exit /b 1)
if not exist "%NC_INCDIR%\NCrystal\ncrystal.h" (echo Missing ncrystal.h in "%NC_INCDIR%" & exit /b 1)
if not exist "%NC_INCDIR%\NCrystal\ncapi.h" (echo Missing ncapi.h in "%NC_INCDIR%" & exit /b 1)

cmake --find-package -DNAME=NCrystal -DCOMPILER_ID=GNU -DLANGUAGE=CXX -DMODE=EXIST
if %errorlevel% neq 0 exit /b %errorlevel%

if not exist "src\examples\downstream_cmake\CMakeLists.txt" (echo Missing downstream_cmake example & exit /b 1)

cmake ^
    -S src\examples\downstream_cmake ^
    -B build_ds ^
    %CMAKE_ARGS% ^
    -DCMAKE_BUILD_TYPE=Release ^
    -DCMAKE_INSTALL_PREFIX=%CD%\install_ds
if %errorlevel% neq 0 exit /b %errorlevel%

cmake --build build_ds --config Release
if %errorlevel% neq 0 exit /b %errorlevel%

cmake --install build_ds --config Release
if %errorlevel% neq 0 exit /b %errorlevel%

if not exist "install_ds\bin\testapp.exe" (echo Missing testapp.exe & exit /b 1)

install_ds\bin\testapp.exe
if %errorlevel% neq 0 exit /b %errorlevel%
