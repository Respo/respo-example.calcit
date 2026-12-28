Respo Calcit Example
----

在线浏览源码：<a href="https://repo.calcit-lang.org/calcit-viewer/?repo=Respo/respo-example.calcit" target="_blank" rel="noopener noreferrer">Calcit Viewer</a>

### 功能概览

本仓库（`0.0.4`）基于 `Respo/respo.calcit 0.21.0`、`Respo/respo-ui.calcit 0.17.0` 与 `calcit-lang/js-ffi 0.2.55`（要求 Calcit `>=0.80.1`），展示 Respo 多态 Hooks 与名义类型状态流的标准写法：

- **`respo.hooks/bind-states-op`**：在根组件将应用的 `DispatchOp :states` 构造器绑定到 `States` 树，并在所有 `(>> states k)` 子分支间自动继承，同时保持稳定的作用域令牌以保证 `memo-comp-by` 缓存命中。
- **`respo.hooks/use-state`**：以 `StateSlot<T>` 读取与更新具名结构状态（如 `LogState`）或局部键值状态。
- **多态插件 Hook（`use-log` / `LogPlugin`）**：完全构建在 `use-state` 之上，返回实现 `respo.hooks/RespoPlugin`（`.ui`）与 `LogPluginOps`（`.logs`、`.append-log!`、`.clear-logs!`）的名义结构体 `LogPlugin`，并将 `defeffect` 生命周期封装在插件视图内部。
- **`respo.hooks/use-toggle`**：在容器紧凑模式切换与各 memo 卡片详情折叠中通过 `ToggleOps`（`.on?`、`.toggle!`）管理布尔状态。
- **`respo.hooks/use-scroll` + `Scrollable`**：通过 `(-> (DomProps ...) (.attach-behavior feed-scroll))` 将滚动行为挂载到有界滚动容器，联动 `respo-ui.comp/comp-sticky-bar` 吸顶状态栏与 `respo-ui.comp/comp-back-top` 返回顶部按钮。
- **Keyed Memo 复用**：保留 5 个独立 `memo-comp-by` 实例，计数器更新或紧凑模式切换不触发子卡片重算，局部草稿编辑只重算对应实例。

### 开发与运行

当前配置使用 Calcit `>=0.80.1`、Caps `0.3.1`、Node `24` 和 Yarn `4.18.0`。`calcit.cirru` 是唯一的程序 Snapshot。

安装依赖并启动本地开发：

```bash
caps --strict --ci --locked
yarn install --immutable
calcit calcit.cirru --watch # compile on changes

yarn vite # serve at localhost:5173
```

挂载节点通过类型化的 `js-ffi.browser/query-selector` 查询并在缺失时报错；effect 日志使用 `js-ffi.browser/console-log!`。

### 验证门禁

本地全量验证命令（需安装 `jq`）：

```bash
calcit calcit.cirru edit format
calcit calcit.cirru --check-only --all-defs --include-tests
calcit calcit.cirru fix --workflow strict --verify --format json | jq -e '.data.workflow.status == "passed" and .diagnostics == []'
calcit calcit.cirru test --require-match --summary-only --format json
bash scripts/check-types.sh
yarn build
calcit --reload-fn respo.render.html/make-string js
node --test scripts/upgrade.test.mjs
```

### Workflow 模板

https://github.com/calcit-lang/respo-calcit-workflow

### 限制

- `yarn dev` 先单次编译再启动 Vite，需要源码持续重编译时请另开 `calcit calcit.cirru --watch`。
- 吸顶栏与返回顶部按钮绑定在页面内的有界滚动容器 `scroll-feed` 上，而非浏览器 `window` 全局滚动。

### 许可证

MIT
