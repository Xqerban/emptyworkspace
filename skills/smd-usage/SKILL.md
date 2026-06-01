---
name: smd-usage
description: 使用 smd 命令行工具浏览和操作 so:// 统一资产协议路径，包含 tree、ls、cat、glob、mount 子命令的完整用法与最佳实践。
origin: local
---

# smd — so:// 统一资产协议 CLI 工具

`smd` 是 sophon-mind 项目的命令行工具，用于浏览和访问 `so://` 协议下的统一资产（UniAsset）。

## 何时激活

- 需要浏览 `so://` 路径下的资产目录结构时
- 需要查看资产文件内容时
- 需要用 glob 模式批量匹配资产文件时
- 需要将 so:// 资产挂载为本地 FUSE 文件系统时
- 帮助用户诊断 `smd` 命令报错时

---

## so:// URI 格式

```
so://<host>/<asset-name>/<inner-path>
```

| 部分         | 说明                                   | 示例            |
|------------|--------------------------------------|---------------|
| `host`     | 资产后端标识（非空），对应注册表中的 manager          | `files`、`kb1` |
| `asset-name` | 资产名称（可选），省略时表示 host 级全局操作          | `my-dataset`  |
| `inner-path` | 资产内部相对路径（可选），具体文件或子目录路径           | `data/a.csv`  |

**尾斜杠规则**：
- `tree`、`ls`、`glob` 容忍尾斜杠，会自动去除后处理
- `cat` **拒绝**尾斜杠，因为目录不能被 cat

---

## 子命令速查

### `tree` — 树形展示资产目录

```sh
smd tree <so://path>
smd tree --depth <n> <so://path>   # 限制最大递归层级，0 表示不限制
smd tree -d 2 <so://path>          # -d 为 --depth 短标志
```

**行为细节**：
- `so://<host>` ：并发列出该 host 下所有资产，以树形聚合展示
- `so://<host>/<asset>` ：展示单个资产的内部文件树
- `so://<host>/<asset>/<inner-path>` ：从 inner-path 子树开始展示
- 输出末尾打印目录数和文件数统计

**示例**：
```sh
smd tree so://files
smd tree so://files/my-dataset
smd tree -d 2 so://files/my-dataset/configs/
```

---

### `ls` — 列出资产内容

```sh
smd ls <so://path>
smd ls -l <so://path>    # 长格式，显示文件详细信息
smd ls --long <so://path>
```

**行为细节**：
- `so://<host>` ：列出该 host 下所有资产名称（每个资产为一个目录条目）
- `so://<host>/<asset>` ：列出资产顶层文件/目录
- `so://<host>/<asset>/<inner-path>` ：列出 inner-path 目录下的顶层条目

**示例**：
```sh
smd ls so://files
smd ls -l so://files/my-dataset
smd ls so://files/my-dataset/configs
```

---

### `cat` — 输出资产文件内容

```sh
smd cat <so://path>
```

**强制要求**：
- `host` 必须非空
- `asset-name` 必须非空
- `inner-path` 必须非空（必须指向具体文件，不能是目录）
- 路径**不能**以 `/` 结尾

**示例**：
```sh
smd cat so://files/my-dataset/data/records.json
smd cat so://kb1/knowledge-base/doc.md
```

---

### `glob` — glob 模式匹配资产文件路径

```sh
smd glob <so://pattern> [<so://pattern>...]
smd glob -l <so://pattern>    # 长格式，输出带文件详情
```

**模式规则**（`path.Match` 语义）：
- `*` 匹配任意字符（不含 `/`）
- `?` 匹配单个字符
- `[...]` 字符类匹配
- asset-name 和 inner-path 均支持 glob

**行为细节**：
- 可同时传多个 pattern，逐个处理，取最高退出码
- 输出为完整 `so://` URI 格式，每行一条
- `host` 不能省略（否则退出码 2）
- asset-name 为空时静默返回（退出码 0）

