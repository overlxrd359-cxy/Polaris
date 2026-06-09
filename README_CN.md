<p align="center">
  <br>
  <a href="README.md">🇺🇸 English</a>
  &nbsp;·&nbsp;
  <a href="LICENSE">📄 MIT 许可</a>
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://img.shields.io/badge/Polaris-v0.0.2-8B5CF6?style=for-the-badge&logo=star&logoColor=white">
    <img src="https://img.shields.io/badge/Polaris-v0.0.2-6C5CE7?style=for-the-badge&logo=star&logoColor=white" alt="Polaris v0.0.2">
  </picture>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-14.0+-blue?logo=apple" alt="macOS 14.0+">
  <img src="https://img.shields.io/badge/Swift-5.9-orange?logo=swift" alt="Swift 5.9">
  <img src="https://img.shields.io/badge/SwiftUI-原生-purple?logo=swift" alt="SwiftUI">
  <img src="https://img.shields.io/badge/Core%20Data-持久化-green" alt="Core Data">
  <img src="https://img.shields.io/badge/许可-MIT-lightgrey" alt="MIT License">
</p>

<h1 align="center">
  <img src="https://raw.githubusercontent.com/twitter/twemoji/master/assets/svg/2b50.svg" width="28" alt="star">
  Polaris · 北极星
  <img src="https://raw.githubusercontent.com/twitter/twemoji/master/assets/svg/2b50.svg" width="28" alt="star">
</h1>

<p align="center"><em>规划智慧，执行卓越。</em></p>

<p align="center">
  <strong>AI 驱动的学习与工作规划助手 · macOS 原生应用</strong>
</p>

<br>

---

## ✨ 什么是 Polaris？

**Polaris**（北极星）是一款精美的 macOS 原生应用，帮助学生和上班族规划学习或工作路线。正如北极星指引旅人的方向，Polaris 帮助你在目标的航道上稳步前行。

只需将学习或工作计划以**任意格式**粘贴进来，**AI** 便会自动提取时间节点和任务，生成结构化的阶段计划。每日记录进度，AI 自动分析并推进计划，让你时刻清楚自己走到了哪里。

---

## 🎯 核心功能

<table>
<tr>
<td width="50%">

### 🧠 AI 智能规划

- **自由文本输入** — AI 自动识别时间点、模块和任务
- 支持 **OpenAI · Gemini · DeepSeek**（自带 API Key）
- **流式 AI 对话**，自动注入计划上下文

### 📊 精细进度追踪

- **每个阶段独立进度**（0%–100%），而非仅 完成/未完成
- **AI 自动推进**：分析每日日志，自动更新各阶段进度
- **加权平均算法**按阶段天数计算整体进度

</td>
<td width="50%">

### 🎨 高级感设计

- **毛玻璃质感** + RGB 流光特效
- **深色/浅色**双模式 + 极光流星动态背景
- **鼠标拖尾粒子** + 自定义光晕光标
- **中英文双语**支持

### 🔒 安全可靠

- **macOS 钥匙串**加密存储密码
- **多账户**支持，一键切换
- **自动登录** — 记住我

</td>
</tr>
</table>

---

## 🏗 项目架构

