# 码上笔记 · Hexo 技术博客

一个已经搭好的 Hexo 8 + Butterfly 静态博客，托管在 GitHub Pages。
**你只需要 push，构建和发布由 GitHub Actions 自动完成。**

---

## 一、开箱前必须改的 3 处占位符

### 1. 站点地址（`_config.yml`）

找到这一行，把 `YOURNAME` 换成你的 GitHub 用户名：

```yaml
url: https://YOURNAME.github.io
```

- 如果仓库名就叫 `<你的用户名>.github.io` → 保持上面这样
- 如果仓库名是 `blog` 之类的其他名字 → 写成 `https://YOURNAME.github.io/blog`

### 2. 作者名（`_config.yml`）

```yaml
author: 博主      # 改成你的名字或 ID
title: 码上笔记   # 站点标题，想换就换
subtitle: '在代码与漏洞之间，记一点想法'
```

### 3. GitHub 链接（`_config.butterfly.yml`）

这个文件里有 3 处 `YOURNAME`，全部替换：

```yaml
social:
  fab fa-github: https://github.com/YOURNAME || GitHub || '#24292e'
aside:
  card_author:
    button:
      link: https://github.com/YOURNAME
```

顺带把 `source/about/index.md` 和 `_config.butterfly.yml` 里的邮箱 `you@example.com` 也改掉。

> 批量替换最快的方式：在项目根目录执行
> ```bash
> grep -rn "YOURNAME" . --include="*.yml" --include="*.md"
> ```
> 改完再跑一次，确认没有残留。

---

## 二、推到 GitHub

### 1. 建仓库

打开 https://github.com/new，**仓库名填 `<你的用户名>.github.io`**（这样地址就是 `https://用户名.github.io`，最省事）。

- 可见性选 **Public**（Private 仓库的 Pages 需要付费方案）
- **不要**勾选 Add README / .gitignore / license，保持空仓库

### 2. 本地已经是一个 git 仓库了

项目已经初始化好并做了首次提交，你只需要加远端然后推：

```bash
cd hexo-blog

# 换成你自己的仓库地址
git remote add origin https://github.com/YOURNAME/YOURNAME.github.io.git

git branch -M main
git push -u origin main
```

推送时会要求认证。**GitHub 从 2021 年起不再接受账号密码**，用下面任一种：

| 方式 | 做法 |
| --- | --- |
| **Personal Access Token（推荐）** | GitHub → Settings → Developer settings → Personal access tokens → Tokens (classic) → Generate new token，勾选 `repo` 权限。推送时用户名填 GitHub 用户名，**密码栏粘贴 token** |
| SSH key | `ssh-keygen -t ed25519 -C "邮箱"` 生成后，把 `~/.ssh/id_ed25519.pub` 内容加到 GitHub → Settings → SSH and GPG keys，然后把远端地址换成 `git@github.com:YOURNAME/YOURNAME.github.io.git` |
| Git Credential Manager | Windows 装了 Git 通常自带，首次推送会弹浏览器登录，登录一次以后都不用再输 |

token 建议用 `git config --global credential.helper manager` 让它记住，别每推一次都贴一遍。

### 3. 打开 Pages

推送完马上去仓库：**Settings → Pages → Build and deployment → Source 选 `GitHub Actions`**。

（**这一步必须做**，否则 Actions 会报 `Get Pages site failed`。）

### 4. 等它跑完

仓库顶部 **Actions** 标签页能看到 `Deploy Blog` 在跑，绿了就说明发布成功。
首次大约 2 分钟，之后每次 push 都会自动重新构建。

地址：`https://YOURNAME.github.io`（DNS 生效偶尔要等几十秒到几分钟）

---

## 三、日常写作

### 新建文章

```bash
npx hexo new "文章标题"
```

会在 `source/_posts/` 下生成 `文章标题.md`，模板已经配好：

