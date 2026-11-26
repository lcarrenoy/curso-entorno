<#
.SYNOPSIS
  Planet STEAM - Clase 0. Instala por areas lo que te falta (y con -Actualizar, sube todo a la ultima version).

.DESCRIPTION
  - Programas de Windows: con winget (si pide permiso de administrador, acepta la ventana de Windows).
  - Librerias Python: un entorno virtual por area en %USERPROFILE%\.planetsteam\venvs\<area>, creado con uv.
    Asi las librerias de IA no rompen las de ingenieria de datos y viceversa.
  - Herramientas Node: npm install -g.
  - Extensiones de VS Code: code --install-extension.
  - Cuentas web: solo te da la lista (con -AbrirWeb abre las paginas).
  Usa -WhatIf para ver lo que haria sin instalar nada.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\2-Instalar-Entorno.ps1
  .\2-Instalar-Entorno.ps1 -Area ingenieria-datos
  .\2-Instalar-Entorno.ps1 -Area ia,web-apps -Actualizar
  .\2-Instalar-Entorno.ps1 -Area todo -IncluirOpcionales -WhatIf
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string[]]$Area,
    [switch]$IncluirOpcionales,
    [switch]$Actualizar,
    [switch]$SinBase,
    [switch]$AbrirWeb
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib\Entorno.Common.ps1')
$catalogo = Import-Catalogo (Join-Path $PSScriptRoot 'catalogo-herramientas.psd1')

$logDir = Join-Path $script:EntornoRoot 'logs'
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$log = Join-Path $logDir ("instalacion-{0}.log" -f (Get-Date -Format 'yyyy-MM-dd_HHmm'))
try { Start-Transcript -Path $log -Append | Out-Null } catch { }

$resultados = New-Object System.Collections.ArrayList
function Add-Resultado($herramienta, $accion, $ok, $nota) {
    [void]$resultados.Add([pscustomobject]@{ Herramienta = $herramienta; Accion = $accion; Resultado = $(if ($ok) { 'OK' } else { 'ERROR' }); Nota = $nota })
}

# Codigos de winget que no son error real
$WG_OK = @(0, -1978335189, -1978335135)   # 0 = ok, 0x8A15002B = ya esta en la ultima, 0x8A150061 = ya instalado

function Invoke-Winget([string]$verbo, [string]$id, [string]$nombre) {
    if (-not $PSCmdlet.ShouldProcess($nombre, "winget $verbo $id")) { return }
    Write-Host ("-> winget {0} {1}" -f $verbo, $id) -ForegroundColor Cyan
    & winget $verbo --id $id -e --source winget --accept-package-agreements --accept-source-agreements --disable-interactivity
    $code = $LASTEXITCODE
    $ok = $WG_OK -contains $code
    $nota = ''
    if ($code -eq -1978335189) { $nota = 'ya estaba en la ultima version' }
    elseif (-not $ok) { $nota = "codigo winget $code" }
    Add-Resultado $nombre "winget $verbo" $ok $nota
    # Solo una instalacion nueva y exitosa queda registrada para el desinstalador (nunca un upgrade)
    if ($verbo -eq 'install' -and $code -eq 0) { Add-ManifestEntry 'winget' $id '' $nombre }
    Update-SessionPath
}

Write-Host 'Planet STEAM - Instalacion del entorno por areas' -ForegroundColor Cyan
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    throw 'No encuentro winget. Instala o actualiza "App Installer" desde Microsoft Store y vuelve a correr el script.'
}

$areas = Select-Areas -Catalogo $catalogo -Area $Area -SinBase:$SinBase
$tools = Get-ToolsForAreas -Catalogo $catalogo -Areas $areas -IncluirOpcionales:$IncluirOpcionales
Write-Host ("Areas: {0}  |  herramientas: {1}  |  opcionales: {2}  |  actualizar: {3}" -f ($areas -join ', '), @($tools).Count, [bool]$IncluirOpcionales, [bool]$Actualizar)

# 0) Chequeos de la PC
$checks = Get-SystemChecks -Areas $areas
Show-SystemChecks $checks
$sinVirt = @($checks | Where-Object { $_.Chequeo -like 'Virtualizacion*' -and $_.Estado -ne 'OK' }).Count -gt 0

# 1) Estado actual (sin consultar ultimas versiones: winget/uv/npm ya instalan la ultima)
$estado = Get-ToolStatus -Tools $tools -SinUltimaVersion
function Test-Falta($t) {
    $f = $estado | Where-Object { $_.Herramienta -eq $t.Name -and $_.Area -eq $t.Area } | Select-Object -First 1
    return (-not $f) -or ($f.Estado -eq 'FALTA')
}

