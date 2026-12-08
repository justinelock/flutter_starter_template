# 打包与常用命令

App（iOS / Android / Web）本地开发、Release 打包与环境变量速查。

---

## 1. 环境准备

```bash
# 检查 Flutter 环境
flutter doctor -v

# 拉依赖
flutter pub get
```

**iOS 额外要求**：

- macOS + Xcode（从 App Store 安装）
- Xcode Command Line Tools：`xcode-select --install`
- Apple Developer 账号（真机调试 / 上架）
- 首次在 Xcode 打开 `ios/Runner.xcworkspace`，配置 **Signing & Capabilities**（Team、Bundle ID）

**Android 额外要求**：

- Android SDK（Android Studio 或 command-line tools）
- 接受 licenses：`flutter doctor --android-licenses`

---

## 2. 本地运行（Debug）

```bash
# 列出设备
flutter devices

# iOS 模拟器
flutter run -d ios

# Android 模拟器 / 真机
flutter run -d android

# 应用只读 APP_ENV，见 lib/app/environment/app_environment.dart
flutter run --dart-define=APP_ENV=debug
flutter run --dart-define=APP_ENV=prod

# Chrome Web
flutter run -d chrome
```

---

## 3. iOS 打包

### 3.1 最常用：生成 IPA（不上传 App Store）

**仅构建、本地/Xcode 后续签名**（CI 或手动导出常用）：

```bash
flutter build ipa --release --no-codesign
```

产物目录：

```
build/ios/ipa/
  flutter_starter_template.ipa
build/ios/archive/    # Xcode archive
```

**指定环境**（应用只读 `APP_ENV`）：

```bash
flutter build ipa --release --no-codesign --dart-define=APP_ENV=prod
```

**覆盖 pubspec 版本**：

```bash
flutter build ipa --release --no-codesign \
  --build-name=1.0.0 \
  --build-number=1 \
  --dart-define=APP_ENV=prod
```

### 3.2 带版本号

版本也可写在 `pubspec.yaml`（当前 `version: 1.0.0+1`），或命令行覆盖：

```bash
flutter build ipa --release --no-codesign \
  --build-name=1.3.4 \
  --build-number=35
```

### 3.3 完整签名并上传 App Store Connect

需已在 Xcode / Apple Developer 配置好证书与 Provisioning Profile：

```bash
# 自动签名 + 导出（需 ios/ 工程 Signing 正确）
flutter build ipa --release
```

成功后可用 **Transporter** 或 `xcrun altool` 上传 `build/ios/ipa/*.ipa` 到 App Store Connect。

### 3.4 仅构建 iOS App（不打包 IPA）

```bash
flutter build ios --release --no-codesign --dart-define=APP_ENV=prod
```

再用 Xcode：`Product → Archive` 手动归档。

### 3.5 清理后重打

```bash
flutter clean
flutter pub get
cd ios && pod install && cd ..   # 若 CocoaPods 报错时再执行
flutter build ipa --release --no-codesign
```

### 3.6 iOS 常见问题

| 现象 | 处理 |
| --- | --- |
| Signing 失败 | Xcode 打开 `ios/Runner.xcworkspace`，选 Team，勾选 Automatically manage signing |
| Pod 相关错误 | `cd ios && pod install --repo-update` |
| 架构 / 模拟器 | Release 包打真机/arm64；模拟器用 `flutter run -d ios` |
| 更新检测 | 下载地址读 `downloadUrl` 或 `iosUrl`，见 `lib/features/version/data/models/version_info_model.dart` |

---

## 4. Android 打包

### 4.1 单次打包

```bash
./scripts/build_apk.sh 1.3.4 35
```

产物：`dist/release/app-release-v1.3.4.apk`

**可选环境变量**：

```bash
# 打包前 clean
CLEAN=1 ./scripts/build_apk.sh 1.3.4 35

# 脚本会把这两个变量传给 flutter。lib/ 不读它们，只读 APP_ENV。
API_BASE_URL=https://app.example.com WS_BASE_URL=wss://app.example.com \
  ./scripts/build_apk.sh 1.0.0 1
```

`scripts/build_apk_lib.sh` 会调用 `scripts/release_version_sql.sh`。该文件不在仓库里，脚本打印「跳过: 未找到 release_version_sql.sh」，不生成 SQL。`API_BACKUP_HOSTS`、`DESCRIPTION`、`SKIP_RELEASE_DB` 不会改变这次打包。

### 4.2 自动递增版本（推荐日常发版）

`scripts/build_apk_lib.sh` 把下次版本写到 `build/version.next`。这个文件要跑过 `scripts/build_apk_next.sh` 才出现，仓库里没有。

```bash
# 按 version.next 打包并递增
./scripts/build_apk_next.sh

# 带发布说明 + 覆盖 API/WS
API_BASE_URL=https://app.example.com WS_BASE_URL=wss://app.example.com \
  ./scripts/build_apk_next.sh -d "bug fix"

# 重置下次版本
./scripts/build_apk_next.sh init 1.0.0 1
```

### 4.3 手动 flutter 命令

```bash
flutter build apk --release \
  --build-name=1.0.0 \
  --build-number=1 \
  --obfuscate \
  --split-debug-info=dist/release/debug-info \
  --dart-define=APP_ENV=prod
```

---

## 5. Web 打包

```bash
# 标准 Release（图标 tree-shake）
flutter build web --release --tree-shake-icons
```

仓库里没有 `build_web.sh`。产物在 `build/web/`。

> Web Release 使用浏览器当前域名作为 API，**不参与** App 主备 failover。

---

## 6. 编译期参数（dart-define）汇总

| 变量 | 谁读取 |
| --- | --- |
| `APP_ENV` | `lib/app/environment/app_environment.dart`。`prod` 为正式，其他值是 debug。 |
| `API_BASE_URL`、`WS_BASE_URL` | `scripts/build_apk_lib.sh` 会传给 `flutter build`。`lib/` 里没有对应的 `fromEnvironment`。 |

```bash
flutter build ipa --release --no-codesign \
  --build-name=1.0.0 --build-number=1 \
  --dart-define=APP_ENV=prod
```

---

## 7. 版本号管理

| 来源 | 说明 |
| --- | --- |
| `pubspec.yaml` | `version: 1.0.0+1`（名称 + 构建号） |
| `build/version.next` | `scripts/build_apk_next.sh` 写入。未打包前仓库里没有这个文件。 |
| `--build-name` / `--build-number` | 命令行覆盖，iOS/Android 通用 |

`scripts/release_version_sql.sh` 不在仓库里。`scripts/build_apk_lib.sh` 找不到它就跳过。

---

## 8. 测试

```bash
# 单元测试
flutter test

# 分析
flutter analyze
```

---

