# Script de Despliegue Automatizado en Kubernetes para JoanVector
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  DESPLIEGUE CLUSTER KUBERNETES - JOANVECTOR STACK        " -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

$KUBECTL = "kubectl"
if (Get-Command "kubectl" -ErrorAction SilentlyContinue) {
    $KUBECTL = "kubectl"
} elseif (Test-Path "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\Kubernetes.kubectl_Microsoft.Winget.Source_8wekyb3d8bbwe\kubectl.exe") {
    $KUBECTL = "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\Kubernetes.kubectl_Microsoft.Winget.Source_8wekyb3d8bbwe\kubectl.exe"
}

Write-Host "1. Creando Namespace 'joanvector'..." -ForegroundColor Yellow
& $KUBECTL apply -f k8s/00-namespace.yaml

Write-Host "2. Desplegando Backend API (FastAPI + AI Guardrail)..." -ForegroundColor Yellow
& $KUBECTL apply -f k8s/01-backend.yaml

Write-Host "3. Desplegando Frontend Web (React + Vite + CompenHack)..." -ForegroundColor Yellow
& $KUBECTL apply -f k8s/02-frontend.yaml

Write-Host "4. Desplegando Prometheus (Scraping de Metricas de Seguridad)..." -ForegroundColor Yellow
& $KUBECTL apply -f k8s/03-prometheus.yaml

Write-Host "5. Desplegando Grafana con Dashboards y Datasources Auto-configurados..." -ForegroundColor Yellow
& $KUBECTL apply -f k8s/04-grafana.yaml

Write-Host "6. Configurando Ingress y Autoscaling Horizontal (HPA)..." -ForegroundColor Yellow
& $KUBECTL apply -f k8s/05-ingress-hpa.yaml

Write-Host "`n✓ Estado de los servicios en el cluster:" -ForegroundColor Green
& $KUBECTL get all -n joanvector

Write-Host "`n==========================================================" -ForegroundColor Cyan
Write-Host "  DESPLIEGUE EN CLUSTER FINALIZADO EXITOSAMENTE           " -ForegroundColor Green
Write-Host "  - Frontend:   http://<NodeIP>:30080                     " -ForegroundColor White
Write-Host "  - Backend:    http://<NodeIP>:30800                     " -ForegroundColor White
Write-Host "  - Prometheus: http://<NodeIP>:30090                     " -ForegroundColor White
Write-Host "  - Grafana:    http://<NodeIP>:30300 (Dashboard listo)   " -ForegroundColor White
Write-Host "==========================================================" -ForegroundColor Cyan