# 2) Requisitos previos: uv para pip, Node para npm, VS Code para extensiones
$tipos = @($tools | ForEach-Object { $_.Type } | Sort-Object -Unique)
$prereq = @()
if ($tipos -contains 'pip'    -and -not (Get-Command uv   -ErrorAction SilentlyContinue)) { $prereq += @{ Id = 'astral-sh.uv'; Name = 'uv (Python)' } }
if ($tipos -contains 'npm'    -and -not (Get-Command npm  -ErrorAction SilentlyContinue)) { $prereq += @{ Id = 'OpenJS.NodeJS.LTS'; Name = 'Node.js LTS' } }
if ($tipos -contains 'vscode' -and -not (Get-Command code -ErrorAction SilentlyContinue)) { $prereq += @{ Id = 'Microsoft.VisualStudioCode'; Name = 'Visual Studio Code' } }
foreach ($p in $prereq) { Invoke-Winget 'install' $p.Id $p.Name }
$hechos = @{}; foreach ($p in $prereq) { $hechos[$p.Id.ToLower()] = $true }

# 3) Programas de Windows (winget)
foreach ($t in ($tools | Where-Object { $_.Type -eq 'winget' })) {
    if ($hechos.ContainsKey($t.Id.ToLower())) { continue }
    $hechos[$t.Id.ToLower()] = $true
    if (Test-Falta $t) { Invoke-Winget 'install' $t.Id $t.Name }
    elseif ($Actualizar) { Invoke-Winget 'upgrade' $t.Id $t.Name }
}

# 4) WSL 2 (necesita administrador y reinicio)
$necesitaReinicio = $false
foreach ($t in ($tools | Where-Object { $_.Type -eq 'special' -and $_.Id -eq 'wsl' })) {
    if (-not (Test-Falta $t)) { continue }
    if (Test-IsAdmin) {
        if ($PSCmdlet.ShouldProcess('WSL 2', 'wsl --install --no-distribution')) {
            & wsl --install --no-distribution
            Add-Resultado 'WSL 2' 'wsl --install' ($LASTEXITCODE -eq 0) 'reinicia la PC al terminar'
            $necesitaReinicio = $true
        }
    } else {
        Write-Host 'WSL 2 falta: abre PowerShell como administrador y ejecuta:  wsl --install   (luego reinicia)' -ForegroundColor Yellow
        Add-Resultado 'WSL 2' 'pendiente' $false 'requiere administrador: wsl --install y reiniciar'
    }
}

# 5) Librerias Python: un entorno virtual por area
$pipAreas = @($tools | Where-Object { $_.Type -eq 'pip' } | ForEach-Object { $_.Area } | Select-Object -Unique)
foreach ($a in $pipAreas) {
    $pkgs = @($tools | Where-Object { $_.Type -eq 'pip' -and $_.Area -eq $a })
    if (-not $Actualizar) { $pkgs = @($pkgs | Where-Object { Test-Falta $_ }) }
    if ($pkgs.Count -eq 0) { continue }
    $venv = Join-Path $script:VenvRoot $a
    $py = Get-VenvPython $a
    $specs = @($pkgs | ForEach-Object { if ($_.ContainsKey('Spec')) { $_.Spec } else { $_.Id } })
    if (-not $PSCmdlet.ShouldProcess("venv $a", "uv pip install $($specs -join ' ')")) { continue }
    if (-not (Test-Path $py)) {
        Write-Host ("-> creando entorno virtual {0} (Python {1})" -f $venv, $catalogo.PythonVersion) -ForegroundColor Cyan
        & uv venv $venv --python $catalogo.PythonVersion
        if ($LASTEXITCODE -ne 0) { Add-Resultado "venv $a" 'uv venv' $false "no se pudo crear"; continue }
        Add-ManifestEntry 'venv' $venv $a "Entorno Python $a"
    }
    $base = @('pip', 'install', '--python', $py)
    if ($Actualizar) { $base += '--upgrade' }
    Write-Host ("-> [{0}] uv pip install {1}" -f $a, ($specs -join ' ')) -ForegroundColor Cyan
    & uv @base @specs
    if ($LASTEXITCODE -eq 0) {
        Add-Resultado "Python [$a]" 'uv pip install' $true ("{0} paquetes" -f $specs.Count)
    } else {
        # Si el lote falla, instalamos uno por uno para que un paquete no bloquee a los demas
        Write-Host '   El lote fallo; reintentando paquete por paquete...' -ForegroundColor Yellow
        foreach ($s in $specs) {
            & uv @base $s
            Add-Resultado "$s [$a]" 'uv pip install' ($LASTEXITCODE -eq 0) ''
        }
    }
    if ($specs -contains 'ipykernel' -or (Test-Path (Join-Path $venv 'Lib\site-packages\ipykernel'))) {
        & $py -m ipykernel install --user --name ("planetsteam-{0}" -f $a) --display-name ("Python (Planet STEAM - {0})" -f $a) | Out-Null
        if ($LASTEXITCODE -eq 0) { Add-ManifestEntry 'kernel' ("planetsteam-{0}" -f $a) $a "Kernel Jupyter $a" }
    }
    if ($specs -contains 'playwright') {
        Write-Host '-> descargando navegador Chromium para Playwright' -ForegroundColor Cyan
        # Anotamos solo las carpetas de navegador NUEVAS: las que ya existian pueden ser de otros proyectos
        $pwDir = Join-Path $env:LOCALAPPDATA 'ms-playwright'
        $antes = @(Get-ChildItem $pwDir -Directory -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName })
        & $py -m playwright install chromium
        foreach ($d in @(Get-ChildItem $pwDir -Directory -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName })) {
            if ($antes -notcontains $d) { Add-ManifestEntry 'carpeta' $d $a 'Navegador de Playwright' }
        }
    }
}

