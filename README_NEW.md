# Movies Box - iOS版本

这个项目是对原始Android Movies Box应用的重写，将其移植到苹果设备（iOS）。项目分为两部分：Node.js后端API服务和SwiftUI iOS前端。

## 项目结构

```
/workspace/
├── backend/              # Node.js后端API服务
│   ├── config/
│   │   └── sites.js      # 站点配置
│   ├── parsers/
│   │   ├── tbysParser.js # 拖布影视解析器
│   │   └── parserFactory.js
│   ├── server.js         # Express服务器入口
│   └── package.json
└── ios/
    └── MoviesBox/        # SwiftUI iOS应用
        └── MoviesBox/
            ├── MoviesBoxApp.swift
            ├── ContentView.swift
            ├── Models/
            │   └── Models.swift
            ├── Services/
            │   └── ApiService.swift
            └── Views/
                ├── HomeView.swift
                ├── SearchView.swift
                ├── ClassificationView.swift
                ├── DetailsView.swift
                ├── PlayerView.swift
                └── MyView.swift
```

## 如何运行

### 1. 启动后端服务

```bash
cd /workspace/backend
npm install
npm start
```

后端服务将在 `http://localhost:3000` 启动。

### 2. 运行iOS应用

1. 打开Xcode
2. 打开项目：`/workspace/ios/MoviesBox`
3. 选择模拟器或连接真机
4. 点击运行按钮

### 注意事项

- 确保iOS设备和Mac在同一网络，或修改`ApiService.swift`中的`baseUrl`为后端服务的实际地址
- 如果使用真机，需要配置开发者证书

## 功能说明

### 后端API

提供以下接口：
- `GET /api/sites` - 获取支持的站点列表
- `GET /api/home` - 获取首页内容
- `GET /api/search` - 搜索影视
- `GET /api/details` - 获取详情页
- `GET /api/playurl` - 获取播放地址
- `GET /api/classification` - 获取分类选项
- `GET /api/classification/list` - 获取分类列表

### iOS应用

包含以下页面：
- 首页 - 轮播图和分类推荐
- 分类 - 按分类筛选
- 搜索 - 搜索功能
- 详情 - 影视详情和选集
- 播放 - 视频播放
- 我的 - 个人中心（待完善）

## 技术栈

### 后端
- Node.js
- Express.js
- Axios (HTTP请求)
- Cheerio (HTML解析)
- CORS (跨域支持)

### iOS前端
- Swift 5+
- SwiftUI
- AVKit (视频播放)
- Async/Await (网络请求)

## 免责声明

本项目仅供学习和研究使用，所有数据来源于第三方网站。请遵守相关法律法规，不要用于非法用途。
