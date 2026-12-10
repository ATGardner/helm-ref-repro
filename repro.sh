#!/usr/bin/env bash
# Renders the chart with Helm 4.3.2 (passes) and 4.3.3 (fails).
set -u
CHART="$(cd "$(dirname "$0")/chart" && pwd)"
OS=$(uname -s | tr '[:upper:]' '[:lower:]'); ARCH=$(uname -m); [ "$ARCH" = x86_64 ] && ARCH=amd64; [ "$ARCH" = aarch64 ] && ARCH=arm64
WORK=$(mktemp -d)
for v in 4.3.2 4.3.3; do
  mkdir -p "$WORK/$v"
  curl -fsSL "https://get.helm.sh/helm-v$v-$OS-$ARCH.tar.gz" | tar xz -C "$WORK/$v"
  echo "===== helm v$v ====="
  "$WORK/$v/$OS-$ARCH/helm" template repro "$CHART"; echo "exit code: $?"
done
echo "===== helm v4.3.3 --skip-schema-validation ====="
"$WORK/4.3.3/$OS-$ARCH/helm" template repro "$CHART" --skip-schema-validation; echo "exit code: $?"
