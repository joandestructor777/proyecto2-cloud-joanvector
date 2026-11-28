import time
from prometheus_client import Counter, Histogram, Gauge, REGISTRY

REQUESTS_TOTAL = Counter(
    "joanvector_requests_total",
    "Total de solicitudes HTTP procesadas por el gateway perimetral JoanVector",
    ["method", "endpoint", "status"]
)

THREATS_TOTAL = Counter(
    "joanvector_threats_detected_total",
    "Amenazas de seguridad detectadas segun clasificacion OWASP Top 10 for LLMs",
    ["category", "severity", "action"]
)

BLOCKED_TOTAL = Counter(
    "joanvector_mitigations_blocked_total",
    "Total de peticiones maliciosas bloqueadas perimetralmente con HTTP 403"
)

THREAT_SCORE_HISTOGRAM = Histogram(
    "joanvector_threat_score_ratio",
    "Distribucion del puntaje de riesgo evaluado por el motor heuristico (0 a 100%)",
    buckets=[0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0]
)

INSPECTION_DURATION = Histogram(
    "joanvector_inspection_duration_seconds",
    "Tiempo de respuesta y latencia de la inspeccion heuristica en milisegundos",
    buckets=[0.001, 0.005, 0.01, 0.02, 0.05, 0.1, 0.25, 0.5]
)

ACTIVE_RULES_GAUGE = Gauge(
    "joanvector_active_rules_total",
    "Cantidad de reglas y politicas de ciberseguridad activas en el gateway"
)

AUDIT_LOGS_TOTAL = Counter(
    "joanvector_forensic_audits_total",
    "Cantidad de registros forenses inmutables almacenados en la base de datos"
)
