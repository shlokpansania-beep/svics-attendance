# Tiny local web server for the Attendance System.
# Why: browsers block live Google Sheets data for pages opened directly from disk (file://).
# Served from http://localhost the page can load the sheet normally.
# Started by "Open Attendance.bat". Only serves files from this folder, only to this computer.
param([switch]$NoBrowser)

$root = [IO.Path]::GetFullPath((Split-Path -Parent $MyInvocation.MyCommand.Path)).TrimEnd('\') + '\'
$types = @{ '.html' = 'text/html; charset=utf-8'; '.csv' = 'text/csv; charset=utf-8'; '.md' = 'text/plain; charset=utf-8';
            '.webmanifest' = 'application/manifest+json'; '.png' = 'image/png'; '.webp' = 'image/webp'; '.jpg' = 'image/jpeg'; '.svg' = 'image/svg+xml'; '.ico' = 'image/x-icon' }

# Find a free port between 8080 and 8099.
$listener = $null
foreach ($p in 8080..8099) {
    try {
        $l = New-Object System.Net.HttpListener
        $l.Prefixes.Add("http://localhost:$p/")
        $l.Start(); $listener = $l; $port = $p; break
    } catch { }
}
if (-not $listener) { Write-Host 'Could not find a free port (8080-8099).'; Read-Host 'Press Enter to close'; exit 1 }

$url = "http://localhost:$port/attendance.html"
Write-Host ''
Write-Host "  Attendance System is running at  $url" -ForegroundColor Green
Write-Host '  Keep this window open while using it. Close the window to stop.'
Write-Host ''
if (-not $NoBrowser) { Start-Process $url }

while ($listener.IsListening) {
    $ctx = $listener.GetContext()
    $res = $ctx.Response
    try {
        $rel = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath.TrimStart('/'))
        if ($rel -eq '') { $rel = 'attendance.html' }
        $file = [IO.Path]::GetFullPath((Join-Path $root $rel))
        $ext = [IO.Path]::GetExtension($file).ToLower()
        if ($file.StartsWith($root, [StringComparison]::OrdinalIgnoreCase) -and $types.ContainsKey($ext) -and (Test-Path -LiteralPath $file -PathType Leaf)) {
            $bytes = [IO.File]::ReadAllBytes($file)
            $res.ContentType = $types[$ext]
            $res.Headers.Add('Cache-Control', 'no-store')
            $res.OutputStream.Write($bytes, 0, $bytes.Length)
        } else {
            $res.StatusCode = 404
        }
    } catch {
        $res.StatusCode = 500
    } finally {
        $res.Close()
    }
}
