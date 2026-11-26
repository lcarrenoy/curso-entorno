<#
.SYNOPSIS
  Planet STEAM - Clase 0. Revisa que herramientas tienes, que version y si hay una mas nueva. No instala nada.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\1-Verificar-Entorno.ps1
  (te muestra un menu de areas)

.EXAMPLE
  .\1-Verificar-Entorno.ps1 -Area analitica,ia
  .\1-Verificar-Entorno.ps1 -Area todo -IncluirOpcionales -Csv
  .\1-Verificar-Entorno.ps1 -Area base -SinUltimaVersion    (rapido: no consulta versiones nuevas)
#>
[CmdletBinding()]
param(
    [string[]]$Area,
    [switch]$IncluirOpcionales,
    [switch]$SinUltimaVersion,
    [switch]$SinBase,
    [switch]$Csv
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib\Entorno.Common.ps1')
$catalogo = Import-Catalogo (Join-Path $PSScriptRoot 'catalogo-herramientas.psd1')

Write-Host 'Planet STEAM - Verificacion del entorno (no instala nada)' -ForegroundColor Cyan
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host 'AVISO: no encuentro winget. Instala o actualiza "App Installer" desde Microsoft Store.' -ForegroundColor Yellow
}

$areas = Select-Areas -Catalogo $catalogo -Area $Area -SinBase:$SinBase
Write-Host ("Areas: {0}" -f ($areas -join ', '))
$tools = Get-ToolsForAreas -Catalogo $catalogo -Areas $areas -IncluirOpcionales:$IncluirOpcionales
if (-not $SinUltimaVersion) { Write-Host 'Consultando la ultima version de cada herramienta (puede tardar 1-2 minutos)...' -ForegroundColor DarkGray }

$checks = Get-SystemChecks -Areas $areas
$filas = Get-ToolStatus -Tools $tools -SinUltimaVersion:$SinUltimaVersion
Show-SystemChecks $checks
Show-StatusTable $filas

if ($Csv) {
    $dir = Join-Path $PSScriptRoot 'reportes'
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $file = Join-Path $dir ("entorno-{0}.csv" -f (Get-Date -Format 'yyyy-MM-dd_HHmm'))
    $filas | Export-Csv -Path $file -NoTypeInformation -Encoding UTF8
    Write-Host "Reporte guardado en: $file" -ForegroundColor Cyan
}

$pend = @($filas | Where-Object { $_.Estado -eq 'FALTA' -or $_.Estado -eq 'DESACTUALIZADO' }).Count
if ($pend -gt 0) {
    Write-Host ''
    Write-Host 'Siguiente paso:' -ForegroundColor Cyan
    Write-Host ("  .\2-Instalar-Entorno.ps1 -Area {0}{1}" -f ($areas -join ','), $(if (@($filas | Where-Object Estado -eq 'DESACTUALIZADO').Count) { ' -Actualizar' } else { '' }))
}
