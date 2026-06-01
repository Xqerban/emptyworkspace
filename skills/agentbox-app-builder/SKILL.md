---
name: agentbox-app-builder
description: 当需要创建、初始化、脚手架化、开发或部署应用项目时使用；包含 init-ai-template 脚手架规则、/workspace 应用目录约定、部署脚本要求、0.0.0.0:80 服务要求和 meta.json 元数据维护规范。
---

# AgentBox 应用构建与部署

当用户要求创建、初始化、脚手架化、开始开发一个应用项目时，优先使用 `init-ai-template`，不要从零手写项目骨架。

## 命令格式

```sh
init-ai-template <project-name> --type <frontend|backend|fullstack> [--ssr] [--legacy] [--pkg-manager <npm|pnpm>]
```

## 参数规则

- 需要 UI + API/数据库/后端能力时使用 `--type fullstack`。
- 只需要 API、服务端或数据库时使用 `--type backend`。
- 只需要页面、UI、前端应用，或用户说明已有后端时使用 `--type frontend`。
- 博客、文档、营销页、电商、公开内容、SEO 场景加 `--ssr`。
- 内部工具、后台管理、dashboard、登录后应用不加 `--ssr`。
- 只有用户明确要求 IE11 或旧浏览器时才加 `--legacy`。
- 默认使用 `pnpm`；`fullstack` 必须使用 `pnpm`。

## 执行规则

- 如果项目类型不明确，只问一个简短澄清问题。
- 从用户需求中生成 kebab-case 项目名。
- 在 `/workspace` 下生成应用项目，应用目录必须是 `/workspace` 的一级子目录，例如 `/workspace/customer-portal`。
- 不覆盖已有目录。
- 命令完成后读取 JSON 输出，告诉用户创建路径、模板和下一步。
- 如果用户要求继续开发，进入生成项目目录继续实现。

## 应用部署规范

- 开发完成前，必须维护 `/workspace/scripts/build.sh` 和 `/workspace/scripts/start.sh`。
- 部署时平台会把 `/workspace/` 复制到 `/app/`，所以应用目录 `/workspace/<app>` 在部署镜像内对应 `/app/<app>`。
- 在 `build.sh` 和 `start.sh` 中将 `APP_DIR="/app/<your-app-dir>"` 替换成真实应用目录。
- `build.sh` 只负责构建逻辑；如果无需构建，可以保持为空跑成功。
- `start.sh` 是容器启动入口，必须先调用 `/app/scripts/build.sh`，然后启动应用服务。
- 应用服务必须监听 `0.0.0.0:80`，并保证 `/index.html` 返回 2xx。
- 不要把服务启动在 8080、8088 或 localhost-only 地址。

## 应用元数据维护规范

- 必须维护 `/workspace/scripts/meta.json` 文件，格式为 `{"name": "应用名称", "description": "简短功能描述"}`。
- `name` 字段：优先使用用户明确指定的项目名称；如用户未指定，根据项目内容自动生成简洁的 kebab-case 名称。
- `description` 字段：简短描述应用的主要功能，1-2 句话即可。
- 开发过程中如应用功能或名称发生变化，需同步更新 `meta.json`。
