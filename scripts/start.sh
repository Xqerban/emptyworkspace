#!/usr/bin/env bash
set -euo pipefail

# AgentBox deployment contract / AgentBox 部署协议
#
# This script is the container entrypoint for deployed AgentBox applications.
# 平台部署 AgentBox 应用时，会以本脚本作为容器启动入口。
#
# It must call /app/scripts/build.sh first, then start the application service.
# 本脚本必须先调用 /app/scripts/build.sh，然后启动应用服务。
#
# The service must listen on 0.0.0.0:80 and expose /index.html with a 2xx
# response for the platform web-app entry and health checks.
# 应用服务必须监听 0.0.0.0:80，并保证 /index.html 返回 2xx，
# 供平台 Web App 入口和健康检查使用。
#
# Replace APP_DIR with the real application directory and replace the default
# failure block with the actual start command.
# 请将 APP_DIR 替换为真实应用目录，并用真实启动命令替换默认失败逻辑。

APP_DIR="/app/<your-app-dir>"

bash /app/scripts/build.sh

if [ "${APP_DIR}" = "/app/<your-app-dir>" ]; then
  echo "[AgentBox] start.sh has no application directory configured." >&2
  echo "[AgentBox] start.sh 未配置应用目录。" >&2
  echo "[AgentBox] Please set APP_DIR and add a command that starts the service on 0.0.0.0:80." >&2
  echo "[AgentBox] 请设置 APP_DIR，并添加在 0.0.0.0:80 启动服务的命令。" >&2
  exit 1
fi

if [ ! -d "${APP_DIR}" ]; then
  echo "[AgentBox] APP_DIR does not exist: ${APP_DIR}" >&2
  echo "[AgentBox] APP_DIR 不存在：${APP_DIR}" >&2
  exit 1
fi

cd "${APP_DIR}"

echo "[AgentBox] start.sh has no service start command configured." >&2
echo "[AgentBox] start.sh 未配置服务启动命令。" >&2
echo "[AgentBox] Replace this block with the command that serves /index.html on 0.0.0.0:80." >&2
echo "[AgentBox] 请用真实启动命令替换此逻辑，并确保 /index.html 可通过 0.0.0.0:80 访问。" >&2
exit 1
