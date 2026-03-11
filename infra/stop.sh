#!/usr/bin/env bash
set -euo pipefail

podman rm -f foodflow-customer-web >/dev/null 2>&1 || true
podman rm -f foodflow-admin >/dev/null 2>&1 || true
podman rm -f foodflow-backend >/dev/null 2>&1 || true
podman rm -f foodflow-redis >/dev/null 2>&1 || true
podman rm -f foodflow-postgres >/dev/null 2>&1 || true
