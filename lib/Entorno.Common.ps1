# Funciones compartidas por 1-Verificar-Entorno.ps1 y 2-Instalar-Entorno.ps1
# Compatible con Windows PowerShell 5.1 y PowerShell 7. Solo ASCII.

Set-StrictMode -Version 2.0
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }

$script:EntornoRoot = Join-Path $env:USERPROFILE '.planetsteam'
$script:VenvRoot    = Join-Path $script:EntornoRoot 'venvs'

$script:ManifestPath = Join-Path $script:EntornoRoot 'instalado-por-el-curso.json'

function Read-Manifest {
    # Registro de lo que instalaron ESTOS scripts (no lo que ya tenias). Lo usa 3-Desinstalar-Entorno.ps1.
    if (-not (Test-Path $script:ManifestPath)) { return @() }
    try {
        # En PS 5.1 ConvertFrom-Json devuelve el arreglo entero como UN objeto: lo desarmamos con el pipeline
        $j = Get-Content $script:ManifestPath -Raw | ConvertFrom-Json
        return @($j | ForEach-Object { $_ } | Where-Object { $_ -ne $null -and $_.PSObject.Properties['Type'] })
    } catch { return @() }
}

function Save-Manifest {
    param($Entries)
    New-Item -ItemType Directory -Force -Path $script:EntornoRoot | Out-Null
    $arr = @($Entries)
    if ($arr.Count -eq 0) { Set-Content -Path $script:ManifestPath -Value '[]' -Encoding UTF8; return }
    ConvertTo-Json -InputObject $arr -Depth 4 | Set-Content -Path $script:ManifestPath -Encoding UTF8
}

function Add-ManifestEntry {
    param([string]$Type, [string]$Id, [string]$Area, [string]$Name)
    $m = @(Read-Manifest)
    if (@($m | Where-Object { $_.Type -eq $Type -and $_.Id -eq $Id }).Count -gt 0) { return }
    $m += [pscustomobject]@{ Type = $Type; Id = $Id; Area = $Area; Name = $Name; Fecha = (Get-Date -Format 'yyyy-MM-dd HH:mm') }
    Save-Manifest $m
}

function Update-SessionPath {
    # Despues de instalar con winget, la consola no ve los programas nuevos hasta reabrirla.
    $m = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $u = [Environment]::GetEnvironmentVariable('Path', 'User')
    $env:Path = "$m;$u"
}

function Import-Catalogo {
    param([string]$Path)
    if (-not (Test-Path $Path)) { throw "No encuentro el catalogo: $Path" }
    return Import-PowerShellDataFile -Path $Path
}

function Select-Areas {
    param($Catalogo, [string[]]$Area, [switch]$SinBase)
    $validas = @($Catalogo.Areas | ForEach-Object { $_.Key })
    if (-not $Area -or $Area.Count -eq 0) {
        Write-Host ''
        Write-Host 'Areas disponibles:' -ForegroundColor Cyan
        $i = 1
        foreach ($a in $Catalogo.Areas) {
            Write-Host ("  {0}. {1,-34} {2}" -f $i, $a.Nombre, $a.Roles)
            $i++
        }
        Write-Host '  T. Todas'
        $resp = Read-Host 'Escribe los numeros separados por coma (ej. 1,2,6)'
        if ($resp -match '^\s*[Tt]') { $Area = $validas }
        else {
            $Area = @()
            foreach ($n in ($resp -split '[,; ]+' | Where-Object { $_ -match '^\d+$' })) {
                $idx = [int]$n - 1
                if ($idx -ge 0 -and $idx -lt $validas.Count) { $Area += $validas[$idx] }
            }
        }
    }
    $Area = @($Area | ForEach-Object { ($_ -split ',') } | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ })
    if ($Area -contains 'todo' -or $Area -contains 'todas' -or $Area -contains 'all') { $Area = $validas }
    foreach ($a in $Area) {
        if ($validas -notcontains $a) { throw "Area desconocida: '$a'. Validas: $($validas -join ', ')" }
    }
    if (-not $SinBase -and $Area -notcontains 'base') { $Area = @('base') + $Area }
    if ($Area.Count -eq 0) { throw 'No elegiste ninguna area.' }
    # Mantener el orden del catalogo
    return @($validas | Where-Object { $Area -contains $_ })
}

