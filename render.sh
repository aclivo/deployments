#!/usr/bin/env bash
# Writes the manifests of every service to a folder, and fails if one is invalid:
# render.sh <folder>
set -euo pipefail
[ $# -eq 1 ] || { sed -n '2,3p' "$0"; exit 2; }
mkdir -p "$1"; out=$(cd "$1" && pwd); cd "$(dirname "$0")"
for values in apps/*/values.yaml; do
  name=$(basename "$(dirname "$values")")
  [ -f "argocd/$name.yaml" ] || { echo "argocd/$name.yaml is missing" >&2; exit 1; }
  helm template "$name" charts/service --namespace "$name" --values "$values" > "$out/$name.yaml"
  echo "$name: ok"
done
