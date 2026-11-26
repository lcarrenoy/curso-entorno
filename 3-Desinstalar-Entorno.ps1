<#
.SYNOPSIS
  Planet STEAM - Clase 0. Deshace lo que instalo 2-Instalar-Entorno.ps1 para volver a probar desde cero.

.DESCRIPTION
  Por defecto borra SOLO lo que estos scripts instalaron (quedo anotado en
  %USERPROFILE%\.planetsteam\instalado-por-el-curso.json). Lo que ya tenias antes del curso NO se toca.
  Siempre puede borrar los entornos Python del curso (%USERPROFILE%\.planetsteam\venvs\<area>)
  y sus kernels de Jupyter, porque solo los crea el curso.

  -Forzar: ademas desinstala las herramientas del catalogo de las areas elegidas aunque no las haya
  instalado el curso. Pensado SOLO para una PC o maquina virtual de prueba. Nunca toca la base salvo
  que pongas -Area base explicitamente.

  Usa -WhatIf para ver la lista sin borrar nada.

.EXAMPLE
  .\3-Desinstalar-Entorno.ps1 -WhatIf                     (que borraria, sin borrar)
  .\3-Desinstalar-Entorno.ps1                             (todo lo instalado por el curso)
  .\3-Desinstalar-Entorno.ps1 -Area automatizacion        (solo esa area)
  .\3-Desinstalar-Entorno.ps1 -Area ia -Forzar            (PC de prueba: tambien lo que ya estaba)
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string[]]$Area,
    [switch]$Forzar,
    [switch]$Si
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib\Entorno.Common.ps1')
$catalogo = Import-Catalogo (Join-Path $PSScriptRoot 'catalogo-herramientas.psd1')

$logDir = Join-Path $script:EntornoRoot 'logs'
if (-not $WhatIfPreference) { New-Item -ItemType Directory -Force -Path $logDir | Out-Null }
$log = Join-Path $logDir ("desinstalacion-{0}.log" -f (Get-Date -Format 'yyyy-MM-dd_HHmm'))
if (-not $WhatIfPreference) { try { Start-Transcript -Path $log -Append | Out-Null } catch { } }

Write-Host 'Planet STEAM - Desinstalar lo instalado por el curso' -ForegroundColor Cyan

$validas = @($catalogo.Areas | ForEach-Object { $_.Key })
if ($Area) {
    $Area = @($Area | ForEach-Object { ($_ -split ',') } | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ })
    if ($Area -contains 'todo' -or $Area -contains 'todas') { $Area = @($validas | Where-Object { $_ -ne 'base' }) }
    foreach ($a in $Area) { if ($validas -notcontains $a) { throw "Area desconocida: '$a'. Validas: $($validas -join ', ')" } }
} elseif ($Forzar) {
    throw '-Forzar necesita -Area (ej. -Area ia,automatizacion). Es para PCs de prueba: elige que areas limpiar.'
}

# Areas a las que pertenece un Id del catalogo (para filtrar entradas del registro por area)
function Get-AreasDeId([string]$tipo, [string]$id) {
    return @($catalogo.Tools | Where-Object { $_.Type -eq $tipo -and $_.ContainsKey('Id') -and $_.Id -eq $id } | ForEach-Object { $_.Area } | Select-Object -Unique)
}
function Test-EnAreas($areasItem) {
    if (-not $Area) { return $true }
    foreach ($a in @($areasItem)) { if ($Area -contains $a) { return $true } }
    return $false
}

$plan = New-Object System.Collections.ArrayList
$vistos = @{}
function Add-Plan($tipo, $id, $nombre, $origen, $entrada) {
    $k = "$tipo|$id".ToLower()
    if ($vistos.ContainsKey($k)) { return }
    $vistos[$k] = $true
    [void]$plan.Add([pscustomobject]@{ Tipo = $tipo; Id = $id; Nombre = $nombre; Origen = $origen; Entrada = $entrada })
}

# 1) Lo que el curso dejo anotado
$manifest = @(Read-Manifest)
foreach ($e in $manifest) {
    $areasItem = @()
    if ($e.Area) { $areasItem = @($e.Area) } else { $areasItem = Get-AreasDeId $e.Type $e.Id }
    if (-not (Test-EnAreas $areasItem)) { continue }
    Add-Plan $e.Type $e.Id $e.Name 'instalado por el curso' $e
}

# 2) Entornos Python y kernels del curso (siempre son del curso)
$areasPython = $validas
if ($Area) { $areasPython = $Area }
foreach ($a in $areasPython) {
    $venv = Join-Path $script:VenvRoot $a
    if (Test-Path $venv) { Add-Plan 'venv' $venv "Entorno Python $a" 'carpeta del curso' $null }
    $kdir = Join-Path $env:APPDATA ("jupyter\kernels\planetsteam-{0}" -f $a)
    if (Test-Path $kdir) { Add-Plan 'kernel' ("planetsteam-{0}" -f $a) "Kernel Jupyter $a" 'carpeta del curso' $null }
}

