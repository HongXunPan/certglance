#!/bin/bash
set -euo pipefail
# 特性入口只接受仓库自身的非 main 分支，公共引擎继续限制托管 Runner 与专用签名。
[[ "$#" -eq 0 ]] || { printf '用法：bash scripts/package-certglance-feature.sh\n' >&2; exit 2; }
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
exec bash "${root}/scripts/package-certglance-common.sh" feature
