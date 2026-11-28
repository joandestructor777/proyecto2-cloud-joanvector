# Script para detener los servicios de JoanVector
Write-Host "Deteniendo servicios locales de JoanVector..." -ForegroundColor Yellow
Get-Process -Name "uvicorn", "prometheus", "grafana-server", "node" -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "*proyecto2-cloud-joanvector*" -or $_.CommandLine -like "*joanvector*" } | Stop-Process -Force -ErrorAction SilentlyContinue
Write-Host "Servicios detenidos." -ForegroundColor Green