# 3) -Forzar: herramientas del catalogo que estan instaladas aunque no las haya puesto el curso
if ($Forzar) {
    $tools = Get-ToolsForAreas -Catalogo $catalogo -Areas $Area -IncluirOpcionales
    $tools = @($tools | Where-Object { @('winget', 'npm', 'vscode') -contains $_.Type })
    $estado = Get-ToolStatus -Tools $tools -SinUltimaVersion
    foreach ($t in $tools) {
        $f = $estado | Where-Object { $_.Herramienta -eq $t.Name -and $_.Area -eq $t.Area } | Select-Object -First 1
        if ($f -and $f.Estado -ne 'FALTA') { Add-Plan $t.Type $t.Id $t.Name 'forzado (ya estaba antes)' $null }
    }
}

if ($plan.Count -eq 0) {
    Write-Host 'No hay nada que desinstalar: el curso no dejo nada anotado para esas areas.' -ForegroundColor Green
    if (-not $WhatIfPreference) { try { Stop-Transcript | Out-Null } catch { } }
    return
}

Write-Host ''
Write-Host 'Se va a quitar:' -ForegroundColor Yellow
$plan | Select-Object Tipo, Nombre, Origen | Format-Table -AutoSize | Out-String -Width 200 | Write-Host
$forzados = @($plan | Where-Object { $_.Origen -like 'forzado*' }).Count
if ($forzados -gt 0) {
    Write-Host ("ATENCION: {0} programas NO los instalo el curso (ya estaban). Usa -Forzar solo en una PC de prueba." -f $forzados) -ForegroundColor Red
}

if (-not $WhatIfPreference -and -not $Si) {
    $r = Read-Host 'Escribe BORRAR para continuar (cualquier otra cosa cancela)'
    if ($r -ne 'BORRAR') { Write-Host 'Cancelado. No se borro nada.'; try { Stop-Transcript | Out-Null } catch { }; return }
}

$resultados = New-Object System.Collections.ArrayList
$quitados = New-Object System.Collections.ArrayList
function Add-R($p, $ok, $nota) {
    [void]$resultados.Add([pscustomobject]@{ Nombre = $p.Nombre; Tipo = $p.Tipo; Resultado = $(if ($ok) { 'QUITADO' } else { 'ERROR' }); Nota = $nota })
    if ($ok) { [void]$quitados.Add("$($p.Tipo)|$($p.Id)".ToLower()) }
}
function Test-RutaSegura([string]$ruta) {
    # Solo borramos carpetas dentro de las del curso o de Playwright, nunca otra cosa
    $ok = @((Join-Path $env:LOCALAPPDATA 'ms-playwright'), $script:EntornoRoot, (Join-Path $env:APPDATA 'jupyter\kernels'))
    foreach ($b in $ok) { if ($ruta.StartsWith($b + '\', [StringComparison]::OrdinalIgnoreCase)) { return $true } }
    return $false
}

Update-SessionPath
$orden = @('vscode', 'npm', 'kernel', 'venv', 'carpeta', 'winget')
foreach ($tipo in $orden) {
    foreach ($p in @($plan | Where-Object { $_.Tipo -eq $tipo })) {
        if (-not $PSCmdlet.ShouldProcess($p.Nombre, "quitar ($tipo)")) { continue }
        Write-Host ("-> quitando {0}" -f $p.Nombre) -ForegroundColor Cyan
        switch ($tipo) {
            'vscode' {
                & code --uninstall-extension $p.Id
                Add-R $p ($LASTEXITCODE -eq 0) ''
            }
            'npm' {
                & npm uninstall -g $p.Id
                Add-R $p ($LASTEXITCODE -eq 0) ''
            }
            'kernel' {
                $kdir = Join-Path $env:APPDATA ("jupyter\kernels\{0}" -f $p.Id)
                if (Test-Path $kdir) { Remove-Item $kdir -Recurse -Force }
                Add-R $p $true ''
            }
            { $_ -eq 'venv' -or $_ -eq 'carpeta' } {
                if (-not (Test-RutaSegura $p.Id)) { Add-R $p $false 'ruta fuera de las carpetas del curso: no se borra'; break }
                if (Test-Path $p.Id) { Remove-Item $p.Id -Recurse -Force }
                Add-R $p $true ''
            }
            'winget' {
                & winget uninstall --id $p.Id -e --silent --disable-interactivity --accept-source-agreements
                $code = $LASTEXITCODE
                # -1978335212 = winget no lo encuentra instalado (ya no esta)
                Add-R $p ($code -eq 0 -or $code -eq -1978335212) $(if ($code -eq -1978335212) { 'ya no estaba' } elseif ($code -ne 0) { "codigo winget $code" } else { '' })
            }
        }
    }
}

if (-not $WhatIfPreference) {
    # Sacar del registro lo que se quito
    $resto = @($manifest | Where-Object { $quitados -notcontains ("$($_.Type)|$($_.Id)".ToLower()) })
    Save-Manifest $resto
    Write-Host ''
    $resultados | Format-Table -AutoSize | Out-String -Width 200 | Write-Host
    Write-Host 'Listo. Para comprobar: .\1-Verificar-Entorno.ps1 -SinUltimaVersion' -ForegroundColor Cyan
    Write-Host "Registro: $log" -ForegroundColor DarkGray
    try { Stop-Transcript | Out-Null } catch { }
}
