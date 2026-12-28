#!/usr/bin/env bash
# Purpose:
#   Cloud Agent 向けに、外部 APM パッケージと本リポジトリ自身の SKILL を
#   Git 管理外の .apm-local/ で install し、Agent が読む場所へ展開する。
#   ルート apm.yml と .apm/ は配布物兼開発対象なので書き換えない。
#
# Processing:
#   1. .apm-local/src へルート apm.yml と .apm/ を複製する
#   2. .apm-local/apm.yml に外部 7 パッケージ（#main）と ./src を書く
#   3. credential 付き url.insteadOf を外した git 設定で apm install する
#   4. .agents/ と .cursor/commands/ へ展開結果をコピーする
#
# Example:
#   bash scripts/mise/apm-install-env.sh
#   mise run fla:apm:install
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

if [[ -n "${CURSOR_WORKSPACE:-}" && -d "${CURSOR_WORKSPACE}" ]]; then
  ROOT="${CURSOR_WORKSPACE}"
elif [[ -f "${PWD}/apm.yml" || -f "${PWD}/.mise.toml" ]]; then
  ROOT="${PWD}"
fi

cd "${ROOT}"

export MISE_DATA_DIR="${MISE_DATA_DIR:-/opt/mise}"
export MISE_CONFIG_DIR="${MISE_CONFIG_DIR:-/opt/mise}"
export MISE_CACHE_DIR="${MISE_CACHE_DIR:-/opt/mise/cache}"
export MISE_TRUSTED_CONFIG_PATHS="${MISE_TRUSTED_CONFIG_PATHS:-/workspace:${ROOT}:/opt/fla-build:/agent:/agent/repos}"
export PATH="/opt/mise/shims:/usr/local/bin:${PATH}"

# shellcheck source=apm-run.sh
source "${SCRIPT_DIR}/apm-run.sh"

LOCAL_DIR="${ROOT}/.apm-local"
SRC_DIR="${LOCAL_DIR}/src"

mkdir -p "${SRC_DIR}"
rm -rf "${SRC_DIR}/.apm" "${SRC_DIR}/apm.yml"
cp "${ROOT}/apm.yml" "${SRC_DIR}/apm.yml"
cp -a "${ROOT}/.apm" "${SRC_DIR}/.apm"

cat >"${LOCAL_DIR}/apm.yml" <<'EOF'
name: flutter-layered-architecture-cloud-agent
version: 0.1.0
targets:
  - cursor
dependencies:
  apm:
    - path: ./src
    - eaglesakura/agent-skills/packages/agent-creator#main
    - eaglesakura/agent-skills/packages/agentic-workspace#main
    - eaglesakura/agent-skills/packages/coding-xm3#main
    - eaglesakura/agent-skills/packages/cursor-extensions#main
    - eaglesakura/agent-skills/packages/github#main
    - eaglesakura/agent-skills/packages/ohitorisama#main
    - eaglesakura/agent-skills/packages/flutter#main
EOF

(
  cd "${LOCAL_DIR}"
  mise trust >/dev/null
  apm_exec_with_sanitized_git install --refresh --force --target cursor --no-frozen
)

require_skill() {
  local name="$1"
  if [[ ! -f "${LOCAL_DIR}/.agents/skills/${name}/SKILL.md" ]]; then
    echo "error: skill was not installed: ${name}" >&2
    exit 1
  fi
}

require_skill flutter-layered-architecture-design-workspace
require_skill flutter-layered-architecture-design-coding-rules
require_skill flutter-layered-architecture-design-dependencies
require_skill flutter-layered-architecture-design-usecase
require_skill flutter-layered-architecture-design-repository
require_skill flutter-layered-architecture-design-dependency-injection
require_skill flutter-layered-architecture-design-mvvm
require_skill flutter-layered-architecture-design-screen-navigation
require_skill flutter-layered-architecture-design-test
require_skill flutter-layered-architecture-resolve-package-layer
require_skill flutter-layered-architecture-linter-rule
require_skill tool-skill-creator-extension
require_skill workspace-layout
require_skill coding-execute
require_skill claude-alias-cursor
require_skill github-resolve-url-metadata
require_skill git-commit-comment-rule
require_skill flutter-app-debug

# Agent はリポジトリルートの .agents/skills と .cursor/commands を読む。
# シンボリックリンクだと git が未追跡として出すため、実体をコピーする。
rm -rf "${ROOT}/.agents"
mkdir -p "${ROOT}/.agents"
cp -a "${LOCAL_DIR}/.agents/." "${ROOT}/.agents/"

mkdir -p "${ROOT}/.cursor"
rm -rf "${ROOT}/.cursor/commands"
if [[ -d "${LOCAL_DIR}/.cursor/commands" ]]; then
  cp -a "${LOCAL_DIR}/.cursor/commands" "${ROOT}/.cursor/commands"
fi

skill_count="$(find "${ROOT}/.agents/skills" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
echo "apm env install ok: ${skill_count} skills under .agents/skills"
