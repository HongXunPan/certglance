#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
mkdir -p "${root}/.codex-tmp"
temp="$(mktemp -d "${root}/.codex-tmp/package-routing-check-$(date +%Y%m%d)-XXXXXX")"
trap 'rm -rf "${temp}"' EXIT

check_rejected() {
  local name="$1" entry="$2" expected="$3" ref="$4" repository="$5" runner="$6"
  local event="${7:-workflow_dispatch}"
  # 使用空白环境且不传任何签名配置，测试只验证早期拒绝路径，不构建或签名。
  if env -i PATH="${PATH}" HOME="${HOME}" GITHUB_ACTIONS=true \
    RUNNER_ENVIRONMENT="${runner}" GITHUB_EVENT_NAME="${event}" \
    GITHUB_REPOSITORY="${repository}" GITHUB_REF="${ref}" \
    GITHUB_SHA=1111111111111111111111111111111111111111 GITHUB_RUN_NUMBER=1 GITHUB_RUN_ID=1 \
    bash "${root}/scripts/${entry}" >"${temp}/${name}.log" 2>&1; then
    printf '[失败] 门禁错误放行：%s\n' "${name}" >&2
    exit 1
  fi
  if ! grep -Fq "${expected}" "${temp}/${name}.log"; then
    tail -n 12 "${temp}/${name}.log" >&2
    printf '[失败] 门禁失败原因不符合预期：%s\n' "${name}" >&2
    exit 1
  fi
}

check_rejected formal-feature package-certglance.sh '正式候选只允许从 main 分支打包' \
  refs/heads/fix/example HongXunPan/certglance github-hosted
check_rejected feature-main package-certglance-feature.sh '特性候选只允许从非 main 分支打包' \
  refs/heads/main HongXunPan/certglance github-hosted
check_rejected feature-tag package-certglance-feature.sh '只允许从分支打包' \
  refs/tags/example HongXunPan/certglance github-hosted
check_rejected feature-fork package-certglance-feature.sh '只允许项目自身仓库手动签名' \
  refs/heads/fix/example example/certglance github-hosted
check_rejected feature-self-hosted package-certglance-feature.sh '只允许在 GitHub 托管 Runner 运行' \
  refs/heads/fix/example HongXunPan/certglance self-hosted
check_rejected feature-automatic package-certglance-feature.sh '只允许手动工作流触发候选签名' \
  refs/heads/fix/example HongXunPan/certglance github-hosted push
check_rejected formal-no-secrets package-certglance.sh '缺少签名配置：SSL_WIDGET_SIGNING_P12_BASE64' \
  refs/heads/main HongXunPan/certglance github-hosted
check_rejected feature-no-secrets package-certglance-feature.sh '缺少签名配置：SSL_WIDGET_SIGNING_P12_BASE64' \
  refs/heads/fix/example HongXunPan/certglance github-hosted
printf '[通过] 正式／特性分支、仓库、托管环境与缺少签名配置的拒绝路径；未执行构建或签名。\n'
