# Kazumi iPhone Duo / 灵动岛 IPA 构建说明

这个版本基于官方 `Predidit/Kazumi` 源码修改，保留原有规则、搜索、追番、播放、弹幕等功能，并增加：

- 更完整的动画分类标签和顶部横向分类选择。
- 按窗口宽度切换导航：窄屏使用底部标签，Duo 展开宽屏使用左侧导航，内容区延展到右侧。
- iOS 16.1+ 播放 Live Activity，并在支持灵动岛的 iPhone 上显示播放/暂停、剧集和进度。
- GitHub Actions 自动生成未签名 IPA，Windows 本地下载后再自签安装。

## 1. 上传到 GitHub

1. 在你的 GitHub 新建一个私有或公开仓库。
2. 解压本源码包，把**解压后的文件和文件夹**上传到仓库根目录，不要只上传 zip 文件本身。
3. 保留 `LICENSE` 和原项目版权信息。

## 2. 配置 Bundle ID

建议使用你自己的唯一 Bundle ID，例如：

```text
com.你的英文名.kazumi
```

两种配置方式任选一种：

- 在仓库 `Settings → Secrets and variables → Actions → Variables` 新建 `KAZUMI_BUNDLE_ID`。
- 或运行工作流时，在 `bundle_id` 输入框临时填写。

灵动岛扩展会自动使用 `主 Bundle ID + .KazumiLiveActivity`。

## 3. 在 GitHub 构建 IPA

1. 打开仓库的 `Actions`。
2. 选择 `Build unsigned iOS IPA`。
3. 点击 `Run workflow`。
4. 等待构建完成后，下载名为 `Kazumi-ios-duo-unsigned-ipa` 的 artifact。
5. 解压 artifact，里面的 `Kazumi_ios_..._no_sign.ipa` 就是待签名安装包。

工作流使用官方项目同类流程执行：

```text
flutter build ios --release --no-codesign
```

并把 `Runner.app`、内嵌框架和 `KazumiLiveActivity.appex` 一起打包为未签名 IPA。

## 4. Windows 自签安装

推荐在 Windows 使用 Sideloadly：

1. 安装 iTunes/iCloud 的非 Microsoft Store 版本，或按 Sideloadly 官方说明准备依赖。
2. 打开 Sideloadly，连接 iPhone。
3. 选择下载得到的 `.ipa`。
4. 使用你自己的 Apple ID 签名。
5. 安装后在 iPhone 的 `设置 → 通用 → VPN与设备管理` 中信任开发者证书。

不要把 Apple ID、证书、私钥、描述文件或 GitHub Token 发给任何人，也不要提交到仓库。

## 5. 灵动岛注意事项

- 需要 iOS 16.1 或更高版本。
- 灵动岛界面只在带灵动岛的 iPhone 硬件上显示；普通 iPhone 只显示锁屏 Live Activity。
- 首次播放后如未显示，检查 `设置 → Kazumi → 实时活动` 是否开启。
- 当前实现使用本地 ActivityKit 更新，不需要推送服务器，也不需要 APNs。
- 最终效果需要在真机签名安装后验证；GitHub 只能完成编译和打包，不能验证真实灵动岛外观。

## 6. Kazumi 规则

本修改不改动 Kazumi 的规则系统和数据来源。番剧来源仍按 Kazumi 原有方式，由你在应用内自行导入、管理和选择规则。