function Get-ToolsForAreas {
    param($Catalogo, [string[]]$Areas, [switch]$IncluirOpcionales)
    $vistos = @{}
    $lista = New-Object System.Collections.ArrayList
    foreach ($t in $Catalogo.Tools) {
        if ($Areas -notcontains $t.Area) { continue }
        $opt = $t.ContainsKey('Optional') -and $t.Optional
        if ($opt -and -not $IncluirOpcionales) { continue }
        # pip va por area (cada area tiene su propio entorno virtual); el resto se instala una sola vez
        if ($t.Type -eq 'pip') { $clave = "pip|$($t.Area)|$($t.Id)" }
        elseif ($t.Type -eq 'web') { $clave = "web|$($t.Url)" }
        elseif ($t.Type -eq 'manual') { $clave = "manual|$($t.Cmd)" }
        else { $clave = "$($t.Type)|$($t.Id)" }
        if ($vistos.ContainsKey($clave)) { continue }
        $vistos[$clave] = $true
        [void]$lista.Add($t)
    }
    return $lista
}

function Get-VenvPython {
    param([string]$Area)
    return Join-Path (Join-Path $script:VenvRoot $Area) 'Scripts\python.exe'
}

function Invoke-Quiet {
    # Ejecuta un programa con limite de tiempo y devuelve stdout+stderr como texto.
    param([string]$Exe, [string]$Arguments, [int]$TimeoutSec = 25)
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $env:ComSpec
    $psi.Arguments = '/d /s /c ""' + $Exe + '" ' + $Arguments + '"'
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    try { $p = [System.Diagnostics.Process]::Start($psi) } catch { return '' }
    $o = $p.StandardOutput.ReadToEndAsync()
    $e = $p.StandardError.ReadToEndAsync()
    if (-not $p.WaitForExit($TimeoutSec * 1000)) { try { $p.Kill() } catch { }; return '' }
    return (($o.Result + "`n" + $e.Result) -replace "`0", '')
}

function Get-VersionCore {
    param([string]$Text)
    if (-not $Text) { return $null }
    $m = [regex]::Match($Text, '\d+(\.\d+){1,3}')
    if (-not $m.Success) { return $null }
    try { return [version]$m.Value } catch { return $null }
}

function Get-FirstVersionString {
    param([string]$Text)
    if (-not $Text) { return '' }
    $m = [regex]::Match($Text, '\d+(\.\d+){1,3}([\-+][0-9A-Za-z.]+)?')
    if ($m.Success) { return $m.Value } else { return '' }
}

function Get-WingetInstalled {
    $ErrorActionPreference = 'Continue'   # PS 5.1: con 'Stop', el stderr de un programa redirigido lanza error
    # Una sola llamada a winget export: lista lo instalado con su version, sin depender del idioma.
    $map = @{}
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { return $map }
    $tmp = Join-Path $env:TEMP ("winget-export-{0}.json" -f ([guid]::NewGuid().ToString('N')))
    try {
        & winget export -o $tmp --include-versions --accept-source-agreements --disable-interactivity 2>&1 | Out-Null
        if (Test-Path $tmp) {
            $j = Get-Content $tmp -Raw | ConvertFrom-Json
            foreach ($s in $j.Sources) {
                foreach ($p in $s.Packages) { $map[$p.PackageIdentifier.ToLower()] = [string]$p.Version }
            }
        }
    } catch { }
    finally { Remove-Item $tmp -ErrorAction SilentlyContinue }
    return $map
}

function Get-WingetLatest {
    param([string]$Id)
    $ErrorActionPreference = 'Continue'   # PS 5.1: con 'Stop', el stderr de un programa redirigido lanza error
    $o = (& winget show --id $Id -e --accept-source-agreements --disable-interactivity 2>&1 | Out-String)
    # "Version:" en ingles, "Version:"/"Versión:" en espanol (con o sin acento mal decodificado)
    $m = [regex]::Match($o, '(?m)^\s*Versi\S{1,3}n:\s*(\S+)')
    if ($m.Success) { return $m.Groups[1].Value }
    return ''
}

