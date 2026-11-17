#!/bin/sh
set -u
ENVIRONMENT="${1:?Falta el ambiente (test o prod)}"
VERSION="${2:?Falta la version esperada}"
TARGET_URL="https://api.9521.com.ar/limay-${ENVIRONMENT}/version"

i=0
while [ "$i" -lt 6 ]; do
  echo "Smoke test ($TARGET_URL esperando $VERSION)..."
  if curl -fsS "$TARGET_URL" | grep -Fq "$VERSION"; then
    echo "Test:OK"
    exit 0
  fi
  i=$((i+1))
  sleep 20
done

echo "Test:FAIL"
exit 1