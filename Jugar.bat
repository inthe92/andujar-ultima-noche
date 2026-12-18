@echo off
setlocal
pushd "%~dp0" || exit /b 1
set "motor="
for %%G in (Godot.exe Godot_v4*.exe) do (
    if exist "%%G" if not defined motor set "motor=%%~fG"
)
if not defined motor for %%G in (godot.exe godot4.exe) do (
    if not defined motor set "motor=%%~$PATH:G"
)
if not defined motor (
    echo No se encuentra Godot. Copia el ejecutable de Godot 4.7.2 junto a Jugar.bat o agrega godot.exe al PATH.
    goto error
)
if not exist ".godot\imported\" (
    "%motor%" --headless --import
    if errorlevel 1 goto error
)
"%motor%" --path . %*
if errorlevel 1 goto error
popd
exit /b 0

:error
echo No se pudo iniciar el juego.
popd
pause
exit /b 1