```yaml
---
title: 文章标题
date: 2026-12-07 23:00:00
description:        # 首页卡片摘要，留空则自动截取正文
categories:         # 分类，决定「分类」页的归档
tags:               # 标签
cover: /img/cover-1.svg   # 卡片封面，可换成 /img/cover-2.svg、cover-3.svg 或自己的图
top_img: /img/banner.svg  # 页头大图
---
```

写完正文，`<!-- more -->` 放在你想让首页截断的位置。

### 本地预览

```bash
npx hexo server        # http://localhost:4000
```

改完 `.md` 保存会自动刷新，不用重启。

### 发布

```bash
git add .
git commit -m "post: 新增文章"
git push
```

就这样。剩下的交给 Actions。

### 只改样式不改内容

- 站点级（标题、网址、每页篇数、永久链接）：`_config.yml`
- 主题级（菜单、侧边栏卡片、配色、代码块风格、评论）：`_config.butterfly.yml`
- 换配色：改 `_config.butterfly.yml` 里 `theme_color.main` 那一段，或直接搜 `#3b82f6` 替换
- 换页头大图：替换 `source/img/banner.svg` 即可（也可以用 jpg/png，记得同步改配置里的路径）

---

## 四、可选：开启评论

用的是 **Giscus**（基于 GitHub Discussions，免费、无需服务器）。

1. 仓库 **Settings → General → Features** 勾选 **Discussions**
2. 打开 https://giscus.app，填入仓库名，选 Discussion 分类（建议 Announcements）
3. 页面会生成 `data-repo-id` 和 `data-category-id`，填到 `_config.butterfly.yml`：

```yaml
comments:
  use: giscus        # ← 原来是空的，改成 giscus

giscus:
  repo: YOURNAME/YOURNAME.github.io
  repo_id: R_xxxxxxxx        # giscus.app 给的
  category_id: DIC_xxxxxxx   # giscus.app 给的
```

4. push 一次即可生效

---

## 五、可选：自定义域名

1. 域名商处加一条 CNAME 记录指向 `YOURNAME.github.io`
2. 仓库 Settings → Pages → Custom domain 填入域名
3. 把 `_config.yml` 的 `url` 改成 `https://你的域名`
4. 在 `source/` 下新建一个名为 `CNAME` 的文件（无扩展名），内容只写一行域名

---

## 六、目录速查

```text
hexo-blog/
├── source/
│   ├── _posts/               所有文章
│   ├── about/                关于页
│   ├── archives/             归档页
│   ├── categories/           分类页
│   ├── tags/                 标签页
│   └── img/                  图片（banner / cover / avatar / favicon，都是 SVG）
├── scaffolds/post.md         新建文章的模板
├── themes/butterfly/         主题（已提交进仓库，CI 无需额外拉取）
├── _config.yml               站点配置
├── _config.butterfly.yml     主题配置
├── .github/workflows/deploy.yml   自动构建发布
└── package.json              依赖清单
```

---

## 七、出问题了怎么办

| 现象 | 原因与处理 |
| --- | --- |
| Actions 里 `Get Pages site failed` | 没在 Settings → Pages 里把 Source 选成 `GitHub Actions` |
| 页面 404 | 仓库名与 `url` 配置不一致；或 CI 还在跑，看 Actions 是否绿了 |
| 样式全丢、图片不显示 | `url` 写错导致资源路径算错，改对再 push |
| 本地 `npx hexo server` 报错 | 先 `npm install` 装依赖；版本不对就删 `node_modules` 和 `package-lock.json` 重装 |
| 中文标题 URL 很长 | 正常现象（会被编码）。想改短可装 `hexo-abbrlink`，或在文章 front-matter 里加 `permalink: /posts/自定义英文/` |
| 想把仓库改名 | 改名后记得同步改 `_config.yml` 的 `url` |

---

## 八、已验证过的环境

- Node.js 22.22.2 / npm 10.9.7
- Hexo 8.x + Butterfly 主题
- Windows / macOS / Linux 均可，CI 跑在 Ubuntu 20 核 Node 环境

需要重新装依赖：`npm install`；清理构建缓存：`npm run clean`。
