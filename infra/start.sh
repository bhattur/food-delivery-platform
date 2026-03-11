#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NETWORK_NAME="foodflow-net"
POSTGRES_CONTAINER="foodflow-postgres"
REDIS_CONTAINER="foodflow-redis"
BACKEND_CONTAINER="foodflow-backend"
ADMIN_CONTAINER="foodflow-admin"
CUSTOMER_WEB_CONTAINER="foodflow-customer-web"

podman network exists "${NETWORK_NAME}" || podman network create "${NETWORK_NAME}"

podman rm -f "${ADMIN_CONTAINER}" >/dev/null 2>&1 || true
podman rm -f "${CUSTOMER_WEB_CONTAINER}" >/dev/null 2>&1 || true
podman rm -f "${BACKEND_CONTAINER}" >/dev/null 2>&1 || true
podman rm -f "${REDIS_CONTAINER}" >/dev/null 2>&1 || true
podman rm -f "${POSTGRES_CONTAINER}" >/dev/null 2>&1 || true

podman run -d \
  --name "${POSTGRES_CONTAINER}" \
  --network "${NETWORK_NAME}" \
  -e POSTGRES_DB=foodflow \
  -e POSTGRES_USER=foodflow \
  -e POSTGRES_PASSWORD=foodflow \
  -p 5433:5432 \
  docker.io/postgres:16-alpine

podman run -d \
  --name "${REDIS_CONTAINER}" \
  --network "${NETWORK_NAME}" \
  -p 6379:6379 \
  docker.io/redis:7-alpine

pushd "${ROOT_DIR}/apps/mobile_customer" >/dev/null
/home/ravi/flutter-sdk/bin/flutter pub get
/home/ravi/flutter-sdk/bin/flutter build web --release --base-href / --dart-define=GOOGLE_MAPS_API_KEY="${GOOGLE_MAPS_API_KEY:-}"
popd >/dev/null

podman build -t localhost/foodflow-backend:latest -f "${ROOT_DIR}/apps/backend/Dockerfile" "${ROOT_DIR}"
podman build -t localhost/foodflow-admin:latest -f "${ROOT_DIR}/apps/admin/Dockerfile" "${ROOT_DIR}"
podman build -t localhost/foodflow-customer-web:latest -f "${ROOT_DIR}/apps/mobile_customer/Dockerfile.web" "${ROOT_DIR}"

podman run -d \
  --name "${BACKEND_CONTAINER}" \
  --network "${NETWORK_NAME}" \
  -p 4000:4000 \
  -e PORT=4000 \
  -e DATABASE_URL=postgresql://foodflow:foodflow@foodflow-postgres:5432/foodflow \
  -e REDIS_URL=redis://foodflow-redis:6379 \
  -e JWT_SECRET=foodflow-dev-secret \
  -e PAYMENT_MODE=sandbox \
  localhost/foodflow-backend:latest

podman run -d \
  --name "${ADMIN_CONTAINER}" \
  --network "${NETWORK_NAME}" \
  -p 4173:4173 \
  localhost/foodflow-admin:latest

podman run -d \
  --name "${CUSTOMER_WEB_CONTAINER}" \
  --network "${NETWORK_NAME}" \
  -p 4180:4180 \
  localhost/foodflow-customer-web:latest

echo "FoodFlow local stack started."
echo "Backend: http://localhost:4000"
echo "Admin: http://localhost:4173"
echo "Customer Web: http://localhost:4180"
echo "PostgreSQL: localhost:5433"
echo "Redis: localhost:6379"
