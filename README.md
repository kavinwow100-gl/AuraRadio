# 风听电台 (AuraRadio) — iPhone 12 原生 iOS 收音机 & 离线无损播放器

基于 SwiftUI + AVPlayer + AVAudioEngine 打造的原生 iOS 收音机应用，内置 `stations.json` 全部 **663 个电台、16 个分类**，并支持离线导入播放 **MP3 / FLAC / M4A / WAV** 本地音乐。

## 核心特性

1. **全协议直播兼容与后台常驻**
   - 已配置 `NSAllowsArbitraryLoads = true`，全面兼容 HTTP / HTTPS、HLS `.m3u8` 与 Shoutcast/Icecast 流。
   - 已开启后台音频模式（`UIBackgroundModes: audio`），息屏/切换 App 持续播放，支持 **锁屏界面 / 控制中心 / AirPods 切台与暂停**，断流自动重连。
2. **4 套一键切换唯美动态场景风格**（点击首页右上角胶囊按钮一键轮换，长按弹出完整预览卡片）
   - **风之谷（宫崎骏动漫风格）**：手绘感晴空云海、青草缓坡与飘浮蒲公英。
   - **纳格兰（魔兽世界外域浮空岛）**：翡翠浮空岛、流动星银瀑布、双月暮光与上升微光粒子。
   - **HitFM 88.7（潮流霓虹电波）**：暗黑播音室底色、红蓝霓虹脉冲声波与 `ON AIR` 调频质感。
   - **深夜黑胶（助眠暖琥珀）**：柔和电子管暖光与静谧夜色，适合睡前听台。
3. **人性化音效与氛围系统**
   - **实景氛围白噪音叠加**（电台 & 本地音乐均生效）：轻风草地、细雨窗台、暖炉微火、复古黑胶，独立音量可调。
   - **电台听感模式**：音乐高保真 / 播音人声清晰（`AVAudioSession.Mode.spokenAudio`）。
   - **6 段均衡器 + 空间混响**（本地音乐全频段实时 DSP 生效）：内置「原声 / HitFM 动感 / 人声清晰 / 重低音 / 深夜暖声 / 音乐厅」预设及自定义频段。
4. **本地音乐标签页（离线 MP3 / FLAC）**
   - 点击「导入 MP3 / FLAC」直接从 iPhone「文件」App 批量导入；也可在「文件」App → **我的 iPhone → 风听电台** 中直接拖放歌曲。
   - 支持进度拖动、顺序/随机/单曲循环、锁屏控制与实时 6 段 EQ。
5. **搜索、收藏、最近收听 & 渐弱定时关机**
   - 实时检索 663 个电台与 16 个分类，支持「随心听」随机切台。
   - 定时关机支持 15/30/45/60/90 分钟及自定义，**最后 15 秒自动轻柔淡出音量**后暂停。

---

## 新手保姆级教程：GitHub 云端免费打包 `.ipa` + Windows 装到 iPhone 12

> 全程不需要 Mac 电脑！GitHub Actions 提供免费的云端 macOS 环境自动帮你编译 `.ipa`。

### 第一步：注册/登录 GitHub 并新建仓库