function Get-PipInstalled {
    param([string]$Area)
    $ErrorActionPreference = 'Continue'   # PS 5.1: con 'Stop', el stderr de un programa redirigido lanza error
    $map = @{}
    $py = Get-VenvPython $Area
    if (-not (Test-Path $py)) { return $map }
    if (-not (Get-Command uv -ErrorAction SilentlyContinue)) { return $map }
    $txt = (& uv pip list --python $py --format json 2>$null | Out-String)
    if (-not $txt.Trim()) { return $map }
    try {
        foreach ($p in ($txt | ConvertFrom-Json)) { $map[(Format-PipName $p.name)] = [string]$p.version }
    } catch { }
    return $map
}

function Format-PipName { param([string]$n) return ($n.ToLower() -replace '[_.]', '-') }

function Get-PypiLatest {
    param([string]$Name)
    try { return [string](Invoke-RestMethod -Uri "https://pypi.org/pypi/$Name/json" -TimeoutSec 15).info.version } catch { return '' }
}

function Get-NpmInstalled {
    $map = @{}
    if (-not (Get-Command npm -ErrorAction SilentlyContinue)) { return $map }
    $txt = Invoke-Quiet -Exe (Get-Command npm -CommandType Application | Select-Object -First 1).Source -Arguments 'ls -g --depth=0 --json' -TimeoutSec 120
    try {
        $j = ($txt.Substring($txt.IndexOf('{'))) | ConvertFrom-Json
        if ($j.dependencies) {
            foreach ($prop in $j.dependencies.PSObject.Properties) { $map[$prop.Name] = [string]$prop.Value.version }
        }
    } catch { }
    return $map
}

function Get-NpmLatest {
    param([string]$Name)
    $enc = $Name -replace '/', '%2f'
    try { return [string](Invoke-RestMethod -Uri "https://registry.npmjs.org/$enc/latest" -TimeoutSec 15).version } catch { return '' }
}

function Get-VsCodeExtensions {
    $map = @{}
    $code = Get-Command code -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $code) { return $map }
    $txt = Invoke-Quiet -Exe $code.Source -Arguments '--list-extensions --show-versions' -TimeoutSec 40
    foreach ($line in ($txt -split "`r?`n")) {
        if ($line -match '^([^@\s]+)@(\S+)$') { $map[$matches[1].ToLower()] = $matches[2] }
    }
    return $map
}

function Get-CmdVersion {
    param([string]$Cmd, [string]$VersionArgs)
    $c = Get-Command $Cmd -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $c) { return $null }
    # Sin argumentos de version (ej. Windows Terminal) solo confirmamos que existe: ejecutarlo abriria una ventana.
    if (-not $VersionArgs) { return 'instalado' }
    # Si pedimos la version y no sale ninguna (ej. 'py -3.13' sin Python 3.13), no esta instalado.
    $v = Get-FirstVersionString (Invoke-Quiet -Exe $c.Source -Arguments $VersionArgs -TimeoutSec 60)
    if ($v) { return $v } else { return $null }
}

function Compare-ToolVersion {
    param([string]$Installed, [string]$Latest)
    if (-not $Installed) { return 'FALTA' }
    if (-not $Latest) { return 'OK' }
    $a = Get-VersionCore $Installed
    $b = Get-VersionCore $Latest
    if ($a -and $b) { if ($a -lt $b) { return 'DESACTUALIZADO' } else { return 'OK' } }
    if ($Installed -eq $Latest) { return 'OK' }
    return 'OK'
}

