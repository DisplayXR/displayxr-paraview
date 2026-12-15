@echo off
rem Copyright 2026, The DisplayXR Project
rem SPDX-License-Identifier: Apache-2.0
rem
rem Gets the DisplayXR host library (https://github.com/DisplayXR/displayxr-host)
rem at the pinned commit, builds it and copies it to python\bin, where the module
rem loads it. Needs git and VS 2022 (x64 C++ with CMake).
setlocal
set HOST_REF=8db5990ad83862d1b02ce73729cfcff582404d07
set ROOT=%~dp0
set SRC=%ROOT%build\displayxr-host
set OUT=%ROOT%..\python\bin
set VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe
for /f "usebackq delims=" %%i in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set VS=%%i
if not defined VS echo Visual Studio with the x64 C++ tools was not found & exit /b 1
call "%VS%\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1

if not exist "%SRC%\.git" git clone -q https://github.com/DisplayXR/displayxr-host.git "%SRC%" || exit /b 1
git -C "%SRC%" fetch -q origin || exit /b 1
git -C "%SRC%" checkout -q %HOST_REF% || exit /b 1
cmake -S "%SRC%" -B "%SRC%\build" -A x64 || exit /b 1
cmake --build "%SRC%\build" --config Release || exit /b 1
if /i "%1"=="test" ctest --test-dir "%SRC%\build" -C Release --output-on-failure || exit /b 1
cmake --install "%SRC%\build" --config Release --prefix "%ROOT%build\dist" || exit /b 1

if not exist "%OUT%" mkdir "%OUT%"
copy /y "%ROOT%build\dist\bin\*.dll" "%OUT%\" >nul || exit /b 1
copy /y "%ROOT%build\dist\python\displayxr_host.py" "%OUT%\" >nul || exit /b 1
echo Built %OUT%
