#!/usr/bin/env bash
# Purpose:
#   mise 管理の python3 へ、skill-creator 検証に必要な固定 Python パッケージを入れる。
#   mise 環境は mise-env.sh 経由（/opt/mise 相当の有無で適用。無い環境では既存 mise を使う）。
#
# Example:
#   bash scripts/mise/python-packages-install.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REQUIREMENTS="${SCRIPT_DIR}/python-requirements.txt"
PINNED_PYYAML="6.0.5"

# 継承 ROOT / FLA_MISE_TRUSTED_ROOT があっても TRUSTED を付けない（従来挙動）。
unset FLA_MISE_TRUSTED_ROOT
# shellcheck source=mise-env.sh
source "${SCRIPT_DIR}/mise-env.sh"

if [[ ! -f "${REQUIREMENTS}" ]]; then
  echo "error: missing ${REQUIREMENTS}" >&2
  exit 1
fi

if ! mise exec -- python3 -c 'import sys' >/dev/null 2>&1; then
  echo "error: mise python3 is not available" >&2
  exit 1
fi

current_version="$(mise exec -- python3 -c 'import yaml; print(yaml.__version__)' 2>/dev/null || true)"
if [[ "${current_version}" == "${PINNED_PYYAML}" ]]; then
  echo "PyYAML ${PINNED_PYYAML} already installed for $(mise exec -- python3 -c 'import sys; print(sys.executable)')"
  exit 0
fi

mise exec -- python3 -m pip install --no-cache-dir --disable-pip-version-check -r "${REQUIREMENTS}"

installed_version="$(mise exec -- python3 -c 'import yaml; print(yaml.__version__)')"
if [[ "${installed_version}" != "${PINNED_PYYAML}" ]]; then
  echo "error: expected PyYAML ${PINNED_PYYAML}, got ${installed_version}" >&2
  exit 1
fi

echo "PyYAML ${installed_version} installed for $(mise exec -- python3 -c 'import sys; print(sys.executable)')"
