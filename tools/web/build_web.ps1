# Builds the browser version: build\web (the page), build\tale-of-miguel-web.zip (what itch.io takes) and a way to try it.
# Run it by double-clicking build_web.cmd in the project's folder.
#
# It works on a copy of the project, because the browser export needs the standard edition of Godot, which would rewrite
# import files here. The first run takes a few minutes. Later ones reuse that copy.
param([string]$Godot = $env:GODOT_STANDARD)
$ErrorActionPreference = 'Stop'
$project = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
if (-not $Godot) { $Godot = Join-Path (Split-Path $project) 'Godot-4.8-web-tools\Godot_v4.8-stable_win64_console.exe' }
if (-not (Test-Path $Godot)) { throw "I need the standard edition of Godot 4.8 with its web export templates. It isn't at $Godot. Set GODOT_STANDARD to where it is." }

$build = Join-Path $project 'build'
$copy = Join-Path $build 'work'
$web = Join-Path $build 'web'
$zip = Join-Path $build 'tale-of-miguel-web.zip'
New-Item -ItemType Directory -Force $copy, (Join-Path $build 'check_user') | Out-Null
Set-Content (Join-Path $build '.gdignore') '' -Encoding ascii

Write-Host 'Copying the project...'
$skip = '.git', '.godot', 'build', 'docs', 'optional', 'runtime', 'tools', 'game\tests' | ForEach-Object { Join-Path $project $_ }
robocopy $project $copy /MIR /XD @skip (Join-Path $copy '.godot') /XF '*.cs' '*.cs.uid' '.git' 'build_web.cmd' 'export_presets.cfg' /NFL /NDL /NJH /NJS /NP | Out-Null
if ($LASTEXITCODE -ge 8) { throw "Copying failed ($LASTEXITCODE)." }
Copy-Item (Join-Path $PSScriptRoot 'export_presets.cfg') $copy

function Invoke-Godot([string]$what, [string[]]$with, [switch]$Roughly, [string]$In = $copy) {
	Write-Host "$what..."
	$log = Join-Path $build 'build_log.txt'
	$ErrorActionPreference = 'Continue'
	# Saves and options go to a folder of their own, not to the player's.
	$home_folders = $env:APPDATA, $env:LOCALAPPDATA
	try {
		$env:APPDATA = $env:LOCALAPPDATA = Join-Path $build 'check_user'
		& $Godot --headless --path $In @with *> $log
		$code = $LASTEXITCODE
	}
	finally { $env:APPDATA, $env:LOCALAPPDATA = $home_folders }
	$ErrorActionPreference = 'Stop'
	$bad = Select-String -Path $log -Pattern 'SCRIPT ERROR', 'Parse Error', 'Export failed', 'export template' -SimpleMatch
	if ($Roughly) { return }
	if ($code -ne 0 -or $bad) { $bad | Select-Object -First 10 | ForEach-Object { Write-Host $_.Line }; throw "$what went wrong. The whole story is in $log." }
}

# The first time round, files refer to others that aren't imported yet. The second time nothing may be missing.
Invoke-Godot 'Importing' @('--import') -Roughly
Invoke-Godot 'Checking the import' @('--import')
if (Test-Path $web) { Remove-Item $web -Recurse -Force }
New-Item -ItemType Directory $web | Out-Null
Invoke-Godot 'Exporting' @('--export-release', 'Web', (Join-Path $web 'index.html'))
if (-not (Test-Path (Join-Path $web 'index.pck'))) { throw 'Godot made no game file.' }

Copy-Item (Join-Path $project 'THIRD_PARTY.md'), (Join-Path $project 'game\gothic\fonts\*_LICENSE.txt') $web

Invoke-Godot 'Opening everything in the package' @('--main-pack', (Join-Path $web 'index.pck'), '--script', (Join-Path $PSScriptRoot 'check_package.gd')) -In $web
if (-not (Select-String -Path (Join-Path $build 'build_log.txt') -Pattern 'OPENED \d{3,}')) { throw 'The package was not checked.' }

Write-Host 'Packing...'
Add-Type -AssemblyName System.IO.Compression.FileSystem
if (Test-Path $zip) { Remove-Item $zip }
[IO.Compression.ZipFile]::CreateFromDirectory($web, $zip, [IO.Compression.CompressionLevel]::Optimal, $false)
Copy-Item (Join-Path $PSScriptRoot 'serve.ps1') $build
Copy-Item (Join-Path $PSScriptRoot 'Play in browser.cmd') $build

# The dialogue editor would find these when the project is opened, and list them in project.godot. The next run copies them again.
Get-ChildItem $copy -Recurse -File -Filter '*.dialogue' | Remove-Item

$size = (Get-ChildItem $web -Recurse -File | Measure-Object Length -Sum).Sum
Write-Host ('Done. {0:N1} MB, {1:N1} MB zipped.' -f ($size / 1MB), ((Get-Item $zip).Length / 1MB))
Write-Host "To play: double-click `"Play in browser.cmd`" in $build"
