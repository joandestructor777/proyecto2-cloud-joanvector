# JoanVector Full Stack Launcher (Backend, Prometheus, Grafana, Frontend)
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  INICIANDO STACK COMPLETO LOCAL - JOANVECTOR CIBERSEGURIDAD" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

$ROOT_DIR = $PSScriptRoot

# 1. Backend API (FastAPI)
Write-Host "1. Levantando Backend API en http://localhost:8000..." -ForegroundColor Yellow
$BackendProc = Start-Process -FilePath "$ROOT_DIR\backend\venv\Scripts\python.exe" -ArgumentList "-m uvicorn app.main:app --host 0.0.0.0 --port 8000" -WorkingDirectory "$ROOT_DIR\backend" -PassThru -WindowStyle Hidden
Write-Host "   -> PID Backend: $($BackendProc.Id)" -ForegroundColor Gray

# 2. Prometheus
Write-Host "2. Levantando Prometheus en http://localhost:9090..." -ForegroundColor Yellow
$PrometheusExe = "$ROOT_DIR\monitoring\bin\prometheus_extracted\prometheus-3.16.0.windows-amd64\prometheus.exe"
$PrometheusConfig = "$ROOT_DIR\monitoring\prometheus.yml"
$PrometheusStorage = "$ROOT_DIR\monitoring\data\prometheus"
New-Item -ItemType Directory -Force -Path $PrometheusStorage | Out-Null

$PromProc = Start-Process -FilePath $PrometheusExe -ArgumentList "--config.file=`"$PrometheusConfig`" --storage.tsdb.path=`"$PrometheusStorage`" --web.listen-address=`"0.0.0.0:9090`"" -WorkingDirectory "$ROOT_DIR\monitoring" -PassThru -WindowStyle Hidden
Write-Host "   -> PID Prometheus: $($PromProc.Id)" -ForegroundColor Gray

# 3. Grafana
Write-Host "3. Levantando Grafana en http://localhost:3000..." -ForegroundColor Yellow
$GrafanaHome = "$ROOT_DIR\monitoring\bin\grafana_extracted\grafana-8.5.27"
$GrafanaExe = "$GrafanaHome\bin\grafana-server.exe"
$GrafanaConfig = "$GrafanaHome\conf\custom.ini"

$GrafanaProc = Start-Process -FilePath $GrafanaExe -ArgumentList "--config=`"$GrafanaConfig`" --homepath=`"$GrafanaHome`"" -WorkingDirectory $GrafanaHome -PassThru -WindowStyle Hidden
Write-Host "   -> PID Grafana: $($GrafanaProc.Id)" -ForegroundColor Gray

# 4. Frontend
Write-Host "4. Levantando Frontend (Vite) en http://localhost:5173..." -ForegroundColor Yellow
$FrontProc = Start-Process -FilePath "npm.cmd" -ArgumentList "run dev -- --host 0.0.0.0 --port 5173" -WorkingDirectory "$ROOT_DIR\frontend" -PassThru -WindowStyle Hidden
Write-Host "   -> PID Frontend: $($FrontProc.Id)" -ForegroundColor Gray

Write-Host "`nEsperando inicialización de servicios (5 segundos)..." -ForegroundColor Yellow
Start-Sleep -Seconds 5

Write-Host "==========================================================" -ForegroundColor Green
Write-Host "  TODOS LOS SERVICIOS ESTÁN ACTIVOS Y FUNCIONANDO:         " -ForegroundColor Green
Write-Host "  - Frontend Web (CompenHack + SOC): http://localhost:5173 " -ForegroundColor Cyan
Write-Host "  - Backend API (FastAPI + AI Guard): http://localhost:8000 " -ForegroundColor Cyan
Write-Host "  - Métricas Prometheus crudas:     http://localhost:8000/metrics " -ForegroundColor Cyan
Write-Host "  - Servidor Prometheus:           http://localhost:9090 " -ForegroundColor Cyan
Write-Host "  - Dashboard Grafana (Métricas):  http://localhost:3000 " -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Green
