# Planet STEAM - Clase 0. Script general: descarga el curso y abre el menu.
# El alumno solo pega esta linea en PowerShell:
#   irm https://raw.githubusercontent.com/lcarrenoy/curso-entorno/main/EMPEZAR.ps1 | iex
# Funciona en cualquier PC y usuario (usa $env:USERPROFILE), con Windows PowerShell 5.1 o PowerShell 7.
# Solo ASCII a proposito.

& {
    $ErrorActionPreference = 'Stop'
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
    # Permite ejecutar los scripts del curso solo en esta ventana (no cambia nada del sistema)
    Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force

    $url     = 'https://github.com/lcarrenoy/curso-entorno/releases/latest/download/curso-entorno.zip'
    $destino = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'curso-entorno'
    $zip     = Join-Path $env:TEMP 'curso-entorno.zip'

    Write-Host ''
    Write-Host 'Planet STEAM - Clase 0: prepara tu computadora' -ForegroundColor Cyan
    Write-Host "Descargando la ultima version del curso..." -ForegroundColor DarkGray
    Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
    $tmp = Join-Path $env:TEMP ('curso-entorno-' + [guid]::NewGuid().ToString('N'))
    Expand-Archive -Path $zip -DestinationPath $tmp -Force
    New-Item -ItemType Directory -Force -Path $destino | Out-Null
    # Se reemplazan los archivos del curso; los reportes que ya tengas se conservan
    Copy-Item -Path (Join-Path $tmp 'curso-entorno\*') -Destination $destino -Recurse -Force
    Remove-Item $tmp, $zip -Recurse -Force -ErrorAction SilentlyContinue
    Get-ChildItem $destino -Recurse -File | Unblock-File -ErrorAction SilentlyContinue
    Write-Host "Curso listo en: $destino" -ForegroundColor Green

    while ($true) {
        Write-Host ''
        Write-Host 'Que quieres hacer?' -ForegroundColor Cyan
        Write-Host '  1. Revisar mi PC (no instala nada)'
        Write-Host '  2. Instalar lo de mi ruta'
        Write-Host '  3. Actualizar todo lo de mi ruta a la ultima version'
        Write-Host '  4. Desinstalar lo que instalo el curso'
        Write-Host '  5. Abrir la carpeta del curso'
        Write-Host '  0. Salir'
        $op = Read-Host 'Elige un numero'
        try {
            switch ($op) {
                '1' { & (Join-Path $destino '1-Verificar-Entorno.ps1') }
                '2' { & (Join-Path $destino '2-Instalar-Entorno.ps1') }
                '3' { & (Join-Path $destino '2-Instalar-Entorno.ps1') -Actualizar }
                '4' { & (Join-Path $destino '3-Desinstalar-Entorno.ps1') }
                '5' { Start-Process explorer.exe $destino }
                '0' { Write-Host 'Listo. Para volver a abrir este menu, pega otra vez el mismo comando.' -ForegroundColor DarkGray; return }
                default { Write-Host 'Opcion no valida.' -ForegroundColor Yellow }
            }
        } catch {
            Write-Host ("Hubo un error: {0}" -f $_.Exception.Message) -ForegroundColor Red
            Write-Host 'Toma una captura de esta ventana y enviala al profesor.' -ForegroundColor Yellow
        }
    }
}
