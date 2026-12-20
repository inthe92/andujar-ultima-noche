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
rem Reimport after a pull that adds or changes project resources.
set "import_needed=1"
if exist ".godot\imported\" if exist ".godot\editor\filesystem_cache10" (
    powershell.exe -NoProfile -NonInteractive -Command "$cache=Get-Item '.godot/editor/filesystem_cache10'; $changed=Get-ChildItem -LiteralPath 'andujar','noche','project.godot' -Recurse -File | Where-Object { $_.LastWriteTimeUtc -gt $cache.LastWriteTimeUtc } | Select-Object -First 1; if ($changed) { exit 1 }; exit 0"
    if not errorlevel 1 set "import_needed="
)
if defined import_needed (
    "%motor%" --headless --import
    if errorlevel 1 goto error
)
if "%~1"=="" (
    "%motor%" --path . -- --centro --vuelo --solo --historia
) else (
    "%motor%" --path . %*
)
if errorlevel 1 goto error
popd
exit /b 0

:error
echo No se pudo iniciar el juego.
popd
pause
exit /b 1
