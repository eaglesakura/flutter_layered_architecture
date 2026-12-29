#!/usr/bin/env bash
# Purpose:
#   本リポジトリと外部 APM パッケージを user-scope の apm install -g で導入する。
#   ルート apm.yml と .apm/ は配布物兼開発対象なので書き換えない。
#   mise 環境は mise-env.sh が FLA_MISE_OPT_DIR（未設定時 /opt/mise）の有無で適用する。
#   Cloud Agent では /opt/mise を使い、darwin 等では開発マシンの mise を使う。
#
# Processing:
#   1. credential 付き url.insteadOf を外した git 設定で
#      apm install -g --target cursor を実行する
#   2. ~/.agents/skills と ~/.cursor/commands へ展開されたことを確認する
#
# Example:
#   bash scripts/mise/apm-install-env.sh
#   mise run fla:apm:install
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

if [[ -n "${CURSOR_WORKSPACE:-}" && -d "${CURSOR_WORKSPACE}" ]]; then
  ROOT="${CURSOR_WORKSPACE}"
elif [[ -d '/agent/repos/flutter_layered_architecture' ]]; then
  ROOT='/agent/repos/flutter_layered_architecture'
elif [[ -f "${PWD}/apm.yml" || -f "${PWD}/.mise.toml" ]]; then
  ROOT="${PWD}"
fi

cd "${ROOT}"

# TRUSTED 既定は呼び出し側が明示する。継承 ROOT には依存しない。
FLA_MISE_TRUSTED_ROOT="${ROOT}"
# shellcheck source=mise-env.sh
source "${SCRIPT_DIR}/mise-env.sh"

# shellcheck source=apm-run.sh
source "${SCRIPT_DIR}/apm-run.sh"

PACKAGES=(
  eaglesakura/flutter_layered_architecture#main
  eaglesakura/agent-skills/packages/agent-creator#main
  eaglesakura/agent-skills/packages/agentic-workspace#main
  eaglesakura/agent-skills/packages/coding-xm3#main
  eaglesakura/agent-skills/packages/cursor-extensions#main
  eaglesakura/agent-skills/packages/github#main
  eaglesakura/agent-skills/packages/ohitorisama#main
  eaglesakura/agent-skills/packages/flutter#main
)

apm_exec_with_sanitized_git install -g --target cursor --refresh --force --no-frozen "${PACKAGES[@]}"

require_skill() {
  local name="$1"
  if [[ ! -f "${HOME}/.agents/skills/${name}/SKILL.md" ]]; then
    echo "error: skill was not installed: ${HOME}/.agents/skills/${name}/SKILL.md" >&2
    exit 1
  fi
}

require_command() {
  local name="$1"
  if [[ ! -f "${HOME}/.cursor/commands/${name}" ]]; then
    echo "error: command was not installed: ${HOME}/.cursor/commands/${name}" >&2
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
require_command plan.init.md
require_command github.create-pull-request.md

skill_count="$(find "${HOME}/.agents/skills" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
echo "apm env install ok: ${skill_count} skills under ${HOME}/.agents/skills"
