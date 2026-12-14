# Segunda instancia de ms-catalogo-service en el puerto 8082 (Prueba 3: LoadBalancer)
$env:PORT = '8082'
Start-Process java -ArgumentList '-jar', "$PSScriptRoot\ms-catalogo-service\target\ms-catalogo-service-0.0.1-SNAPSHOT.jar" -WindowStyle Minimized
Write-Host "Instancia del catalogo en 8082 iniciando..." -ForegroundColor Green
