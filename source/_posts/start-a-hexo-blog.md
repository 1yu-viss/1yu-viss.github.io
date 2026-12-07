---
title: 开坑：用 Hexo + Butterfly 搭一个自己的技术博客
date: 2026-12-07 22:30:00
updated: 2026-12-07 22:30:00
categories:
  - 折腾
tags:
  - Hexo
  - Butterfly
  - 建站
description: 记录这个博客的技术选型、目录结构和日常写作流程，方便以后自己回看。
cover: /img/cover-1.svg
top_img: /img/banner.svg
---

想了很久，还是决定有个自己的地方写东西。社交平台发出去的东西很快就沉了，代码片段、踩坑记录、看过的漏洞分析，散在各处找起来太麻烦。于是有了这个博客。

<!-- more -->

## 为什么选这套方案

需求很简单：纯静态、不花钱、写起来不痛、能长期维护。

| 方案 | 优点 | 放弃原因 |
| --- | --- | --- |
| WordPress | 生态全、后台可视化 | 要服务器和数据库，维护成本高 |
| Notion 导出 | 写作方便 | 样式不可控，SEO 差 |
| Hugo | 构建极快 | 主题自定义要懂 Go template |
| **Hexo + Butterfly** | 中文资料多、主题成熟、Markdown 直接写 | —— |

最终用 **Hexo 8** 生成静态页，主题是 **Butterfly**，托管在 **GitHub Pages**。整个流程没有服务器、没有数据库，成本为零。

## 一次发布发生了什么

```text
本地写 Markdown  →  git push 到 main
                        ↓
             GitHub Actions 自动跑 hexo generate
                        ↓
                    产物发布到 GitHub Pages
```

也就是说，日常只做两件事：写 `.md`，然后 push。构建这一步交给 CI，本地电脑装不装 Node 都不影响更新博客。

## 目录结构

```text
hexo-blog/
├── source/
│   ├── _posts/          # 所有文章，一篇一个 .md
│   ├── about/           # 关于页
│   ├── categories/      # 分类索引页
│   ├── tags/            # 标签索引页
│   └── img/             # 图片资源
├── scaffolds/           # 新建文章的模板
├── themes/butterfly/    # 主题
├── _config.yml          # 站点配置（标题、网址、每页篇数）
├── _config.butterfly.yml# 主题配置（菜单、侧边栏、评论）
└── .github/workflows/   # 自动部署脚本
```

需要改的地方其实只有两个文件：`_config.yml` 管站点本身，`_config.butterfly.yml` 管长什么样。其余都是内容。

## 写作流程

新建一篇：

```bash
npx hexo new "文章标题"
```

会生成 `source/_posts/文章标题.md`，改 Front-matter 就行：

```yaml
---
title: 文章标题
date: 2026-12-07 22:30:00
categories:
  - 安全
tags:
  - Web安全
  - CTF
description: 一句话摘要，会显示在首页卡片上
---
```

正文从 `<!-- more -->` 之后开始折叠，这句之前的内容会作为首页摘要。

本地预览：

```bash
npx hexo server
# 打开 http://localhost:4000
```

确认没问题，`git push`，两分钟后线上就更新了。

## 几个踩过的坑

{% note info flat %}
**路径别带中文和空格。** Hexo 的大部分工具链在含中文的绝对路径下偶尔会出奇怪的问题，项目目录建议全英文。
{% endnote %}

- `hexo init` 现在默认给的是 pnpm 版本脚手架，依赖装不上时直接删掉 `pnpm-*.yaml` 改用 npm 更省事。
- 主题放在 `themes/` 下直接提交进仓库，比用 submodule 省心，不用在 CI 里额外配 `submodules: recursive`。
- 图片用 `source/img/xxx.svg` 这种绝对路径引用，别用 `post_asset_folder`，否则换主题后路径全乱。

## 最后

这个博客不会追求日更。有值得记的东西就写一篇，写不动就放着。工具的意义是降低表达的门槛，不是制造 KPI。
