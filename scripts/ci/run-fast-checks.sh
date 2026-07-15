#!/usr/bin/env bash
set -euo pipefail

echo "Validating retired repository state."

grep -Fq \
  'OMT-Global/bootstrap/.github/workflows/ai-attestation-reusable.yml@v1.0.0' \
  README.md

if grep -Eq '^  schedule:' .github/workflows/extended-validation.yml; then
  echo "Extended validation must not retain a schedule after retirement."
  exit 1
fi

awk '
  /^release:/ { in_release = 1; next }
  /^[^[:space:]]/ { in_release = 0 }
  in_release && /^  enabled: false$/ { disabled = 1 }
  END { exit disabled ? 0 : 1 }
' project.bootstrap.yaml

echo "Retirement state is valid."
