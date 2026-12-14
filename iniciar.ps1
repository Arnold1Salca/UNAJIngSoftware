# Levanta los 4 microservicios en orden: config -> eureka -> catalogo -> gateway
# PostgreSQL arranca solo con Windows (servicio postgresql-x64-17).
$base = $PSScriptRoot
$auth = @{Authorization = 'Basic ' + [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes('root:123456'))}

function Wait-Url($url, $headers) {
    for ($i = 0; $i -lt 60; $i++) {
        Start-Sleep 2
        try { Invoke-WebRequest -UseBasicParsing $url -Headers $headers | Out-Null; return } catch {}
    }
    Write-Host "  (no respondio $url)" -ForegroundColor Red
}

function Start-Ms($name, $checkUrl, $headers) {
    Write-Host "Iniciando $name ..." -ForegroundColor Cyan
    Start-Process java -ArgumentList '-jar', "$base\$name\target\$name-0.0.1-SNAPSHOT.jar" -WindowStyle Minimized
    Wait-Url $checkUrl $headers
    Write-Host "  $name listo" -ForegroundColor Green
}

Start-Service postgresql-x64-17 -ErrorAction SilentlyContinue
Start-Service MySQL84 -ErrorAction SilentlyContinue
Start-Ms 'ms-config-server'    'http://localhost:7070/ms-catalogo-service/development' $auth
Start-Ms 'ms-eureka-server'    'http://localhost:8761' @{}
Start-Ms 'ms-catalogo-service' 'http://localhost:8081/categoria' @{}
Start-Ms 'ms-producto-service' 'http://localhost:8083/producto' @{}
Start-Ms 'ms-gateway-server'   'http://localhost:8080/categoria' @{}

Write-Host "Iniciando ms-frontend (Angular) ..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList '-NoExit', '-Command', "Set-Location '$base\ms-frontend'; npx ng serve -o" -WindowStyle Minimized

Write-Host ""
Write-Host "Todo listo. Abre en el navegador:" -ForegroundColor Green
Write-Host "  Frontend Angular: http://localhost:4200"
Write-Host "  Eureka:  http://localhost:8761"
Write-Host "  Gateway: http://localhost:8080/categoria"
Write-Host "  Swagger: http://localhost:8081/doc/swagger-ui.html"
Write-Host "  Producto (Gateway): http://localhost:8080/producto/1"
Write-Host "  Swagger producto:   http://localhost:8083/doc/swagger-ui.html"
Write-Host "  Config:  http://localhost:7070/ms-catalogo-service/development  (root / 123456)"
