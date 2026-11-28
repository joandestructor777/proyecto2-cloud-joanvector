# Guía de Despliegue de JoanVector en Kubernetes y Stack de Monitoreo con Grafana

Este documento detalla la arquitectura completa de despliegue en clúster Kubernetes y la infraestructura de observabilidad con Prometheus y Grafana para **JoanVector: AI Cybersecurity Guardrail & Perimeter Threat Gateway**.

---

## 1. Arquitectura de Despliegue en Kubernetes (`k8s/`)

El clúster está configurado bajo el namespace aislado `joanvector` e incluye todos los manifiestos listos para producción:

| Archivo | Tipo de Recurso | Descripción |
| :--- | :--- | :--- |
| [00-namespace.yaml](file:///c:/Users/Usuario/Desktop/proyecto2-cloud-joanvector/k8s/00-namespace.yaml) | `Namespace` | Crea el espacio de nombres aislado `joanvector` con etiquetas estándar de Kubernetes. |
| [01-backend.yaml](file:///c:/Users/Usuario/Desktop/proyecto2-cloud-joanvector/k8s/01-backend.yaml) | `ConfigMap`, `Deployment`, `Service` | 2 réplicas del backend FastAPI con `livenessProbe` y `readinessProbe` apuntando a `/health`. Expuesto en NodePort `30800`. |
| [02-frontend.yaml](file:///c:/Users/Usuario/Desktop/proyecto2-cloud-joanvector/k8s/02-frontend.yaml) | `Deployment`, `Service` | 2 réplicas del frontend React/Vite/Nginx sirviendo la consola SOC y CompenHack. Expuesto en NodePort `30080`. |
| [03-prometheus.yaml](file:///c:/Users/Usuario/Desktop/proyecto2-cloud-joanvector/k8s/03-prometheus.yaml) | `ConfigMap`, `Deployment`, `Service` | Servidor Prometheus con scraping automático cada 5s hacia `backend-service:8000/metrics`. Expuesto en NodePort `30090`. |
| [04-grafana.yaml](file:///c:/Users/Usuario/Desktop/proyecto2-cloud-joanvector/k8s/04-grafana.yaml) | `ConfigMap`, `Deployment`, `Service` | Servidor Grafana con datasource Prometheus pre-aprovisionado y login anónimo. Expuesto en NodePort `30300`. |
| [05-ingress-hpa.yaml](file:///c:/Users/Usuario/Desktop/proyecto2-cloud-joanvector/k8s/05-ingress-hpa.yaml) | `Ingress`, `HPA` | Reglas Ingress para enrutamiento (`/`, `/api`, `/metrics`, `/grafana`) y autoescalado horizontal (2 a 10 réplicas por CPU). |
| [deploy-cluster.ps1](file:///c:/Users/Usuario/Desktop/proyecto2-cloud-joanvector/k8s/deploy-cluster.ps1) | `Script PowerShell` | Despliegue y validación automatizada de todo el clúster con un solo comando. |

---

## 2. Métricas de Ciberseguridad en Prometheus (`/metrics`)

El backend de JoanVector expone telemetría nativa de ciberseguridad a través del endpoint `/metrics`:

1. **`joanvector_requests_total`** (Counter): Total de peticiones HTTP procesadas por el gateway con etiquetas `method`, `endpoint` y `status`.
2. **`joanvector_threats_detected_total`** (Counter): Amenazas detectadas clasificadas por la taxonomía OWASP LLM (`category`, `severity`, `action`).
3. **`joanvector_mitigations_blocked_total`** (Counter): Total de ataques mitigados de raíz con código HTTP 403 Forbidden.
4. **`joanvector_threat_score_ratio`** (Histogram): Distribución del nivel de riesgo heurístico (0 a 100%) asignado por la matriz de reglas.
5. **`joanvector_inspection_duration_seconds`** (Histogram): Tiempo de latencia de inspección heurística en milisegundos.
6. **`joanvector_active_rules_total`** (Gauge): Número de políticas y patrones regex de seguridad cargados en memoria.
7. **`joanvector_forensic_audits_total`** (Counter): Evidencias forenses inmutables persistidas en base de datos.

---

## 3. Catálogo de Paneles y Gráficas en Grafana

El panel **JoanVector - AI Security Guardrail & Perimeter Threat Metrics** (`uid: joanvector-soc-metrics`) contiene:

| Nombre del Panel | Tipo de Gráfica | Métrica / Expresión PromQL | ¿Qué hace y qué muestra? |
| :--- | :--- | :--- | :--- |
| **Total Solicitudes Procesadas** | `Stat (Área)` | `sum(joanvector_requests_total)` | Muestra el volumen acumulado de peticiones recibidas por el gateway perimetral JoanVector (HTTP 200, 403, 422). |
| **Ataques Mitigados y Bloqueados (403)** | `Stat (Alerta)` | `sum(joanvector_mitigations_blocked_total)` | Contabiliza las amenazas de alto riesgo neutralizadas inmediatamente con HTTP 403 Forbidden antes de alcanzar al modelo de IA. |
| **Políticas de Seguridad Activas** | `Stat` | `joanvector_active_rules_total` | Indica el número total de reglas y patrones regex vigentes en la base de datos de ciberseguridad del gateway. |
| **Auditorías Forenses SOC Grabadas** | `Stat (Área)` | `sum(joanvector_forensic_audits_total)` | Total de interacciones analizadas y grabadas de forma inmutable en la bitácora con IP, prompt y veredicto. |
| **Flujo de Solicitudes por Endpoint y Código HTTP** | `TimeSeries` | `sum(rate(joanvector_requests_total[1m])) by (endpoint, status)` | Grafica el flujo temporal de peticiones distinguiendo entre tráfico inocuo (200 OK) e intentos maliciosos bloqueados (403 Forbidden). |
| **Amenazas Detectadas por Categoría y Severidad (OWASP LLM)** | `BarChart` | `sum(joanvector_threats_detected_total) by (category, severity)` | Clasificación de incidentes neutralizados por tipo: Prompt Injection, System Leak, SQLi y Credential Harvesting. |
| **Latencia del Motor de Inspección Heurística (P95 / P50)** | `TimeSeries` | `histogram_quantile(0.95, sum(rate(joanvector_inspection_duration_seconds_bucket[2m])) by (le)) * 1000` | Latencia en milisegundos que le toma al motor heurístico analizar el prompt y tomar la decisión de mitigación. |
| **Puntaje de Riesgo Promedio Evaluado (Risk Score Ratio)** | `Gauge` | `(sum(rate(joanvector_threat_score_ratio_sum[2m])) / sum(rate(joanvector_threat_score_ratio_count[2m]))) * 100` | Medidor de severidad promedio del tráfico. Si supera el 70%, el gateway aplica corte perimetral inmediato. |

---

## 4. URLs de Acceso Local

Todos los servicios se encuentran en ejecución:

- **Frontend (Consola SOC + Portal CompenHack):** [http://localhost:5173](http://localhost:5173)
- **Backend API (FastAPI + Swagger Docs):** [http://localhost:8000/docs](http://localhost:8000/docs)
- **Métricas Prometheus Crudas:** [http://localhost:8000/metrics](http://localhost:8000/metrics)
- **Prometheus Dashboard:** [http://localhost:9090](http://localhost:9090)
- **Grafana Dashboard con Métricas:** [http://localhost:3000](http://localhost:3000) (Dashboard directo: [http://localhost:3000/d/joanvector-soc-metrics/joanvector-ai-security-guardrail-and-perimeter-threat-metrics](http://localhost:3000/d/joanvector-soc-metrics/joanvector-ai-security-guardrail-and-perimeter-threat-metrics))

---

## 5. Scripts de Operación

- **Iniciar todo el stack local:** `powershell .\start_stack.ps1`
- **Simular tráfico y ataques para poblar Grafana:** `python simulate_traffic.py`
- **Detener los servicios:** `powershell .\stop_stack.ps1`
- **Desplegar en clúster Kubernetes:** `powershell .\k8s\deploy-cluster.ps1`