function Get-ToolStatus {
    # Devuelve una fila por herramienta: Area, Herramienta, Tipo, Instalada, Ultima, Estado, Detalle
    param($Tools, [switch]$SinUltimaVersion)

    $tipos = @($Tools | ForEach-Object { $_.Type } | Sort-Object -Unique)
    Update-SessionPath
    Write-Host 'Leyendo lo que ya tienes instalado...' -ForegroundColor DarkGray
    $winget = @{}; $npm = @{}; $vsc = @{}; $pipCache = @{}
    if ($tipos -contains 'winget') { $winget = Get-WingetInstalled }
    if ($tipos -contains 'npm')    { $npm = Get-NpmInstalled }
    if ($tipos -contains 'vscode') { $vsc = Get-VsCodeExtensions }

    $filas = New-Object System.Collections.ArrayList
    $n = 0; $total = @($Tools).Count
    foreach ($t in $Tools) {
        $n++
        Write-Progress -Activity 'Verificando herramientas' -Status $t.Name -PercentComplete ([int](100 * $n / [math]::Max($total, 1)))
        $inst = ''; $ult = ''; $estado = ''; $detalle = ''
        switch ($t.Type) {
            'winget' {
                $k = $t.Id.ToLower()
                $tieneCmd = $t.ContainsKey('Cmd') -and $t.Cmd
                if ($winget.ContainsKey($k)) { $inst = $winget[$k] }
                if ($tieneCmd -and (-not $inst -or -not (Get-VersionCore $inst))) {
                    # No esta en winget, o winget dice 'Unknown': preguntamos al programa
                    $va = ''; if ($t.ContainsKey('VersionArgs')) { $va = $t.VersionArgs }
                    $cv = Get-CmdVersion $t.Cmd $va
                    $major = ''; if ($t.ContainsKey('Major')) { $major = [string]$t.Major }
                    # Paquetes atados a una version mayor (Python 3.13, Java 17, .NET 10...): otra version no cuenta
                    if ($cv -and $major -and ($cv -notlike "$major.*") -and ($cv -ne $major)) { $cv = $null }
                    if ($cv) { if (-not $winget.ContainsKey($k)) { $detalle = 'instalado fuera de winget' }; $inst = $cv }
                }
                # Instalado segun winget pero el comando no responde: casi siempre es el PATH
                if ($inst -and $tieneCmd -and -not (Get-Command $t.Cmd -CommandType Application -ErrorAction SilentlyContinue)) {
                    $estado = 'REVISAR'
                    $detalle = "instalado pero '$($t.Cmd)' no esta en el PATH: cierra y abre la terminal; si sigue, reinstala con -Actualizar"
                }
                if (-not $SinUltimaVersion) { $ult = Get-WingetLatest $t.Id }
                $detalle = (($detalle, "winget: $($t.Id)") | Where-Object { $_ }) -join '; '
            }
            'pip' {
                if (-not $pipCache.ContainsKey($t.Area)) { $pipCache[$t.Area] = Get-PipInstalled $t.Area }
                $k = Format-PipName $t.Id
                if ($pipCache[$t.Area].ContainsKey($k)) { $inst = $pipCache[$t.Area][$k] }
                if (-not $SinUltimaVersion) { $ult = Get-PypiLatest $t.Id }
                $detalle = "venv: .planetsteam\venvs\$($t.Area)"
            }
            'npm' {
                if ($npm.ContainsKey($t.Id)) { $inst = $npm[$t.Id] }
                elseif ($t.ContainsKey('Cmd') -and $t.Cmd) {
                    # Respaldo si 'npm ls -g' tardo demasiado: preguntamos al propio comando
                    $cv = Get-CmdVersion $t.Cmd $t.VersionArgs
                    if ($cv) { $inst = $cv }
                }
                if (-not $SinUltimaVersion) { $ult = Get-NpmLatest $t.Id }
                $detalle = "npm -g $($t.Id)"
            }
            'vscode' {
                $k = $t.Id.ToLower()
                if ($vsc.ContainsKey($k)) { $inst = $vsc[$k] }
                $detalle = "extension: $($t.Id)"
            }
            'special' {
                $out = ''
                $c = Get-Command $t.Cmd -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
                if ($c) { $out = Invoke-Quiet -Exe $c.Source -Arguments $t.VersionArgs }
                $v = Get-FirstVersionString $out
                if ($v) { $inst = $v } else { $detalle = 'WSL 2 no esta activo: se instala como administrador (wsl --install) y pide reiniciar' }
            }
            'manual' {
                # CLI sin paquete winget/npm global: se verifica, pero se instala a mano con la indicacion Hint
                $va = ''; if ($t.ContainsKey('VersionArgs')) { $va = $t.VersionArgs }
                $cv = Get-CmdVersion $t.Cmd $va
                if ($cv) { $inst = $cv } else { $detalle = $t.Hint }
            }
            'web' {
                $estado = 'MANUAL'; $detalle = $t.Url
            }
        }
        if (-not $estado) { $estado = Compare-ToolVersion $inst $ult }
        [void]$filas.Add([pscustomobject]@{
            Area        = $t.Area
            Herramienta = $t.Name
            Tipo        = $t.Type
            Instalada   = $inst
            Ultima      = $ult
            Estado      = $estado
            Detalle     = $detalle
        })
    }
    Write-Progress -Activity 'Verificando herramientas' -Completed
    return $filas
}

