# Flutter Starter `pstack` 上手指南

> 这份文档说明在本仓怎么用 Cursor 里的 `pstack`。架构和命令仍看 [README](../../README.md)、[ARCHITECTURE.md](../ARCHITECTURE.md)、[FEATURE_WORKFLOW.md](../FEATURE_WORKFLOW.md)。

本仓是 Flutter 脚手架：Riverpod 3、go_router、dio、`liquid_glass_widgets`。目录是 `lib/app`、`lib/core`、`lib/features`、`lib/shared`。示例功能是启动、登录、首页、设置、版本检查。

---

## 一、装一次就能用

pstack 是用户级插件，仓库里不需要再放一份技能。

在 Cursor 对话里输入 `/add-plugin pstack`。装好后新开对话，确认能看到 `/poteto-mode`。

可选，配一次模型：

```text
/setup-pstack
```

- 日常修页面、补测试：`medium` 或 `small`。
- 路由、认证守卫、主题体系这类要多模型互审的：`large (xhigh)`。

本机角色配置写在 `~/.cursor/rules/pstack-models.mdc`，对新会话生效。

---

## 二、平时记这几类命令

把 `/poteto-mode` 当总开关。说清要改什么、怎么算完成、用哪条命令当证据、哪些红线不能碰。

本仓红线：

- 用户可见文案走 `LocaleKeys`，中英文都要有条目。Widget、Controller、校验和提示里不写死中文。
- 圆角只用 `lib/app/design/app_radius.dart`。玻璃组件优先 `AppGlass*`。
- UI 不直接调 dio。请求停在 Service，错误映射停在 Repository。
- 新功能优先 `bash scripts/create_feature.sh <name>`，再在 `app_routes.dart` 和 `app_router.dart` 接线。

| 你想做什么 | 发什么 | 说明 |
| :--- | :--- | :--- |
| 修 Bug、加功能、重构 | `/poteto-mode ...` | 日常默认。同对话换题加 `new task` |
| 先读懂再改 | `/how` · `/why` · `/teach` | 只讲流程和历史，不改代码 |
| 需求还糊 | `/in-your-own-words` · `/sharpen` | 先对齐，再写代码 |
| 大改前定边界 | `/architect` · `/arena` | 路由、状态、接口先定下来 |
| 多目录只读检查 | `/swarm` | 检查拆开跑，不一起改同一处 |
| 提交前质检 | `/interrogate` · `/blast-radius` · `/no-comments` · `/unslop` | 挑真问题、查误伤、删废话 |
| 证明没坏 | `flutter analyze` · `flutter test` | 本仓没有单独的真机验证技能 |
| 反复踩的坑 | `/correct` · `/reflect` | 收成测试或规则 |

小改两行用普通对话。登录态、路由守卫、主题 token 再上 `/architect` 或 `/interrogate`。

本仓没有 `/verify-sparklore`、`/benchmark-checklist`、TypeScript 技能，也不做 Go 服务。验证就是：

```sh
dart format lib test
flutter analyze
flutter test
```

改了文案再加 `flutter gen-l10n`。

---

## 三、可直接改括号的提示词

### 1. 先摸清链路

```text
先用 /how 讲清本仓从 Splash 到登录守卫再到 MainTab 的跳转：app_router 的 redirect、AuthController、SecureStorage 各管哪一段。再用 /why 看认证失败为什么走 ErrorMapper 而不是在 Page 里解析 dio。不要改代码。
```

```text
/teach 讲透登录页从 AuthTextField 到 AuthController 再到 AuthRepository 的数据流，并说明文案为什么必须走 LocaleKeys。
```

### 2. 先对齐需求

```text
/in-your-own-words 读下面这段需求，复述要改哪一层（Page / Controller / Repository / Service）、会碰到哪些文案和圆角红线。先别改代码：
[粘贴需求]
```

```text
/sharpen 给设置页加一项 [功能]。沿用 settings 现有 Controller 和 AppGlass 组件，文案进 ARB，圆角用 AppRadius。
```

### 3. 修 Bug

```text
/poteto-mode debug 且 enableMock 时，合法邮箱和至少 6 位密码仍登录失败。先写最小测试（适合就用 /tdd），再修。完成标准：相关 flutter test 先失败后通过，并贴出命令输出。不要在 Widget 里写死错误文案。
```

