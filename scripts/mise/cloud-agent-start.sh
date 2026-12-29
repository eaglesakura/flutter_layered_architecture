#!/usr/bin/env bash
# Purpose:
#   Cloud Agent の boot ごとに、user-scope の APM パッケージを main 最新へ更新する。
#   install はビルド時のスナップショットに残るため、起動時に再取得する。
#
# Example:
#   bash scripts/mise/cloud-agent-start.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

if [[ -n "${CURSOR_WORKSPACE:-}" && -d "${CURSOR_WORKSPACE}" ]]; then
  ROOT="${CURSOR_WORKSPACE}"
elif [[ -d '/agent/repos/flutter_layered_architecture' ]]; then
  ROOT='/agent/repos/flutter_layered_architecture'
elif [[ -f "${PWD}/.mise.toml" || -f "${PWD}/apm.yml" ]]; then
  ROOT="${PWD}"
fi

cd "${ROOT}"

# TRUSTED 既定は呼び出し側が明示する。継承 ROOT には依存しない。
FLA_MISE_TRUSTED_ROOT="${ROOT}"
# shellcheck source=mise-env.sh
source "${SCRIPT_DIR}/mise-env.sh"

bash "${SCRIPT_DIR}/apm-install-env.sh"