1. 打开 [https://github.com](https://github.com) 并登录你的账号。
2. 点击右上角 **+** 号 → **New repository**。
3. 仓库名填 `AuraRadio`（随便起），可见性选 **Public（公开）**（公开仓库使用 GitHub Actions macOS 编译**完全免费不限量**；Private 私有仓库每月也有免费额度但消耗较快，建议选 Public，因为 `stations.json` 已脱敏无个人隐私）。
4. **不要勾选** Add a README file，直接点击绿色按钮 **Create repository**。

### 第二步：把本文件夹上传到 GitHub

在 Windows 上打开 **PowerShell**（或者在 VS Code / Antigravity 终端里），依次执行以下命令（把下面的 `你的GitHub用户名` 替换成你自己的用户名）：

```powershell
cd E:\Antigravity\Online-Radio
git init
git branch -M main
git add .
git commit -m "Initial commit: AuraRadio iOS app"
git remote add origin https://github.com/你的GitHub用户名/AuraRadio.git
git push -u origin main
```

> 提示：如果第一次推送弹出 GitHub 登录窗口，按提示点击浏览器授权登录即可。

### 第三步：在 GitHub 网页上等待云端编译并下载 `.ipa`

1. 刷新你的 GitHub 仓库页面，点击顶部标签栏的 **Actions**。
2. 你会看到一条正在运行的任务 **Build iOS IPA (AuraRadio)**（黄色转圈表示正在云端 macOS 编译，大约需要 **2~4 分钟**）。
   - 如果后续想手动重新编译，可以在左侧点击 **Build iOS IPA (AuraRadio)** → 右侧 **Run workflow**。
3. 等它变成**绿色对勾 ✅** 后，点进这条构建记录。
4. 滑到页面最下方的 **Artifacts** 区域，点击 **AuraRadio-iOS-IPA** 下载到本地电脑。
5. 下载得到的是一个 `.zip` 压缩包，**右键解压**，里面就是编译好的 **`AuraRadio-iOS.ipa`**！

### 第四步：在 Windows 上装到 iPhone 12

下面任选一种免费工具即可（推荐 **Sideloadly**，最稳定干净）：

#### 方式 A：使用 Sideloadly（推荐）

1. 在 Windows 安装官方版 **iTunes（非 Microsoft Store 版）** 和 **iCloud（非 Store 版）**，再下载安装 [Sideloadly](https://sideloadly.io/)。
2. 用数据线将 **iPhone 12** 连接到 Windows 电脑，手机上弹出「信任此电脑」时点**信任**并输入锁屏密码。
3. 打开 **Sideloadly**：
   - `iDevice` 一栏会自动识别你的 iPhone 12。
   - 把解压出来的 **`AuraRadio-iOS.ipa`** 拖进左侧大大的 **IPA** 图标里。
   - `Apple ID` 填入你的 Apple ID 邮箱（仅用于苹果官方免费个人签发证书，建议与手机一致或用小号）。
   - 点击 **Start**，按提示输入 Apple ID 密码与手机收到的 6 位双重认证验证码。
4. 等待进度条显示 **Done**，桌面就会出现 **风听电台** 图标！

#### 方式 B：使用爱思助手

1. Windows 安装并打开 [爱思助手](https://www.i4.cn/)，数据线连接 iPhone 12 并信任电脑。
2. 顶部菜单选择 **工具箱 → IPA 签名**。
3. 点击 **添加 IPA 文件**，选中解压出来的 **`AuraRadio-iOS.ipa`**。
4. 选择 **使用 Apple ID 签名**，添加你的 Apple ID 并点击 **开始签名**。
5. 签名完成后点击 **打开已签名 IPA 位置**，然后在爱思助手左侧 **应用游戏 → 导入安装**，选中刚签名好的 `.ipa` 即可安装到手机。

### 第五步：首次在 iPhone 12 上信任证书 & 开启开发者模式

1. **信任个人开发者证书**：打开 iPhone 12 **设置 → 通用 → VPN 与设备管理** → 点击你的 Apple ID 邮箱 → 点击 **信任“xxx”**。
2. **开启开发者模式**（iOS 16 及以上首次自签需要）：打开 **设置 → 隐私与安全性 → 滑到最底部「开发者模式」** → 打开并按提示重启一次手机即可。
3. 回到桌面，点击 **风听电台**，开始畅听！

> **关于 7 天续签小贴士**：使用免费个人 Apple ID 签名安装的 App 有效期为 7 天，到期前把手机连一次电脑（或开启 Sideloadly 的 Wi-Fi 自动刷新 `Automatically refresh`），即可无感续签，**收藏夹、主题设置和已导入的本地 MP3/FLAC 都不会丢失**。