```text
/poteto-mode 未登录用户能直接打开首页 Tab。对照 app_router 的 redirect 修。完成标准：补一条路由守卫测试并通过 flutter test。
```

### 4. 新功能

```text
/poteto-mode 新增 feature [name]。先用 scripts/create_feature.sh [name] 生成骨架，再注册 AppRoutes 和 GoRoute。完成标准：页面能从现有导航进去；flutter analyze 和 flutter test 通过；新增文案有中英文 ARB。方案先给我看再改路由。
```

### 5. 设计拿不准

```text
/arena 对比两种做法再给一个合并方案：设置里的主题切换继续放在 SettingsController，还是收进 ThemeController。约束：不新增业务专用网络接口，不在 Widget 里写死颜色和圆角。
```

### 6. 卡顿

```text
/poteto-mode [页面] 滚动时掉帧。先指出具体 Widget 或 rebuild 来源，再改。完成标准：说明改前改后你怎么观察的，并跑通相关 widget test。
```

### 7. 改完验证

```text
/poteto-mode 改动写完了。跑 dart format lib test、flutter analyze、flutter test。贴出失败或通过的真实输出。改了 ARB 就先 flutter gen-l10n。
```

### 8. 多目录检查

```text
/swarm 只读检查 lib/features/auth、lib/app/router、lib/core/network、lib/app/theme。每个目录一个 worker：有没有 Widget 直接调 dio、硬编码中文、硬编码圆角。汇总成一份清单，不要改代码。
```

### 9. 提 PR 前

```text
/interrogate 看当前分支。只报会导致登录/路由/存储错乱、漏国际化或破坏现有测试的问题。不要改代码，也不要纠结格式。
```

```text
/blast-radius 我改了 lib/features/auth/presentation/controllers/auth_controller.dart。列出调用方和测试，并跑 flutter test 里相关文件。
```

```text
/no-comments 清理当前 git diff 里多余注释。
```

```text
/unslop 润色 docs/ 里这次改动的中文，去掉空话，让同事能照着做。
```

### 10. 离开一会儿

```text
/poteto-mode 我离开一会儿。在独立 worktree 里把 [具体改动] 做完。完成标准：flutter analyze 和 flutter test 通过。可以本地提交，不要 push。卡住就停，写清卡在哪。
```

回来看：

```text
/ketchup
```

```text
/show-me-your-work 先列出需要我确认的风险。
```

### 11. 把坑收成检查

```text
/correct 最近常漏 ARB 或在 Widget 里写死圆角。看最近改动，把最高频的一条收成测试或分析能拦住的检查，并证明它能抓住旧错误。
```

---

## 四、跑偏时回一句

| 看到的情况 | 回它 |
| :--- | :--- |
| 只说 analyze 过了 | `apply prove it works. 跑 flutter test，贴出输出。` |
| 同一处改了两次还错 | `apply attack the premise. 写下前两次的前提，先核对再改。` |
| 在旧页面上继续堆 Widget | `apply subtract before you add. 先删掉不用的分支。` |
| 用空判断盖住错误 | `apply fix root causes. 从 Repository 或 ErrorMapper 查错误从哪来。` |
| 回复太绕 | `/bro` |

---

## 五、容易踩的坑

1. 不要在一条提示词里串 `/architect`、`/arena`、`/interrogate`、`/tdd`。写清目标和验收命令。
2. 不要先说「我猜是 Mock 的问题」。让它先看 `EnvConfig.enableMock` 和对应 Service。
3. 还没有失败测试或复现步骤时，不要跑 `/interrogate`。
4. 完成标准写成哪条测试变绿，不要写成「优化两小时」。
5. 改文案却不跑 `flutter gen-l10n`，界面上仍是旧 key。

---

## 六、本仓路径

- 路由：`lib/app/router/app_router.dart`、`lib/app/router/app_routes.dart`
- 环境与 Mock：`lib/app/environment/env_config.dart`
- 圆角：`lib/app/design/app_radius.dart`
- 文案：`lib/l10n/`
- 登录示例：`lib/features/auth/`
- 新功能脚本：`scripts/create_feature.sh`
- 模型配置：`~/.cursor/rules/pstack-models.mdc`
