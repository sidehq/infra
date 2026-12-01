#!/usr/bin/env bash
#
# 02-plataforma.sh — Fase 2: operador CloudNativePG + deps compartidas.
# Todo lo transversal vive en el namespace 'platform'.
#
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

log "Fase 2 — plataforma (CNPG + deps)"

# Namespaces: fuente única. Los 5 (users-ms, catalog-ms, properties-ms, analytics-ms,
# platform) con sus labels env=dev. Fase 3 hace 'helm -n <ns>' SIN --create-namespace.
log "creando namespaces"
kc apply -f "$K8S_DIR/bootstrap/namespaces.yaml"

# --- Operadores -------------------------------------------------------------
# Solo CNPG va como operador; el resto de platform (Kafka incluido) es plano.
# Su namespace lo crea helm porque es de sistema, no de app; --wait: Ready antes de la Fase 3.
log "añadiendo repo de CNPG"
h repo add cnpg https://cloudnative-pg.github.io/charts --force-update
h repo update

log "instalando operador CloudNativePG"
h upgrade --install cnpg cnpg/cloudnative-pg \
  --namespace cnpg-system --create-namespace --wait

# TODO: desplegar Keycloak (+ su BD), Redis, MinIO, Kafka, MLflow, ORS
warn "deps de platform: pendiente"