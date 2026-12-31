<#
.SYNOPSIS
    Baut die neueste Version des Spiels als builds\AiPocalypse.exe.

.DESCRIPTION
    Sucht unter allen lokalen Branches den Stand mit der höchsten Version in project.godot und
    exportiert ihn in einem Temp-Ordner. Der ausgecheckte Branch und offene Änderungen bleiben
    unberührt, es wird nichts committet und nichts gepusht.
    Kompatibel mit Windows PowerShell 5.1 und PowerShell 7+.

.PARAMETER Branch
    Baut genau diesen Branch, Tag oder Commit.
.PARAMETER Here
    Baut den Projektordner, wie er gerade ist, mit allen Änderungen, die noch nicht committet sind.
.PARAMETER Run
    Startet das Spiel nach dem Bauen.
.PARAMETER Godot
    Pfad zu Godot, falls es weder im PATH noch in GODOT_BIN steht.

.EXAMPLE
    .\build
.EXAMPLE
    .\build -Run
.EXAMPLE
    .\build -Branch main
.EXAMPLE
    .\build -Here
#>

[CmdletBinding()]
param(
    [string]$Branch = "",
    [switch]$Here,
    [switch]$Run,
    [string]$Godot = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$PresetName = "Windows Desktop"
$RepoRoot = Split-Path -Parent $PSScriptRoot

# The export settings live here, because export_presets.cfg is not part of the repository.
$Preset = @'
[preset.0]

name="Windows Desktop"
platform="Windows Desktop"
runnable=true
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter="data/*.json"
exclude_filter=""
export_path=""

[preset.0.options]

binary_format/embed_pck=true
texture_format/s3tc_bptc=true
texture_format/etc2_astc=false
binary_format/architecture="x86_64"
codesign/enable=false
application/modify_resources=true
application/icon="res://assets/AiPocalypse.ico"
application/console_wrapper_icon="res://assets/AiPocalypse.ico"
application/file_version="{version}.0"
application/product_version="{version}.0"
application/company_name="TGBox"
application/product_name="A(I)Pocalypse"
application/file_description="A(I)Pocalypse"
application/copyright="© 2026 TGBox"
application/trademarks=""
'@

# Godot and git write harmless notes to stderr, Windows PowerShell would stop at the first one.
function Invoke-Tool {
    param([string]$File, [string[]]$Arguments)
    $old = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $lines = @(& $File @Arguments 2>&1 | ForEach-Object { "$_" })
        return [pscustomobject]@{ Code = $LASTEXITCODE; Lines = $lines }
    } finally {
        $ErrorActionPreference = $old
    }
}

function Invoke-Git {
    param([string[]]$Arguments)
    $result = Invoke-Tool "git" (@("-C", $RepoRoot, "-c", "core.quotepath=off") + $Arguments)
    if ($result.Code -ne 0) {
        throw "git $($Arguments[0]) ist fehlgeschlagen: $($result.Lines -join ' ')"
    }
    return $result.Lines
}

function Get-VersionIn {
    param([string[]]$Lines)
    foreach ($line in $Lines) {
        if ($line -match '^config/version="(\d+\.\d+\.\d+)"') {
            return [version]$Matches[1]
        }
    }
    return $null
}

function Find-Godot {
    foreach ($path in @($Godot, $env:GODOT_BIN)) {
        if (-not [string]::IsNullOrWhiteSpace($path)) {
            if (-not (Test-Path -LiteralPath $path)) {
                throw "Godot liegt nicht unter '$path'."
            }
            return $path
        }
    }
    foreach ($name in @("godot", "godot4", "Godot_v4*_console.exe", "Godot_v4*.exe")) {
        $found = Get-Command $name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($null -ne $found) {
            return $found.Source
        }
    }
    throw "Godot wurde nicht gefunden. Pfad angeben mit -Godot oder in GODOT_BIN eintragen."
}

# The highest version wins. If two branches share it, the younger commit does.
function Find-Newest {
    $all = foreach ($line in (Invoke-Git @("for-each-ref", "--format=%(committerdate:unix) %(refname:short)", "refs/heads"))) {
        $date, $name = $line -split " ", 2
        $file = Invoke-Tool "git" @("-C", $RepoRoot, "show", "refs/heads/${name}:project.godot")
        $version = Get-VersionIn $file.Lines
        if ($file.Code -eq 0 -and $null -ne $version) {
            [pscustomobject]@{ Name = $name; Version = $version; Date = [long]$date }
        }
    }
    $best = $all | Sort-Object Version, Date -Descending | Select-Object -First 1
    if ($null -eq $best) {
        throw "Kein lokaler Branch enthält eine project.godot mit Version."
    }
    return $best.Name
}

