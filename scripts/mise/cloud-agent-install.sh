#!/usr/bin/env bash
# Purpose:
#   Cloud Agent の install フェーズで mise ツール、Dart 依存、APM SKILL を揃える。
#
# Processing:
#   1. ワークスペースへ移動し mise の PATH / データディレクトリを設定する
#   2. mise trust / mise install で .mise.toml のツールを揃える
#   3. skill-creator 用の固定 Python パッケージを入れる
#   4. flutter pub get する
#   5. 本リポジトリと外部 APM パッケージを user-scope の apm install -g で導入する
#
# Example:
#   bash scripts/mise/cloud-agent-install.sh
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

if [[ -f "${ROOT}/.mise.toml" ]]; then
  mise trust
  mise install
  mise reshim
else
  echo "error: .mise.toml not found: ${ROOT}" >&2
  exit 1
fi

bash "${SCRIPT_DIR}/python-packages-install.sh"

mise exec -- flutter pub get

bash "${SCRIPT_DIR}/apm-install-env.sh"
