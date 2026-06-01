# macOS 版编译指南

## 概述

Movies Box 支持 macOS 平台。以下是在 Mac 上编译 macOS App 的详细步骤。

## 前置要求

- macOS 10.15 (Catalina) 或更高版本
- Xcode 12 或更高版本
- Apple Developer 账号（可选，用于发布）

## 编译步骤

### 1. 创建 macOS 项目

由于 SwiftUI 项目需要在 Xcode 中配置平台目标，我们需要创建一个新的 macOS 项目：

1. 打开 Xcode
2. 选择 "Create a new Xcode project"
3. 选择 "macOS" 标签
4. 选择 "App" 模板
5. 填写项目信息：
   - Product Name: `MoviesBox`
   - Bundle Identifier: `com.moviesbox.app`
   - Interface: `SwiftUI`
   - Language: `Swift`

### 2. 复制源代码

将 `/workspace/ios/MoviesBox/MoviesBox/` 中的所有 `.swift` 文件复制到新项目的源文件夹中：

```
MoviesBox/
├── App/
│   └── MoviesBoxApp.swift
├── Views/
│   ├── ContentView.swift
│   ├── HomeView.swift
│   ├── SearchView.swift
│   ├── ClassificationView.swift
│   ├── DetailsView.swift
│   ├── PlayerView.swift
│   └── MyView.swift
├── Models/
│   └── Models.swift
└── Services/
    └── ApiService.swift
```

### 3. 配置项目

#### 设置最低 macOS 版本
- 选择项目 -> TARGETS -> MoviesBox
- 设置 Deployment Target 为 macOS 10.15 或更高

#### 配置签名
- 选择 "Sign to Run Locally" 用于本地测试
- 或配置 Team 和签名证书用于分发

### 4. 编译和运行

```bash
# 使用命令行编译
cd /path/to/MoviesBox
xcodebuild -project MoviesBox.xcodeproj -scheme MoviesBox -configuration Release build
```

### 5. 导出 App

1. 菜单选择 `Product -> Archive`
2. 在 Organizer 窗口中点击 `Distribute App`
3. 选择分发方式：
   - **Copy App** - 直接复制 App
   - **App Store Connect** - 上传到 App Store
   - **Developer ID** - 使用 Developer ID 分发

## macOS 特定功能

应用已包含以下 macOS 特定优化：

- **窗口管理**: 默认最小窗口大小 800x600
- **菜单栏**: 包含帮助链接
- **全屏播放**: 视频播放器支持全屏切换
- **原生控件**: 使用 macOS 原生窗口控件

## 已知限制

1. **视频播放**: macOS 上的某些视频格式可能需要额外的解码器支持
2. **网络请求**: 如果后端服务不在本地，需要修改 `ApiService.swift` 中的 `baseUrl`
3. **沙盒模式**: 如果启用 App Sandbox，需要配置网络权限

## 配置后端地址

如果后端服务不在本机，需要修改 [ApiService.swift](file:///workspace/ios/MoviesBox/MoviesBox/Services/ApiService.swift#L5)：

```swift
private let baseUrl = "http://你的服务器地址:3000/api"
```

## 分发 App

### 本地分发

编译完成后，App 位于：
```
~/Library/Developer/Xcode/DerivedData/MoviesBox-xxx/Build/Products/Release/MoviesBox.app
```

### 使用 Developer ID 分发

1. 在 Apple Developer 网站申请 Developer ID
2. 使用 Xcode 签名并导出
3. 用户下载后需要在系统偏好设置中允许来自非 App Store 的应用

## 技术支持

如有问题，请访问：https://github.com/BiKing567/MoviesBox
