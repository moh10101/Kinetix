@echo off
setlocal DisableDelayedExpansion
:menu
echo.
echo   KINETIX  /  Windows x64  /  0.7.7
echo   Close the game before switching editions.
echo.
echo   [1] HQ        Quality at 45/50, Max Visuals cap 45
echo   [2] Original  Balanced at 45/50, Max Visuals cap 30
echo   [3] What changed?
echo   [4] Exit
choice /c 1234 /n /m "Choose 1-4: "
if errorlevel 4 exit /b 0
if errorlevel 3 goto notes
if errorlevel 2 goto original
if not errorlevel 1 exit /b 0
set "edition=HQ"
goto launch
:original
set "edition=Original"
:launch
pushd "%~dp0%edition%" || goto missing
if not exist "Kinetix.exe" goto incomplete
if not exist "KinetixCore.exe" goto incomplete
if not exist "shader-replace\" goto incomplete
start "" ".\Kinetix.exe"
if errorlevel 1 goto incomplete
popd
exit /b 0
:incomplete
popd
:missing
echo Could not start %edition%. Extract its full player ZIP into the
echo %edition% folder beside this menu. Keep both EXEs together.
pause
goto menu
:notes
echo.
echo HQ raises upscaling quality for the 45 and 50 FPS presets.
echo It can use more GPU power. Original keeps Balanced upscaling.
echo HQ raises the Max Visuals cap from 30 to 45 FPS, adjusts shader
echo workers to available memory and trims cached textures under pressure.
echo Both keep the 30 FPS presets. FPS targets are not guaranteed.
echo The launcher closes once the game runner signals it is ready.
echo Reopen this menu after exiting the game. Settings may be shared.
echo Check your data folder and reselect your preset when switching.
pause
goto menu
