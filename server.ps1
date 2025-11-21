# Simple HTTP Server for HTML files
$port = 8000
$url = "http://localhost:$port/"

# Create HTTP Listener
$listener = New-Object System.Net.HttpListener

# Try to add prefix and start
try {
    $listener.Prefixes.Add($url)
    $listener.Start()
    Write-Host "Server started at $url" -ForegroundColor Green
    Write-Host "Press Ctrl+C to stop the server" -ForegroundColor Yellow
    
    # Open browser after a short delay
    Start-Sleep -Seconds 1
    Start-Process $url
} catch {
    Write-Host "Error starting server: $_" -ForegroundColor Red
    Write-Host "Trying alternative method..." -ForegroundColor Yellow
    # Fallback: just open the file directly
    $htmlPath = Join-Path $PSScriptRoot "index.html"
    if (Test-Path $htmlPath) {
        Start-Process $htmlPath
        Write-Host "Opened index.html directly in browser" -ForegroundColor Green
    }
    exit
}

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        
        $localPath = $request.Url.LocalPath
        if ($localPath -eq "/" -or $localPath -eq "") {
            $localPath = "/index.html"
        }
        
        $filePath = Join-Path $PSScriptRoot $localPath.TrimStart('/')
        
        if (Test-Path $filePath) {
            $content = [System.IO.File]::ReadAllBytes($filePath)
            $response.ContentLength64 = $content.Length
            
            # Set content type
            if ($filePath.EndsWith(".html")) {
                $response.ContentType = "text/html; charset=utf-8"
            } elseif ($filePath.EndsWith(".css")) {
                $response.ContentType = "text/css"
            } elseif ($filePath.EndsWith(".js")) {
                $response.ContentType = "application/javascript"
            } else {
                $response.ContentType = "text/plain"
            }
            
            $response.StatusCode = 200
            $response.OutputStream.Write($content, 0, $content.Length)
        } else {
            $response.StatusCode = 404
            $notFound = [System.Text.Encoding]::UTF8.GetBytes("404 - File Not Found")
            $response.ContentLength64 = $notFound.Length
            $response.ContentType = "text/plain"
            $response.OutputStream.Write($notFound, 0, $notFound.Length)
        }
        
        $response.Close()
    }
} finally {
    $listener.Stop()
    Write-Host "`nServer stopped." -ForegroundColor Red
}

