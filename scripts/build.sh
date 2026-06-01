#!/usr/bin/env bash
set -euo pipefail

# AgentBox deployment contract / AgentBox 部署协议
#
# This script runs during image build after /workspace is copied to /app.
# 镜像构建时，平台会先把 /workspace 复制到 /app，然后执行本脚本。
#
# The application source must live in one direct child directory of /workspace,
# which becomes /app/<your-app-dir> in the deployment image.
# 应用源码必须放在 /workspace 的一级子目录下；部署镜像中对应为 /app/<your-app-dir>。
#
# Replace APP_DIR with the real application directory and add build commands
# below if the application needs dependency installation, compilation, or asset
# generation.
# 请将 APP_DIR 替换为真实应用目录；如应用需要安装依赖、编译或生成静态资源，
# 请在下方补充构建命令。

APP_DIR="/app/<your-app-dir>"

if [ "${APP_DIR}" = "/app/<your-app-dir>" ]; then
  echo "[AgentBox] build.sh has no application directory configured; skipping build."
  echo "[AgentBox] build.sh 未配置应用目录，默认跳过构建。"
  exit 0
fi

if [ ! -d "${APP_DIR}" ]; then
  echo "[AgentBox] APP_DIR does not exist: ${APP_DIR}" >&2
  echo "[AgentBox] APP_DIR 不存在：${APP_DIR}" >&2
  exit 1
fi

cd "${APP_DIR}"

echo "[AgentBox] No build commands configured; build step completed."
echo "[AgentBox] 未配置构建命令，构建步骤完成。"
