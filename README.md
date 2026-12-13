
Phlox workflow in [Calcit](https://calcit-lang.org/)
----

### Usage

使用者注意：CLI 与 `@calcit/procs` 配对使用预发布 **0.62.0-alpha.5**。
升级后重新安装依赖并构建。使用已发布 Phlox 0.13.9 和 Touch Control 0.0.57，
Demo、字体加载后渲染的顺序和页面 `hud!` 提示沿用原行为。
Phlox 的布尔属性要求 Bool，非布尔值应改为 true / false。状态树键沿用 CursorKey union，接受 Tag、字符串和数字。StateValue 默认接受布尔值、数字、字符串、Tag、递归列表和 Map。派生应用如需保存具名记录，可在 StateValue 中添加具体记录类型。

派生应用从具名 `Store` 和 `Op` 扩展业务字段与操作。渲染入口通过 `dispatch-phlox!` 将 `phlox.schema/PhloxOp` 收窄并转换为具名 `Op`，`CursorKey` 允许 Tag、String 和 Number。接入发出状态事件的 Phlox 控件时，在入口校验游标与载荷再构造 `Op :states`。恢复外部存档时先解码为 `Store`，再构造 `Op :hydrate-storage`。Pixi 保持 7.x。

Use Caps 0.1.2, Node.js 24 and Yarn 4.18.0.
`calcit.cirru` and `deps.cirru` are canonical; compact/package snapshots are retired.
Edit source through the Calcit CLI. Only Phlox and touch-control are direct Calcit
dependencies; unused Respo/UI/memof/lilac imports have been removed.

```sh
caps --strict --ci
yarn install --immutable
caps verify --toolchain
yarn dev
```

`yarn build` compiles the default JS browser entry, copies the existing host
adapter and builds once. `yarn dev` compiles initially and starts Vite; for live
Calcit edits, run `calcit calcit.cirru js -w` in another terminal.

The small font-loading adapter retains render-after-font-load behavior.
CI resolves the published dependency graph in strict mode and checks full strict,
all definitions and the original five public namespaces before codegen/build;
there are no duplicated diagnostic or upload verification scripts.

### 模板验收

这是派生应用的起步模板，附带适配器与状态路径写入的定义级 `:tests`，CI 通过原类型和构建门禁验证模板。
Yarn 保留一小时包年龄门禁。PR 保存相对路径构建 artifact。

### Deployment

Main frontend builds use `https://cos-sh.tiye.me/Phlox-GL/phlox-workflow/`.
Released COS action v1.2.0 uploads `dist`, validates HTML references and publicly
verifies via `public-base-url`, without an extra verification script.
The original server source/destination are unchanged and deploy only on main.
PRs reserve `pr/<number>/<run-id>/<attempt>/` but do not receive deployment secrets or
upload; their build uses relative asset URLs so the saved artifact works directly.
Enable COS previews only after protected preview credentials are configured.
CI saves the actual PR `dist` as a short-lived artifact for browser acceptance;
this does not enable COS uploads or production deployment for PRs.
Runs queue per PR and separately for production, without cancelling uploads.

### Workflow

https://github.com/Phlox-GL/phlox-workflow

### License

MIT
