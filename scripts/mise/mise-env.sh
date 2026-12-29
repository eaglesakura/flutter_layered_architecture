#!/usr/bin/env bash
# Purpose:
#   Cloud Agent 向け mise データディレクトリと PATH を、必要なときだけ適用する。
#   FLA_MISE_OPT_DIR（未設定時は /opt/mise）がディレクトリとして存在するときだけ
#   /opt/mise 相当の既定を使う。存在しない環境（darwin 等）では何もしない。
#   既に設定されている MISE_* は上書きしない。
#   OS 名では判定しない。Cloud Agent は FLA_MISE_OPT_DIR を設定しない。
#
# Usage:
#   ROOT を決めたスクリプト（TRUSTED 既定が必要）:
#     # shellcheck source=mise-env.sh
#     source "${SCRIPT_DIR}/mise-env.sh"
#   ROOT 無し（python-packages-install.sh）:
#     # shellcheck source=mise-env.sh
#     source "${SCRIPT_DIR}/mise-env.sh"
#
# shellcheck shell=bash

# 検証時のみ FLA_MISE_OPT_DIR を差し替えてよい。未設定なら /opt/mise。
FLA_MISE_OPT_DIR="${FLA_MISE_OPT_DIR:-/opt/mise}"

if [[ ! -d "${FLA_MISE_OPT_DIR}" ]]; then
  return 0 2>/dev/null || exit 0
fi

export MISE_DATA_DIR="${MISE_DATA_DIR:-${FLA_MISE_OPT_DIR}}"
export MISE_CONFIG_DIR="${MISE_CONFIG_DIR:-${FLA_MISE_OPT_DIR}}"
export MISE_CACHE_DIR="${MISE_CACHE_DIR:-${FLA_MISE_OPT_DIR}/cache}"

# ROOT は呼び出し側の通常変数（export しない現行を維持）。
# 非空のときだけ TRUSTED 既定を付ける。python-packages-install.sh は ROOT を持たない。
if [[ -n "${ROOT:-}" ]]; then
  export MISE_TRUSTED_CONFIG_PATHS="${MISE_TRUSTED_CONFIG_PATHS:-/workspace:${ROOT}:/opt/fla-build:/agent:/agent/repos}"
fi

export PATH="${FLA_MISE_OPT_DIR}/shims:/usr/local/bin:${PATH}"