function Show-StatusTable {
    param($Filas)
    $areas = @($Filas | ForEach-Object { $_.Area } | Select-Object -Unique)
    foreach ($a in $areas) {
        Write-Host ''
        Write-Host ("== {0} ==" -f $a.ToUpper()) -ForegroundColor Cyan
        foreach ($f in ($Filas | Where-Object { $_.Area -eq $a })) {
            switch ($f.Estado) {
                'OK'             { $color = 'Green';   $marca = '[OK]   ' }
                'DESACTUALIZADO' { $color = 'Yellow';  $marca = '[VIEJA]' }
                'FALTA'          { $color = 'Red';     $marca = '[FALTA]' }
                'REVISAR'        { $color = 'Yellow';  $marca = '[PATH] ' }
                default          { $color = 'DarkGray'; $marca = '[WEB]  ' }
            }
            $ver = $f.Instalada
            if ($f.Ultima) { $ver = "{0} -> ultima {1}" -f $(if ($f.Instalada) { $f.Instalada } else { '-' }), $f.Ultima }
            if ($f.Estado -eq 'MANUAL' -or $f.Estado -eq 'REVISAR') { $ver = $f.Detalle }
            elseif ($f.Tipo -eq 'manual' -and $f.Estado -eq 'FALTA') { $ver = 'a mano: ' + $f.Detalle }
            Write-Host ("  {0} {1,-36} {2}" -f $marca, $f.Herramienta, $ver) -ForegroundColor $color
        }
    }
    $ok = @($Filas | Where-Object Estado -eq 'OK').Count
    $vie = @($Filas | Where-Object Estado -eq 'DESACTUALIZADO').Count
    $fal = @($Filas | Where-Object Estado -eq 'FALTA').Count
    $web = @($Filas | Where-Object Estado -eq 'MANUAL').Count
    $rev = @($Filas | Where-Object Estado -eq 'REVISAR').Count
    Write-Host ''
    Write-Host ("Resumen: {0} OK | {1} desactualizadas | {2} faltan | {3} fuera del PATH | {4} cuentas web por crear" -f $ok, $vie, $fal, $rev, $web) -ForegroundColor White
}

