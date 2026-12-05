# AetherTech Cloud — WHMCS 客户区主题

LyerHost / AetherTech Cloud 使用的 WHMCS 主题，在线效果见 https://lyerhost.com 。
它是官方 **twenty-one** 主题的子主题（`theme.yaml` 里配置了 `parent: twenty-one`），没有改过的模板和资源都直接从父主题继承，所以升级 WHMCS 也不会被覆盖。

## 特点

- 深海蓝、暖橙、冷蓝紫三色品牌层，不改动 WHMCS 核心 PHP
- 独立的客户区外壳和产品中心
- 首页做了品牌化排版，用 three.js 渲染节点和世界线动效（数据在 `data/nodes.json` 和 `data/world-lines.json`）
- 客户区保留 WHMCS 原有的信息架构；提示框用纯 CSS 渐入，并支持 `prefers-reduced-motion`
- 兼容 WHMCS 8.x，继续使用 twenty-one 自带的 Bootstrap、jQuery 和 Font Awesome 版本

## 安装

1. 把整个目录上传到 `<whmcs>/templates/aethertech-cloud/`
2. 确认 `templates/twenty-one` 存在（父主题）
3. 后台 → System Settings → General Settings → Template 选择 **AetherTech Cloud**
4. 清模板缓存：Utilities → System → System Cleanup → Empty Template Cache

白屏或者想回滚：把系统模板切回 twenty-one 就能立即恢复。

## 字体

仓库里**没有**包含 PingFang SC 字体（苹方是 Apple 的版权字体，不能再分发）。需要的话请自行把 `PingFangSC-Light.ttf` 放进 `fonts/`，不放的话会回退到系统字体。

## 说明

部分 `.tpl` 是从 WHMCS twenty-one 复制后修改的，那部分的版权仍归 WHMCS 所有。