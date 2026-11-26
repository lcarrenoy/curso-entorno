@echo off
rem Planet STEAM - doble clic para revisar tu PC (no instala nada). Funciona en cualquier PC: %~dp0 es la carpeta de este archivo.
rem PSModulePath vacio: si se abre desde PowerShell 7, Windows PowerShell no hereda sus modulos.
setlocal
set "PSModulePath="
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp01-Verificar-Entorno.ps1" %*
echo.
pause