**示例**：
```sh
# 匹配 my-dataset 下所有 .csv 文件
smd glob "so://files/my-dataset/*.csv"

# 匹配多个 asset 下的 README
smd glob "so://files/*/README.md"

# 长格式输出
smd glob -l "so://files/my-dataset/data/*.json"

# 同时匹配多个 pattern
smd glob "so://files/*.csv" "so://kb1/*/doc.md"
```

---

### `mount` — 挂载为只读 FUSE 文件系统

```sh
# 前台挂载（默认，Ctrl+C 卸载）
smd mount <so://source> <mountpoint>

# 后台挂载（确认 ready 后命令返回）
smd mount --foreground=false <so://source> <mountpoint>

# 调试模式（输出 FUSE 详细日志）
smd mount --debug <so://source> <mountpoint>

# 自定义元数据缓存 TTL（0 禁用缓存）
smd mount --cache-ttl=30s <so://source> <mountpoint>
```

**挂载选项**：

| Flag           | 默认值    | 说明                        |
|----------------|---------|---------------------------|
| `--foreground` | `true`  | 前台运行；`false` 时以后台 daemon 方式运行 |
| `--cache-ttl`  | `10s`   | 元数据缓存 TTL，`0` 禁用缓存        |
| `--debug`      | `false` | 启用 FUSE 调试日志               |

**系统要求**：
- Linux：需要 FUSE / fuse3
- macOS：需要 macFUSE

**后台挂载成功输出**：
```
mounted in background: /path/to/mountpoint pid=12345
```

**卸载**：
```sh
# Linux
fusermount -u /path/to/mountpoint

# macOS
diskutil unmount /path/to/mountpoint
```

**注意**：挂载的文件系统为**只读**，写入、创建、删除、重命名操作均返回只读错误。

---

## 版本查询

```sh
smd --version
smd -v
```

---

## 退出码约定

| 退出码 | 含义                                      |
|------|------------------------------------------|
| `0`  | 成功                                      |
| `1`  | 运行时错误（manager 失败、host 未注册、IO 错误等）       |
| `2`  | 用法错误（缺少参数、非法 so:// 路径、非法 flag、未知子命令等） |

---

## 错误消息格式

所有错误信息输出到 **stderr**，格式固定为：

```
smd: <子命令>: <错误描述>
```

**示例**：
```
smd: tree: host "unknown-host" not found in registry
smd: cat: inner path is required: specify a file path within the asset
smd: glob: invalid glob pattern "so://[bad": syntax error in pattern
```

stdout **不会**包含错误文本。

---

## 常见场景速查

### 场景 1：探索 host 下所有资产

```sh
# 查看所有资产列表
smd ls so://files

# 树形展示所有资产（限制 2 层）
smd tree -d 2 so://files
```

### 场景 2：检查某个资产的内容结构

```sh
# 查看顶层目录
smd ls so://files/my-dataset

# 树形展示完整结构
smd tree so://files/my-dataset
```

### 场景 3：读取特定文件内容

```sh
smd cat so://files/my-dataset/config/settings.yaml
```

### 场景 4：批量查找特定类型文件

```sh
# 找出资产中所有 .json 文件
smd glob "so://files/my-dataset/*.json"

# 跨所有资产查找 README
smd glob "so://files/*/README.md"
```

### 场景 5：将资产挂载到本地目录

```sh
mkdir -p /tmp/mount-point

# 后台挂载
smd mount --foreground=false so://files/my-dataset /tmp/mount-point

# 操作完成后卸载（macOS）
diskutil unmount /tmp/mount-point
```

---

## 调试技巧

- 退出码 2 通常是路径格式问题，检查 `so://` scheme 是否正确、host 是否存在
- 退出码 1 通常是 host 未在注册表中注册，或 manager 本身报错
- `cat` 报 "inner path is required" 说明路径只到了 asset-name 层级，需要继续深入到具体文件
- `cat` 报 "path must not end with /" 说明路径末尾有多余斜杠
- 使用 `--debug` 挂载可看到详细 FUSE 操作日志，便于排查文件系统问题
