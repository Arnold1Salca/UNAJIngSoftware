# Apaga los 4 microservicios
Get-CimInstance Win32_Process -Filter "Name='java.exe'" |
    Where-Object { $_.CommandLine -match 'ms-(config|eureka|gateway|catalogo|producto)' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force; Write-Host "Detenido PID $($_.ProcessId)" }
# Frontend Angular (ng serve)
Get-CimInstance Win32_Process -Filter "Name='node.exe'" |
    Where-Object { $_.CommandLine -match 'ng(\.js)?"? serve' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force; Write-Host "Detenido frontend PID $($_.ProcessId)" }