# 6) Herramientas Node (npm -g)
foreach ($t in ($tools | Where-Object { $_.Type -eq 'npm' })) {
    $eraFalta = Test-Falta $t
    if (-not $eraFalta -and -not $Actualizar) { continue }
    if (-not $PSCmdlet.ShouldProcess($t.Name, "npm install -g $($t.Id)@latest")) { continue }
    Write-Host ("-> npm install -g {0}@latest" -f $t.Id) -ForegroundColor Cyan
    & npm install -g "$($t.Id)@latest"
    Add-Resultado $t.Name 'npm install -g' ($LASTEXITCODE -eq 0) ''
    if ($eraFalta -and $LASTEXITCODE -eq 0) { Add-ManifestEntry 'npm' $t.Id $t.Area $t.Name }
}

# 7) Extensiones de VS Code
Update-SessionPath
foreach ($t in ($tools | Where-Object { $_.Type -eq 'vscode' })) {
    $eraFalta = Test-Falta $t
    if (-not $eraFalta -and -not $Actualizar) { continue }
    if (-not $PSCmdlet.ShouldProcess($t.Name, "code --install-extension $($t.Id)")) { continue }
    & code --install-extension $t.Id --force
    Add-Resultado $t.Name 'extension VS Code' ($LASTEXITCODE -eq 0) ''
    if ($eraFalta -and $LASTEXITCODE -eq 0) { Add-ManifestEntry 'vscode' $t.Id $t.Area $t.Name }
}

# 8) Lo que se instala a mano (sin paquete automatico)
$manuales = @($tools | Where-Object { $_.Type -eq 'manual' -and (Test-Falta $_) })
if ($manuales.Count -gt 0) {
    Write-Host ''
    Write-Host 'Instalar a mano (no tienen instalador automatico confiable):' -ForegroundColor Cyan
    foreach ($m in $manuales) { Write-Host ("  - {0}: {1}" -f $m.Name, $m.Hint) }
}

# Modelos de Ollama: se descargan aparte (pesan GB)
if (@($tools | Where-Object { $_['Id'] -eq 'Ollama.Ollama' }).Count -gt 0) {
    Write-Host ''
    Write-Host 'Ollama: descarga los modelos del curso cuando tengas buena conexion (unos 2.3 GB):' -ForegroundColor Cyan
    Write-Host '  ollama pull llama3.2      (chat)'
    Write-Host '  ollama pull nomic-embed-text   (embeddings para RAG)'
    Write-Host '  Si tu disco C: esta lleno y tienes otro disco, define antes la variable de usuario OLLAMA_MODELS con una carpeta de ese disco (ej. <disco>:\AI\ollama).' -ForegroundColor DarkGray
}

# 8b) Cuentas web
$webs = @($tools | Where-Object { $_.Type -eq 'web' })
if ($webs.Count -gt 0) {
    Write-Host ''
    Write-Host 'Cuentas y servicios web que debes crear tu mismo (gratis o de prueba; nunca pongas tarjeta real en el curso):' -ForegroundColor Cyan
    foreach ($w in $webs) {
        Write-Host ("  - {0,-45} {1}" -f $w.Name, $w.Url)
        if ($AbrirWeb) { Start-Process $w.Url }
    }
}

# 9) Resumen
if ($resultados.Count -gt 0) {
    Write-Host ''
    Write-Host 'Lo que se hizo:' -ForegroundColor Cyan
    $resultados | Format-Table -AutoSize | Out-String -Width 200 | Write-Host
}
if (-not $WhatIfPreference) {
    Write-Host 'Verificando de nuevo...' -ForegroundColor Cyan
    Show-StatusTable (Get-ToolStatus -Tools $tools -SinUltimaVersion)
}
$usaDocker = @($tools | Where-Object { @('Docker.DockerDesktop','wsl','Kubernetes.minikube') -contains $_['Id'] }).Count -gt 0
if ($sinVirt -and $usaDocker) {
    Write-Host ''
    Write-Host 'IMPORTANTE: la virtualizacion esta APAGADA. Docker Desktop, WSL 2 y minikube quedan instalados pero NO van a arrancar' -ForegroundColor Red
    Write-Host 'hasta que actives Intel VT-x / AMD SVM en la BIOS. Mientras tanto usa Databricks Free Edition, BigQuery Sandbox o n8n Cloud.' -ForegroundColor Red
}
if ($necesitaReinicio) { Write-Host 'IMPORTANTE: reinicia la PC para terminar de activar WSL 2.' -ForegroundColor Yellow }
Write-Host 'Cierra y vuelve a abrir la terminal para que los programas nuevos queden en el PATH.' -ForegroundColor DarkGray
Write-Host "Registro completo: $log" -ForegroundColor DarkGray
try { Stop-Transcript | Out-Null } catch { }
