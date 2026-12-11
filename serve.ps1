$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
if ($args.Count -ge 1 -and $args[0]) {
  $root = $args[0]
}

$port = 8080
$prefix = "http://127.0.0.1:$port/"

$mime = @{
  ".html" = "text/html; charset=utf-8"
  ".js"   = "application/javascript; charset=utf-8"
  ".css"  = "text/css; charset=utf-8"
  ".json" = "application/json; charset=utf-8"
  ".svg"  = "image/svg+xml"
  ".png"  = "image/png"
  ".jpg"  = "image/jpeg"
  ".jpeg" = "image/jpeg"
  ".webp" = "image/webp"
  ".avif" = "image/avif"
  ".woff" = "font/woff"
  ".woff2"= "font/woff2"
  ".ttf"  = "font/ttf"
  ".ico"  = "image/x-icon"
  ".xml"  = "application/xml"
  ".txt"  = "text/plain; charset=utf-8"
  ".map"  = "application/json"
}

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($prefix)

try {
  $listener.Start()
} catch {
  $port = 5500
  $prefix = "http://127.0.0.1:$port/"
  $listener = New-Object System.Net.HttpListener
  $listener.Prefixes.Add($prefix)
  $listener.Start()
}

Write-Host "TTK Hermes: $prefix"
Write-Host "Keep this window open."
Start-Process $prefix

while ($listener.IsListening) {
  $context = $listener.GetContext()
  $requestPath = [Uri]::UnescapeDataString($context.Request.Url.LocalPath)
  if ([string]::IsNullOrWhiteSpace($requestPath) -or $requestPath -eq "/") {
    $requestPath = "/index.html"
  }

  $relative = $requestPath.TrimStart("/").Replace("/", [IO.Path]::DirectorySeparatorChar)
  $fullPath = [IO.Path]::GetFullPath((Join-Path $root $relative))
  $rootFull = [IO.Path]::GetFullPath($root)
  if (-not $rootFull.EndsWith([IO.Path]::DirectorySeparatorChar)) {
    $rootFull = $rootFull + [IO.Path]::DirectorySeparatorChar
  }

  if (-not $fullPath.StartsWith($rootFull, [StringComparison]::OrdinalIgnoreCase)) {
    $context.Response.StatusCode = 403
    $context.Response.Close()
    continue
  }

  if ((Test-Path $fullPath -PathType Container)) {
    $fullPath = Join-Path $fullPath "index.html"
  } elseif (-not (Test-Path $fullPath)) {
    $asDir = Join-Path $fullPath "index.html"
    if (Test-Path $asDir) {
      $fullPath = $asDir
    }
  }

  if (Test-Path $fullPath -PathType Leaf) {
    $bytes = [IO.File]::ReadAllBytes($fullPath)
    $ext = [IO.Path]::GetExtension($fullPath).ToLowerInvariant()
    if ($mime.ContainsKey($ext)) {
      $context.Response.ContentType = $mime[$ext]
    } else {
      $context.Response.ContentType = "application/octet-stream"
    }
    $context.Response.StatusCode = 200
    $context.Response.ContentLength64 = $bytes.Length
    if ($context.Request.HttpMethod -ne "HEAD") {
      $context.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    }
  } else {
    $context.Response.StatusCode = 404
    $msg = [Text.Encoding]::UTF8.GetBytes("Not found")
    $context.Response.OutputStream.Write($msg, 0, $msg.Length)
  }

  $context.Response.Close()
}
