# Runs every test of the game: each scene called *_test.tscn anywhere under game.
# A new test needs no list to be put on. Each one gets a user folder of its own, so no saved game is touched.
#   powershell -ExecutionPolicy Bypass -File tools\run_tests.ps1 [-Only pane,review] [-AtOnce 3]
param([string[]]$Only = @(), [int]$AtOnce = 3, [int]$Minutes = 6, [string]$Godot = "")
$root = Split-Path $PSScriptRoot -Parent
if (-not $Godot) { $Godot = Join-Path (Split-Path $root -Parent) "Godot-4.8-web-tools\Godot_v4.8-stable_win64_console.exe" }
if (-not (Test-Path $Godot)) { Write-Host "Godot isn't at $Godot. Give its place with -Godot."; exit 1 }
$Only = @($Only | ForEach-Object { $_ -split "," } | Where-Object { $_ })
$out = Join-Path $env:TEMP ("miguel_tests_" + (Get-Date -Format "yyyyMMdd_HHmmss"))
New-Item -ItemType Directory $out | Out-Null

$todo = New-Object System.Collections.Queue
Get-ChildItem (Join-Path $root "game") -Recurse -Filter "*_test.tscn" | Sort-Object Name | ForEach-Object {
	$name = $_.BaseName -replace "_test$", ""
	$path = "res://" + $_.FullName.Substring($root.Length + 1).Replace("\", "/")
	# The longest ones can be run as two halves.
	if (Select-String -Path ($_.FullName -replace "\.tscn$", ".gd") -Pattern '"--scenes"' -Quiet) {
		$todo.Enqueue(@("$name-rules", $path, "-- --rules")); $todo.Enqueue(@("$name-scenes", $path, "-- --scenes"))
	} else { $todo.Enqueue(@($name, $path, "")) }
}
if ($Only.Count) { $kept = @($todo.ToArray() | Where-Object { $Only -contains ($_[0] -split "-")[0] }); $todo.Clear(); $kept | ForEach-Object { $todo.Enqueue($_) } }

$failed = 0; $count = $todo.Count; $running = @()
while ($todo.Count -or $running.Count) {
	while ($todo.Count -and $running.Count -lt $AtOnce) {
		$one = $todo.Dequeue()
		$user = Join-Path $out ("user_" + $one[0]); New-Item -ItemType Directory $user | Out-Null
		$before = $env:APPDATA, $env:LOCALAPPDATA
		$env:APPDATA = $user; $env:LOCALAPPDATA = $user
		$log = Join-Path $out ($one[0] + ".log")
		$process = Start-Process $Godot -ArgumentList "--headless --path `"$root`" $($one[1]) $($one[2])" -PassThru -WindowStyle Hidden -RedirectStandardOutput $log -RedirectStandardError "$log.err"
		$null = $process.Handle # or there is no exit code later
		$env:APPDATA, $env:LOCALAPPDATA = $before
		$running += @{ Name = $one[0]; Process = $process; Log = $log; Since = Get-Date }
	}
	Start-Sleep -Milliseconds 500
	$still = @()
	foreach ($one in $running) {
		$why = ""
		if (-not $one.Process.HasExited) {
			if (Select-String -Path "$($one.Log).err" -Pattern "Failed to load script .*_test\.gd" -Quiet) { $why = "doesn't compile" }
			elseif (((Get-Date) - $one.Since).TotalMinutes -gt $Minutes) { $why = "took too long" }
			else { $still += $one; continue }
			$one.Process.Kill(); $one.Process.WaitForExit()
		} elseif ($one.Process.ExitCode) { $why = "failed" }
		# A script error ends a test's function without failing it. The one of the saves' little picture only comes without a window.
		if (-not $why -and (Get-Content "$($one.Log).err" -Raw) -match "SCRIPT ERROR:[^\n]*\n\s+at: (?!grab_screenshot)") { $why = "stopped by a script error" }
		$seconds = [int]((Get-Date) - $one.Since).TotalSeconds
		if ($why) { $failed++; Write-Host "FAILED  $($one.Name), $why, ${seconds}s, see $($one.Log)" } else { Write-Host "passed  $($one.Name), ${seconds}s" }
	}
	$running = $still
}
Write-Host "$($count - $failed) of $count passed. Logs: $out"
exit [int]($failed -gt 0)