function Get-SystemChecks {
    # Chequeos de la PC que no son "instalar algo" pero bloquean el curso si fallan.
    param([string[]]$Areas)
    $ErrorActionPreference = 'Continue'
    $r = New-Object System.Collections.ArrayList
    function Add-Check($n, $e, $d) { [void]$r.Add([pscustomobject]@{ Chequeo = $n; Estado = $e; Detalle = $d }) }

    # 1) Virtualizacion: sin ella no corren Docker, WSL 2 ni minikube
    $virt = $null; $hyp = $null
    try { $virt = (Get-CimInstance Win32_Processor | Select-Object -First 1).VirtualizationFirmwareEnabled } catch { }
    try { $hyp = (Get-CimInstance Win32_ComputerSystem).HypervisorPresent } catch { }
    $usaDocker = @($Areas | Where-Object { $_ -in @('ingenieria-datos', 'devops-cloud', 'web-apps', 'automatizacion') }).Count -gt 0
    if ($hyp -or $virt) { Add-Check 'Virtualizacion (Docker/WSL)' 'OK' 'activa' }
    else {
        $e = 'AVISO'; if ($usaDocker) { $e = 'FALTA' }
        Add-Check 'Virtualizacion (Docker/WSL)' $e 'APAGADA: Docker, WSL 2 y minikube no van a arrancar. Activa Intel VT-x / AMD SVM en la BIOS (Administrador de tareas > Rendimiento > CPU > Virtualizacion). Si ya dice Habilitada: bcdedit /set hypervisorlaunchtype auto (admin) y reinicia.'
    }

    # 2) Espacio libre en C:
    try {
        $c = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
        $gb = [math]::Round($c.FreeSpace / 1GB, 1)
        if ($gb -ge 40) { Add-Check 'Espacio libre en C:' 'OK' "$gb GB" }
        elseif ($gb -ge 15) { Add-Check 'Espacio libre en C:' 'AVISO' "$gb GB: alcanza para 1-2 areas; Docker e IA ocupan mucho" }
        else { Add-Check 'Espacio libre en C:' 'FALTA' "$gb GB: libera espacio antes de instalar" }
    } catch { }

    # 3) winget
    if (Get-Command winget -ErrorAction SilentlyContinue) { Add-Check 'winget' 'OK' 'disponible' }
    else { Add-Check 'winget' 'FALTA' 'Instala "App Installer" desde Microsoft Store' }

    # 4) Identidad de Git (sin mostrar el correo)
    if (Get-Command git -ErrorAction SilentlyContinue) {
        $nombre = (& git config --global user.name 2>$null); $correo = (& git config --global user.email 2>$null)
        $porCarpeta = (& git config --global --get-regexp '^includeif\.' 2>$null)
        if ($nombre -and $correo) { Add-Check 'Git: nombre y correo' 'OK' 'configurados' }
        elseif ($porCarpeta) { Add-Check 'Git: nombre y correo' 'OK' 'por carpeta (includeIf), una identidad por cuenta' }
        else { Add-Check 'Git: nombre y correo' 'FALTA' 'git config --global user.name "Tu Nombre"  y  git config --global user.email "tu@correo"' }
    }

    # 4b) Sesion de GitHub CLI (sin mostrar la cuenta)
    if (Get-Command gh -ErrorAction SilentlyContinue) {
        & gh auth status 1>$null 2>$null
        if ($LASTEXITCODE -eq 0) { Add-Check 'GitHub CLI: sesion' 'OK' 'sesion iniciada' }
        else { Add-Check 'GitHub CLI: sesion' 'AVISO' 'gh auth login  (elige GitHub.com > SSH o HTTPS > navegador)' }
    }

    # 5) Llave SSH para GitHub
    $pubs = @(Get-ChildItem (Join-Path $env:USERPROFILE '.ssh') -Filter '*.pub' -ErrorAction SilentlyContinue)
    if ($pubs.Count -gt 0) { Add-Check 'Llave SSH' 'OK' ("{0} llave(s) publica(s) en .ssh" -f $pubs.Count) }
    else { Add-Check 'Llave SSH' 'AVISO' 'ssh-keygen -t ed25519  y luego agregala en github.com/settings/keys' }

    # 6) Claves de API guardadas como variable de Windows (riesgo, y rompe 'claude rc')
    $expuestas = @()
    foreach ($v in 'ANTHROPIC_API_KEY', 'OPENAI_API_KEY', 'GEMINI_API_KEY', 'GOOGLE_API_KEY') {
        if ([Environment]::GetEnvironmentVariable($v, 'User') -or [Environment]::GetEnvironmentVariable($v, 'Machine')) { $expuestas += $v }
    }
    if ($expuestas.Count -eq 0) { Add-Check 'Claves de API en variables de Windows' 'OK' 'ninguna (bien: van en el .env de cada proyecto)' }
    else { Add-Check 'Claves de API en variables de Windows' 'AVISO' ("{0}: muevelas al .env del proyecto. ANTHROPIC_API_KEY global ademas desactiva 'claude rc'." -f ($expuestas -join ', ')) }

    return $r
}

function Show-SystemChecks {
    param($Checks)
    Write-Host ''
    Write-Host '== CHEQUEOS DE LA PC ==' -ForegroundColor Cyan
    foreach ($c in $Checks) {
        switch ($c.Estado) { 'OK' { $col = 'Green'; $m = '[OK]   ' } 'AVISO' { $col = 'Yellow'; $m = '[AVISO]' } default { $col = 'Red'; $m = '[FALTA]' } }
        Write-Host ("  {0} {1,-36} {2}" -f $m, $c.Chequeo, $c.Detalle) -ForegroundColor $col
    }
}

function Test-IsAdmin {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    return (New-Object Security.Principal.WindowsPrincipal($id)).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}
