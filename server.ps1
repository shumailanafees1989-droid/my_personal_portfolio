# Simple, robust PowerShell HTTP Server for Shumaila Nafees Portfolio
$port = 8080
$rootDir = $PSScriptRoot

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://127.0.0.1:$port/")

try {
    $listener.Start()
    Write-Host "Server running at http://127.0.0.1:$port/"
} catch {
    Write-Host "Failed to start on port $port, trying 8081..."
    $port = 8081
    $listener = New-Object System.Net.HttpListener
    $listener.Prefixes.Add("http://127.0.0.1:$port/")
    $listener.Start()
    Write-Host "Server running at http://127.0.0.1:$port/"
}

$mimeTypes = @{
    ".html" = "text/html; charset=utf-8"
    ".css"  = "text/css; charset=utf-8"
    ".js"   = "application/javascript; charset=utf-8"
    ".mjs"  = "application/javascript; charset=utf-8"
    ".json" = "application/json; charset=utf-8"
    ".png"  = "image/png"
    ".jpg"  = "image/jpeg"
    ".jpeg" = "image/jpeg"
    ".gif"  = "image/gif"
    ".svg"  = "image/svg+xml"
    ".ico"  = "image/x-icon"
    ".txt"  = "text/plain; charset=utf-8"
    ".webp" = "image/webp"
    ".mp4"  = "video/mp4"
    ".webm" = "video/webm"
}

while ($listener.IsListening) {
    try {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        $isHead = ($request.HttpMethod -eq "HEAD")

        $rawPath = $request.Url.LocalPath
        if ($rawPath -eq "/" -or [string]::IsNullOrWhiteSpace($rawPath)) {
            $rawPath = "/index.html"
        }

        # Normalize relative path and guard against path traversal
        $cleanPath = [System.Uri]::UnescapeDataString($rawPath).TrimStart("/")
        $relPath = $cleanPath.Replace("/", [System.IO.Path]::DirectorySeparatorChar)
        $rootFull = [System.IO.Path]::GetFullPath($rootDir)
        $filePath = [System.IO.Path]::GetFullPath((Join-Path $rootFull $relPath))
        if (-not $filePath.StartsWith($rootFull, [System.StringComparison]::OrdinalIgnoreCase)) {
            $response.StatusCode = 404
            if (-not $isHead) {
                $errBytes = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found")
                $response.ContentLength64 = $errBytes.Length
                $response.OutputStream.Write($errBytes, 0, $errBytes.Length)
            }
            $response.Close()
            continue
        }

        # Check directory index (e.g. /media/web/pizza-crm/)
        if (Test-Path $filePath -PathType Container) {
            $candidateIndex = Join-Path $filePath "index.html"
            if (Test-Path $candidateIndex -PathType Leaf) {
                $filePath = $candidateIndex
            }
        }

        # Friendly aliases for pizza crm
        if (-not (Test-Path $filePath -PathType Leaf)) {
            if ($cleanPath -match "^(pizza|pizza-crm|pizza%20crm)") {
                $pizzaCandidate = Join-Path $rootDir "media\web\pizza-crm\index.html"
                if (Test-Path $pizzaCandidate -PathType Leaf) {
                    $filePath = $pizzaCandidate
                }
            }
        }

        # Fallback to root index.html ONLY for client-side HTML routes, NEVER for media/assets
        if (-not (Test-Path $filePath -PathType Leaf)) {
            $isMediaOrAsset = $cleanPath.StartsWith("media") -or $cleanPath -match "\.(mp4|webm|png|jpg|jpeg|gif|svg|ico|js|css|json)$"
            if (-not $isMediaOrAsset) {
                $filePath = Join-Path $rootDir "index.html"
            }
        }

        if (Test-Path $filePath -PathType Leaf) {
            $ext = [System.IO.Path]::GetExtension($filePath).ToLower()
            $mime = $mimeTypes[$ext]
            if (-not $mime) { $mime = "application/octet-stream" }

            $fileInfo = New-Object System.IO.FileInfo($filePath)
            $fileLength = $fileInfo.Length

            $response.ContentType = $mime
            $response.Headers.Add("Access-Control-Allow-Origin", "*")
            $response.Headers.Add("Accept-Ranges", "bytes")

            $rangeHeader = $request.Headers["Range"]
            if ($rangeHeader -and ($ext -eq ".mp4" -or $ext -eq ".webm")) {
                if ($rangeHeader -match "bytes=(\d+)-(\d*)") {
                    $start = [int64]$matches[1]
                    $end = if ($matches[2]) { [int64]$matches[2] } else { $fileLength - 1 }
                    if ($end -ge $fileLength) { $end = $fileLength - 1 }
                    if ($start -lt 0) { $start = 0 }
                    $contentLength = $end - $start + 1

                    $response.StatusCode = 206
                    $response.Headers.Add("Content-Range", "bytes $start-$end/$fileLength")
                    $response.ContentLength64 = $contentLength

                    if (-not $isHead) {
                        $stream = [System.IO.File]::OpenRead($filePath)
                        try {
                            $stream.Seek($start, [System.IO.SeekOrigin]::Begin) | Out-Null
                            $buffer = New-Object byte[] 65536
                            $remaining = $contentLength
                            while ($remaining -gt 0) {
                                $toRead = [System.Math]::Min([int64]65536, $remaining)
                                $read = $stream.Read($buffer, 0, [int]$toRead)
                                if ($read -le 0) { break }
                                $response.OutputStream.Write($buffer, 0, $read)
                                $remaining -= $read
                            }
                        } finally {
                            $stream.Dispose()
                        }
                    }
                    $response.Close()
                    continue
                }
            }

            $response.ContentLength64 = $fileLength
            $response.StatusCode = 200

            if (-not $isHead) {
                $stream = [System.IO.File]::OpenRead($filePath)
                try {
                    $stream.CopyTo($response.OutputStream)
                } finally {
                    $stream.Dispose()
                }
            }
        } else {
            $response.StatusCode = 404
            if (-not $isHead) {
                $errBytes = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found: $rawPath")
                $response.ContentLength64 = $errBytes.Length
                $response.OutputStream.Write($errBytes, 0, $errBytes.Length)
            }
        }
        $response.Close()
    } catch {
        # Continue listening on socket errors
    }
}