function Copy-Project {
    param([string]$Target)
    if ($Here) {
        foreach ($file in (Invoke-Git @("ls-files", "--cached", "--others", "--exclude-standard"))) {
            $from = Join-Path $RepoRoot $file
            if (Test-Path -LiteralPath $from -PathType Leaf) {
                $to = Join-Path $Target $file
                New-Item -ItemType Directory -Force -Path (Split-Path -Parent $to) | Out-Null
                Copy-Item -LiteralPath $from -Destination $to
            }
        }
        return "Projektordner"
    }
    $source = if ($Branch -ne "") { $Branch } else { Find-Newest }
    $parsed = Invoke-Tool "git" @("-C", $RepoRoot, "rev-parse", "--verify", "--short", "$source^{commit}")
    if ($parsed.Code -ne 0) {
        throw "Es gibt keinen Branch, Tag oder Commit namens '$source'."
    }
    $commit = $parsed.Lines | Select-Object -First 1
    $zip = "$Target.zip"
    try {
        Invoke-Git @("archive", "--format=zip", "-o", $zip, $commit) | Out-Null
        Expand-Archive -LiteralPath $zip -DestinationPath $Target -Force
    } finally {
        Remove-Item -LiteralPath $zip -Force -ErrorAction SilentlyContinue
    }
    return "$source, $commit"
}

function Export-Game {
    param([string]$Project, [string]$GodotBin, [version]$Version)
    $exe = Join-Path $Project "builds\AiPocalypse.exe"
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $exe) | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $Project "export_presets.cfg"), $Preset.Replace("{version}", "$Version"), (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "Godot liest das Projekt ein ..."
    Invoke-Tool $GodotBin @("--headless", "--path", $Project, "--import") | Out-Null
    Write-Host "Godot baut die Exe ..."
    $result = Invoke-Tool $GodotBin @("--headless", "--path", $Project, "--export-release", $PresetName, $exe)
    # A script that does not compile would end up in the exe all the same.
    $broken = @($result.Lines | Where-Object { $_ -match "SCRIPT ERROR|Parse Error" })
    if ($result.Code -ne 0 -or $broken.Count -gt 0 -or -not (Test-Path -LiteralPath $exe)) {
        $result.Lines | Where-Object { $_ -match "error|template" } | Select-Object -First 15 | ForEach-Object { Write-Host "  $_" }
        if (($result.Lines -join "`n") -match "export[ _]template") {
            throw "Es fehlen die Export-Vorlagen für diese Godot-Version. Einmal in Godot laden: Editor > Exportvorlagen verwalten > Herunterladen und installieren."
        }
        throw "Der Export ist fehlgeschlagen."
    }
    # Godot only warns if it could not write the logo and the details, the exe would keep its own.
    $details = (Get-Item -LiteralPath $exe).VersionInfo
    if ($details.ProductName -ne "A(I)Pocalypse" -or $details.FileVersion -ne "$Version.0") {
        $result.Lines | Where-Object { $_ -match "error|warning|icon|rcedit" } | Select-Object -First 15 | ForEach-Object { Write-Host "  $_" }
        throw "Logo und Dateieigenschaften fehlen in der Exe."
    }
    return $exe
}

$started = Get-Date
$work = Join-Path ([System.IO.Path]::GetTempPath()) ("aipocalypse-build-" + [guid]::NewGuid().ToString("N"))
try {
    if ($Here -and $Branch -ne "") {
        throw "-Here und -Branch schließen sich aus."
    }
    $godotBin = Find-Godot
    New-Item -ItemType Directory -Path $work | Out-Null
    $origin = Copy-Project $work
    $version = Get-VersionIn (Get-Content -LiteralPath (Join-Path $work "project.godot"))
    Write-Host "A(I)Pocalypse $version ($origin)" -ForegroundColor Cyan
    if (-not $Here -and @(Invoke-Git @("status", "--porcelain")).Count -gt 0) {
        Write-Host "Hinweis: Änderungen ohne Commit sind nicht dabei. Mit -Here werden sie mitgebaut." -ForegroundColor Yellow
    }
    $built = Export-Game $work $godotBin $version
    $target = Join-Path $RepoRoot "builds\AiPocalypse.exe"
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $target) | Out-Null
    try {
        Copy-Item -LiteralPath $built -Destination $target -Force
    } catch {
        throw "'$target' lässt sich nicht ersetzen. Läuft das Spiel noch?"
    }
    # Explorer remembers the logo of an older exe with the same name.
    Invoke-Tool "ie4uinit.exe" @("-show") | Out-Null
    $size = [math]::Round((Get-Item -LiteralPath $target).Length / 1MB)
    $seconds = [math]::Round(((Get-Date) - $started).TotalSeconds)
    Write-Host "Fertig nach $seconds s: $target ($size MB, Version $version)" -ForegroundColor Green
    if ($Run) {
        Start-Process -FilePath $target
    }
} catch {
    Write-Host "Fehler: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
} finally {
    if (Test-Path -LiteralPath $work) {
        Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
    }
}
