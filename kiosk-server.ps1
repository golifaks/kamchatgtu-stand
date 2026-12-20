param(
    [int]$Port = 8080,
    [string]$Root = ""
)

if ([string]::IsNullOrWhiteSpace($Root)) {
    $Root = Split-Path -Parent $MyInvocation.MyCommand.Path
}

$Root = [System.IO.Path]::GetFullPath($Root).TrimEnd('\', '/')
$RootPrefix = $Root + [System.IO.Path]::DirectorySeparatorChar

try {
    $listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, $Port)
    $listener.Start()
} catch {
    exit 0
}

function Get-MimeType([string]$ext) {
    switch ($ext.ToLower()) {
        ".html"  { return "text/html; charset=utf-8" }
        ".css"   { return "text/css; charset=utf-8" }
        ".js"    { return "application/javascript; charset=utf-8" }
        ".mjs"   { return "application/javascript; charset=utf-8" }
        ".json"  { return "application/json; charset=utf-8" }
        ".svg"   { return "image/svg+xml" }
        ".png"   { return "image/png" }
        ".jpg"   { return "image/jpeg" }
        ".jpeg"  { return "image/jpeg" }
        ".ico"   { return "image/x-icon" }
        ".txt"   { return "text/plain; charset=utf-8" }
        ".woff2" { return "font/woff2" }
        ".woff"  { return "font/woff" }
        ".ttf"   { return "font/ttf" }
        default  { return "application/octet-stream" }
    }
}

while ($true) {
    $client = $null
    $stream = $null

    try {
        $client = $listener.AcceptTcpClient()
        $stream = $client.GetStream()

        $reader = New-Object System.IO.StreamReader(
            $stream,
            [System.Text.Encoding]::ASCII,
            $false,
            1024,
            $true
        )

        $requestLine = $reader.ReadLine()

        if (-not [string]::IsNullOrWhiteSpace($requestLine)) {
            $parts = $requestLine.Split(' ')
            if ($parts.Length -ge 2) {
                $rawPath = $parts[1].Split('?')[0]

                if ($rawPath -eq '/') {
                    $rawPath = '/index.html'
                }

                $decoded = [System.Uri]::UnescapeDataString($rawPath)
                $relative = $decoded.TrimStart('/')
                $full = [System.IO.Path]::GetFullPath((Join-Path $Root $relative))

                $isInsideRoot = $full.StartsWith($RootPrefix, [System.StringComparison]::OrdinalIgnoreCase) -or
                                $full.Equals($Root, [System.StringComparison]::OrdinalIgnoreCase)

                if ($isInsideRoot -and (Test-Path -LiteralPath $full -PathType Leaf)) {
                    $bytes = [System.IO.File]::ReadAllBytes($full)
                    $ext = [System.IO.Path]::GetExtension($full)
                    $mime = Get-MimeType $ext

                    $headers =
                        "HTTP/1.1 200 OK`r`n" +
                        "Content-Type: $mime`r`n" +
                        "Content-Length: $($bytes.Length)`r`n" +
                        "Cache-Control: no-cache`r`n" +
                        "Connection: close`r`n`r`n"

                    $headerBytes = [System.Text.Encoding]::ASCII.GetBytes($headers)
                    $stream.Write($headerBytes, 0, $headerBytes.Length)
                    $stream.Write($bytes, 0, $bytes.Length)
                    $stream.Flush()
                } else {
                    $body = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found")
                    $headers =
                        "HTTP/1.1 404 Not Found`r`n" +
                        "Content-Type: text/plain; charset=utf-8`r`n" +
                        "Content-Length: $($body.Length)`r`n" +
                        "Connection: close`r`n`r`n"

                    $headerBytes = [System.Text.Encoding]::ASCII.GetBytes($headers)
                    $stream.Write($headerBytes, 0, $headerBytes.Length)
                    $stream.Write($body, 0, $body.Length)
                    $stream.Flush()
                }
            }
        }
    } catch {
    } finally {
        if ($stream) { $stream.Close() }
        if ($client) { $client.Close() }
    }
}