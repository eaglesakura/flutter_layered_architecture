#!/usr/bin/env bash
# Purpose:
#   Cloud Agent 向け mise データディレクトリと PATH を、必要なときだけ適用する。
#   FLA_MISE_OPT_DIR（未設定時は /opt/mise）がディレクトリとして存在するときだけ
#   /opt/mise 相当の既定を使う。存在しない環境（darwin 等）では
#   MISE_* と PATH を変更しない。既に設定されている MISE_* は上書きしない。
#   OS 名では判定しない。Cloud Agent は FLA_MISE_OPT_DIR を設定しない。
#
# Usage:
#   TRUSTED 既定が必要なスクリプト:
#     FLA_MISE_TRUSTED_ROOT="${ROOT}"
#     # shellcheck source=mise-env.sh
#     source "${SCRIPT_DIR}/mise-env.sh"
#   TRUSTED を付けないスクリプト（python-packages-install.sh）:
#     unset FLA_MISE_TRUSTED_ROOT
#     # shellcheck source=mise-env.sh
#     source "${SCRIPT_DIR}/mise-env.sh"
#
# shellcheck shell=bash

# 検証時のみ FLA_MISE_OPT_DIR を差し替えてよい。未設定なら /opt/mise。
# 判定ディレクトリが無くても、この既定代入だけは行う（MISE_* / PATH は触らない）。
FLA_MISE_OPT_DIR="${FLA_MISE_OPT_DIR:-/opt/mise}"

if [[ ! -d "${FLA_MISE_OPT_DIR}" ]]; then
  return 0 2>/dev/null || exit 0
fi

export MISE_DATA_DIR="${MISE_DATA_DIR:-${FLA_MISE_OPT_DIR}}"
export MISE_CONFIG_DIR="${MISE_CONFIG_DIR:-${FLA_MISE_OPT_DIR}}"
export MISE_CACHE_DIR="${MISE_CACHE_DIR:-${FLA_MISE_OPT_DIR}/cache}"

# 継承された ROOT は見ない。呼び出し側が FLA_MISE_TRUSTED_ROOT を明示したときだけ
# TRUSTED 既定を付ける。python-packages-install.sh は従来どおり付けない。
if [[ -n "${FLA_MISE_TRUSTED_ROOT:-}" ]]; then
  export MISE_TRUSTED_CONFIG_PATHS="${MISE_TRUSTED_CONFIG_PATHS:-/workspace:${FLA_MISE_TRUSTED_ROOT}:/opt/fla-build:/agent:/agent/repos}"
fi

export PATH="${FLA_MISE_OPT_DIR}/shims:/usr/local/bin:${PATH}"
