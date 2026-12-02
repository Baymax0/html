# @Lzw — 个人博客

纯静态站点，无后端。文章以原始 Markdown 存放，页面运行时加载渲染。

首页两大区块 Tools / Blog，可用 `index.html?view=tools` 或 `?view=blog` 单独显示。

已上线：**https://leezw.com.cn**（CloudBase 静态托管 + 自定义域名）

## 目录

```
html/
├── index.html            首页（Tools + Blog）
├── post.html             文章详情  post.html?slug=xxx
├── tags.html             标签浏览  tags.html?t=日常
├── archive.html          按年归档
├── style.css             全部样式（含深色模式）
├── app.js                全部逻辑
├── posts.json            构建产物，勿手改
├── posts/                ★ Markdown 原文（34 篇）
├── img/                  文章图片
├── assets/marked.min.js  Markdown 渲染库（本地，无 CDN 依赖）
├── build.command         扫描 posts/ → 生成 posts.json（双击即可）
└── tools/opendoor/       开门助手
```

## 日常使用

### 本地预览

```bash
cd /Users/lzw14/Desktop/Project/html
python3 -m http.server 8899
```

打开 http://127.0.0.1:8899

> 必须走 http，不能双击 `index.html`。浏览器禁止 `file://` 下的 fetch。

### 修改已有文章

直接编辑 `posts/xxx.markdown`，保存后刷新页面即可。**无需重跑脚本**——正文是运行时读取的，只有标题、日期、标签变了才需要重跑。

### 新增文章

1. 在 `posts/` 下新建 `YYYY-MM-DD-slug.markdown`
2. 复制一份 front matter 模板（见下）
3. 双击 `build.command`（或终端里 `./build.command`），刷新页面

### front matter 模板

```yaml
---
layout: post
title: 文章标题
subtitle: 副标题，可留空
date: 2026-01-01 12:00:00
author: Lzw
tags:
  - 日常
header-img: img/post-bg-9.jpg
---
```

`tags` 可写多个，用 `- ` 列表。标签是自动统计的，不需要在别处注册。

### 删除文章

删掉 `posts/` 下的文件，然后跑一次 `build.command`。

## 首页视图参数

| URL | 显示 |
|---|---|
| `index.html` | Tools + Blog 都显示 |
| `index.html?view=tools` | 只显示 Tools（导航点 Tools 时） |
| `index.html?view=blog` | 只显示 Blog（导航点 Blog 时） |

根路径 `@Lzw` 始终回到完整首页。

单视图页（`?view=tools` / `?view=blog`）的页头与 Tags/Archive 完全一致：大标题 + 一行灰色副标题，位置对齐。完整首页 `index.html` 不显示页头。

## 部署到 CloudBase

- 环境 ID：`inland-mandrill-d4ffh2w8c1643875`（ap-shanghai，个人版，到期 2027-11-23）
- 默认域名：https://inland-mandrill-d4ffh2w8c1643875-1256043088.tcloudbaseapp.com
- 自定义域名：**https://leezw.com.cn**（HTTP 网关，`/` 重写前缀 `/leezw` → 静态托管）

全量部署（整个目录推到站点根）：

```bash
tcb login                        # 首次需要，扫码授权
tcb hosting deploy . / -e inland-mandrill-d4ffh2w8c1643875 \
  --ignore .git,.gitignore,.DS_Store,README.md,README2.md,deploy.sh,build.command,tools/opendoor/token.txt
```

> `deploy.sh` 是**旧版单页站**的脚本（只复制 `index.html` / `token.txt` / `auto.html`），与新站的多页面结构不匹配，**不要再用**。以上 `tcb hosting deploy` 命令为准。

- CloudBase 默认测试域名每次从地址栏访问都会先弹「风险提醒」页（3 秒倒计时），这是平台对 `*.tcloudbaseapp.com` 的限制。绑定已备案的自定义域名后不再出现。
- `posts.json` 必须先由 `build.command` 生成再部署，否则线上文章列表为空。

## 几点说明

**图片**：`img/` 现约 12MB。所有 PNG 已转 JPEG（`-q 90 -b white`），仅在转换后体积变小时替换原文件（原始 48MB → 12MB）。转换后仍变大的 5 张 PNG 保留原格式（`painting/2020/` 下 5 张线稿）。`app.js` 中保留了扩展名自动重试兜底（`.png` ↔ `.jpeg` ↔ `.jpg`），并为正文图片统一加 `loading="lazy"`。

> 原始 `img/` 备份在 `/Users/lzw14/web/.MyBlog-png-backup-20261202/img`（48MB），确认无误后可删。批量转换脚本 `png-to-jpeg.command` 未随仓库保留。

**开门助手**：`tools/opendoor/token.txt` 含真实 sessionId，**已随站点部署上线**。任何人访问 `/tools/opendoor/token.txt` 都能拿到这个 token 并触发开门。若要公开长期运行，建议把 token 挪到后端校验，或至少改成不可猜的随机路径。

**深色模式**：跟随系统 `prefers-color-scheme`，无需手动切换。开门助手页面同样支持。

**备案号**：`浙ICP备2026106655号` 已加到全站所有页面页脚（`index.html` / `post.html` / `tags.html` / `archive.html` / `tools/opendoor/index.html` / `tools/opendoor/auto.html`），均链接至 `https://beian.miit.gov.cn/`。要改备案号，全局搜索 `浙ICP备` 替换即可。

**开门助手页面风格**：`tools/opendoor/` 下的页面与主站共用同一套设计变量（纯白/纯黑背景、同一字体栈、同样的灰色系与下划线标题），顶部保留面包屑导航 `@Lzw : Tools / 开门助手`。

**站内搜索**：未实现。纯静态下需要预生成索引，如需可后续加。

## 技术要点

- **渲染链路**：`posts.json` 提供列表元数据（标题/日期/标签/摘要），正文由 `post.html` 在运行时 `fetch` 对应的 `posts/*.markdown`，用本地 `marked.min.js` 转 HTML。
- **旧文兼容**：`app.js` 的 `fixPaths()` 会剥离旧 Jekyll 文章里残留的 `<script>` / `<link>`，并把以 `/` 开头的绝对路径改为相对路径；`hydrateImages()` 会把旧的 `blank.gif` + `data-src` 懒加载写法还原成真实 `src`。
- **路径前缀**：站点部署在 `/leezw` 子目录、域名走 `PathRewrite.Prefix=/leezw`，所以**页面内一律用相对路径**，不要写 `/xxx` 开头的绝对路径，否则会变成 `/leezw/xxx` 双拼。
