# Hands the browser version to a browser on this computer, and to nothing else: it listens on 127.0.0.1 only.
param([int]$Port = 8061, [switch]$NoBrowser)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot 'web')).Path
$address = "http://127.0.0.1:$Port/"
$kinds = @{ '.html' = 'text/html; charset=utf-8'; '.js' = 'text/javascript'; '.mjs' = 'text/javascript'; '.json' = 'application/json'; '.py' = 'text/plain'; '.zip' = 'application/zip'; '.wasm' = 'application/wasm'; '.pck' = 'application/octet-stream'; '.png' = 'image/png' }
$listener = New-Object Net.Sockets.TcpListener ([Net.IPAddress]::Loopback), $Port
$listener.ExclusiveAddressUse = $true
try { $listener.Start() } catch {
	Write-Host "Port $Port is already in use. If the game is already running in another window like this one, just go to $address"
	Write-Host 'It has to be this same address every time, because the browser keeps your saved game with it.'
	if (-not $NoBrowser) { Read-Host 'Press Enter to close' | Out-Null }
	exit 1
}
Write-Host "The Tale of Miguel is at $address"
Write-Host 'Leave this window open while you play. Close it when you are done.'
if (-not $NoBrowser) { Start-Process $address }

# Browsers open spare connections that stay silent, so several are looked after at once.
$waiting = New-Object Collections.ArrayList
while ($true) {
	while ($listener.Pending()) { $client = $listener.AcceptTcpClient(); $client.SendTimeout = 30000; [void]$waiting.Add(@{ client = $client; text = ''; since = [DateTime]::UtcNow }) }
	$busy = $false
	foreach ($one in @($waiting)) {
		$client = $one.client
		try {
			if ($client.Available -gt 0) {
				$busy = $true
				$stream = $client.GetStream()
				$buffer = New-Object byte[] 8192
				$got = $stream.Read($buffer, 0, $buffer.Length)
				$one.text += [Text.Encoding]::ASCII.GetString($buffer, 0, $got)
				if (-not $one.text.Contains("`r`n`r`n")) { if ($one.text.Length -gt 65536) { throw 'too long' }; continue }
				$first = $one.text.Split("`r")[0].Split(' ')
				$path = [Uri]::UnescapeDataString($first[1].Split('?')[0]).TrimStart('/')
				if ($path -eq '') { $path = 'index.html' }
				$file = [IO.Path]::GetFullPath((Join-Path $root $path))
				$state = '200 OK'
				if ($first[0] -notin 'GET', 'HEAD') { $state = '405 Method Not Allowed' }
				elseif (-not $file.StartsWith($root + '\') -or -not [IO.File]::Exists($file)) { $state = '404 Not Found' }
				$body = New-Object byte[] 0
				$kind = 'text/plain'
				if ($state -eq '200 OK') { $body = [IO.File]::ReadAllBytes($file); $kind = $kinds[[IO.Path]::GetExtension($file)]; if (-not $kind) { $kind = 'application/octet-stream' } }
				$head = [Text.Encoding]::ASCII.GetBytes("HTTP/1.1 $state`r`nContent-Type: $kind`r`nContent-Length: $($body.Length)`r`nCache-Control: no-cache`r`nConnection: close`r`n`r`n")
				$stream.Write($head, 0, $head.Length)
				if ($first[0] -ne 'HEAD') { $stream.Write($body, 0, $body.Length) }
				$stream.Flush()
				$client.Close()
				$waiting.Remove($one)
			} elseif (([DateTime]::UtcNow - $one.since).TotalSeconds -gt 60) { $client.Close(); $waiting.Remove($one) }
		} catch { $client.Close(); $waiting.Remove($one) }
	}
	if (-not $busy) { Start-Sleep -Milliseconds 10 }
}