```
Polaris/
├── PlanerApp.swift              ← @main 入口 + Core Data 注入
├── AppDelegate.swift            ← 窗口样式（透明标题栏、自适应主题）
│
├── Core/
│   ├── DataModel/               ← Core Data 数据模型（4 个实体）
│   │   ├── PolarisDataModel.xcdatamodeld
│   │   └── PersistenceController.swift
│   └── Extensions/
│       ├── Color+Theme.swift    ← 自适应深色/浅色调色板
│       ├── View+Glass.swift     ← 毛玻璃效果 Modifier
│       └── View+Glow.swift      ← RGB 流光/动态边框效果
│
├── Models/
│   ├── PlanEntity+Extensions    ← 进度计算（加权平均算法）
│   ├── PlanPhase+Extensions     ← 阶段粒度进度
│   ├── DailyLog+Extensions      ← 每日日志辅助
│   └── AIConfig.swift           ← AI 提供商配置
│
├── Services/
│   ├── AIService/
│   │   ├── AIServiceProtocol    ← 协议 + 解析模型 + 工厂模式
│   │   ├── OpenAIProvider       ← GPT-4o 流式 API
│   │   ├── GeminiProvider       ← Gemini 2.0 Flash SSE 流式
│   │   └── DeepSeekProvider     ← OpenAI 兼容
│   ├── AuthManager.swift        ← 登录/注册/钥匙串
│   ├── ThemeManager.swift       ← 深色/浅色 + 语言 + 极光开关
│   └── PlanParserService.swift  ← 文本预处理
│
├── ViewModels/
│   ├── PlanInputViewModel       ← AI 解析状态机
│   └── AIChatViewModel          ← 流式对话 + 快捷提问
│
├── Views/
│   ├── Main/
│   │   ├── ContentView          ← 根导航（SplitView 双栏）
│   │   ├── SidebarView          ← 计划列表 + 进度环
│   │   └── WelcomeView          ← 动画欢迎页
│   ├── Plan/
│   │   ├── PlanInputView        ← 文本输入 + AI 解析触发
│   │   ├── PlanDetailView       ← 完整详情（时间轴 + 阶段 + 日志）
│   │   ├── PlanPhaseCard        ← 阶段卡片（时间线圆点 + 进度条）
│   │   ├── PlanTimelineView     ← 甘特图式水平时间轴
│   │   └── DailyLogView         ← 每日任务记录
│   ├── AI/
│   │   ├── AIAnalysisView       ← 解析结果展示
│   │   ├── AIChatView           ← 完整聊天界面
│   │   └── AIChatBubble         ← 消息气泡（Markdown 渲染）
│   ├── Auth/
│   │   ├── AuroraLoginView      ← 极光流星登录界面
│   │   └── AccountMenuView      ← 账户切换/改密/退出
│   ├── Settings/
│   │   └── SettingsView         ← API 密钥 + 主题 + 语言
│   └── Components/
│       ├── TechBackground       ← 网格 + 粒子 + 极光背景
│       ├── GlassCard            ← 可复用毛玻璃卡片
│       ├── GlowButton           ← hover 发光按钮
│       ├── ProgressRing         ← 动画渐变进度环
│       ├── NeonDivider          ← 发光分割线
│       ├── GlowCursor           ← 自定义 RGB 光标
│       └── MouseTrailView       ← 鼠标粒子拖尾
│
└── Utilities/
    ├── HapticManager            ← 触觉反馈封装
    └── KeychainHelper           ← 安全密码存储
```

---

## 🛠 技术栈

| 层级            | 技术                              |
| --------------- | --------------------------------- |
| **UI**          | SwiftUI（原生）                   |
| **AppKit 桥接** | NSViewRepresentable（光标、窗口） |
| **数据**        | Core Data（4 实体，级联删除）     |
| **AI**          | URLSession + SSE 流式             |
| **安全**        | macOS 钥匙串（Security 框架）     |
| **触觉**        | NSHapticFeedbackManager           |
| **最低系统**    | macOS 14 Sonoma+                  |

---

## 🚀 快速开始

### 环境要求

- macOS 14 (Sonoma) 或更高版本
- Xcode 15.2+
- 以下任一 API Key：[OpenAI](https://platform.openai.com) · [Google AI](https://aistudio.google.com) · [DeepSeek](https://platform.deepseek.com)

### 构建与运行

```bash
# 克隆项目
git clone https://github.com/your-username/Polaris.git
cd Polaris

# 在 Xcode 中打开
open Polaris.xcodeproj

# 构建并运行（Cmd+R）
```

### 首次使用

1. 🔑 在极光登录界面**创建账号**
2. ☑️ 勾选**"记住我"**开启自动登录
3. ⚙️ 进入**设置** → 添加 AI 提供商 API Key
4. ➕ 点击 **＋** → 粘贴计划 → **AI 解析**
5. 📝 每日记录任务 → 观察进度自动推进

---

## 🗺 路线图

- [x] AI 计划解析（OpenAI / Gemini / DeepSeek）
- [x] 流式 AI 对话
- [x] 阶段粒度进度追踪
- [x] AI 自动推进进度
- [x] 用户认证（钥匙串加密）
- [x] 深色 / 浅色模式
- [x] 极光流星特效
- [x] 中英文双语
- [ ] iCloud 同步
- [ ] 日历集成
- [ ] 桌面小组件
- [ ] iOS 配套应用

---

## 📄 开源许可

本项目基于 **MIT 许可协议**开源 — 详见 [LICENSE](LICENSE) 文件。

---

<p align="center">
  <sub>献给每一位探索者、学习者和追梦人 ❤️</sub>
  <br><br>
  <sub>⭐ 如果这个项目对你有帮助，给个 Star 吧！</sub>
</p>
