#!/bin/bash
set -euo pipefail
# 正式入口保留 main 限制，签名与打包实现由公共引擎统一维护。
[[ "$#" -eq 0 ]] || { printf '用法：bash scripts/package-certglance.sh\n' >&2; exit 2; }
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
exec bash "${root}/scripts/package-certglance-common.sh" formal
