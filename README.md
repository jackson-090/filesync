# FileSync - 局域网跨平台文件传输

Android 与 Windows 之间的局域网文件互传工具，无需互联网连接，基于 TCP 直连传输。

## 功能

- **跨平台** — Android ↔ Windows 双向互传
- **设备自动发现** — UDP 广播自动扫描局域网内设备
- **不限文件类型** — 文档、图片、视频、APK 等任意文件
- **实时进度** — 传输速度、百分比、剩余时间
- **传输历史** — 自动记录、支持清除
- **中英双语** — 中文 / English 界面切换
- **深色模式** — 跟随系统主题

## 技术实现

- **框架**: Flutter 3.x / Dart
- **状态管理**: Provider + ChangeNotifier
- **设备发现**: UDP 多播 (224.0.0.1:55555) + 广播
- **文件传输**: TCP Socket 直连，JSON 头 + 原始字节流
- **本地存储**: sqflite（历史记录）
- **国际化**: 自定义 S 类，运行时切换

## 项目结构

```
lib/
├── main.dart
├── generated/
│   └── l10n.dart              # 国际化
├── models/
│   ├── device.dart            # 设备模型
│   ├── transfer_task.dart     # 传输任务模型
│   └── transfer_history.dart  # 传输历史模型
├── services/
│   ├── network/
│   │   ├── network_service.dart  # UDP 设备发现
│   │   └── tcp_service.dart      # TCP 文件传输
│   ├── transfer/
│   │   └── transfer_service.dart # 传输队列管理
│   ├── file/
│   │   └── file_service.dart     # 文件选择与存储
│   ├── history/
│   │   └── history_service.dart  # 历史记录
│   └── platform/
│       └── firewall_service.dart # Windows 防火墙
└── ui/
    ├── screens/
    │   └── home_screen.dart      # 四页主界面
    ├── widgets/
    │   └── device_list.dart      # 设备列表组件
    └── themes/
        └── app_theme.dart        # 主题定义
```

## 构建

**前置要求**: Flutter SDK 3.x、Android Studio、Visual Studio 2022（含 C++ 桌面开发）

```bash
# 安装依赖
flutter pub get

# Android APK
flutter build apk --release

# Windows EXE
flutter build windows --release
```

## 使用说明

1. 两台设备连接同一局域网（同一 WiFi）
2. 打开 FileSync，在「设备」页自动发现对方
3. 在「传输」页选择目标设备 → 选择文件 → 开始传输
4. 接收的文件保存在：
   - **Android**: `文件管理器 → Android → data → com.example.filesync → files → FileSync`
   - **Windows**: `文档 → FileSync`

## 许可证

MIT License
