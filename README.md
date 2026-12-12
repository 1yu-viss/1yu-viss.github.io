# 码上笔记 · Hexo 技术博客

**线上地址：https://1yu-viss.github.io** ｜ 仓库：https://github.com/1yu-viss/1yu-viss.github.io

一个已经搭好的 Hexo 8 + Butterfly 静态博客，托管在 GitHub Pages。
**你只需要 push，构建和发布由 GitHub Actions 自动完成。**

- 首次部署已经跑通（`Deploy Blog` 成功，Hexo 8.1.2 + Butterfly 5.7.3）
- 若某次 push 后 Actions 里多出一条 **`pages build and deployment` 的红叉**，那是 GitHub 的旧版分支构建在跑，无害；到 Settings → Pages 确认 Source 是 **`GitHub Actions`** 即可让它彻底消失
- 仓库里还留着脚手架自带的 `.github/dependabot.yml`，会每天检查依赖并提 PR。嫌吵就删掉这个文件

---

## 一、已预填好的信息 / 还需要你改的

### ✅ 已经填好了：GitHub 用户名 `1yu-viss`

| 位置 | 当前值 |
| --- | --- |
| `_config.yml` → `url` | `https://1yu-viss.github.io` |
| `_config.butterfly.yml` → 社交图标 | `https://github.com/1yu-viss` |
| `_config.butterfly.yml` → 侧边栏 Follow 按钮 | `https://github.com/1yu-viss` |
| `source/about/index.md` | 关于页的 GitHub 链接 |

**前提**：GitHub 仓库名必须叫 `1yu-viss.github.io`。如果你用了别的仓库名（比如 `blog`），把 `_config.yml` 改成 `https://1yu-viss.github.io/blog`，否则样式和图片会全部加载失败。

### ⚠️ 建议你改的 3 处

```yaml
# _config.yml
author: 博主            # 改成你的名字或 ID，会显示在页脚和文章版权里
title: 码上笔记         # 站点标题，想换就换
subtitle: '在代码与漏洞之间，记一点想法'
```

```yaml
# _config.butterfly.yml —— 邮箱
fab fa-envelope: mailto:you@example.com || Email || '#4a7dbe'
```

`source/about/index.md` 最后也有一行 `邮箱：you@example.com`，顺手一起改。

> 改完可以用这个命令确认没有漏掉的联系方式：
> ```bash
> grep -rn "you@example.com" . --include="*.yml" --include="*.md"
> ```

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
git remote add origin https://github.com/1yu-viss/1yu-viss.github.io.git

git branch -M main
git push -u origin main
```

推送时会要求认证。**GitHub 从 2021 年起不再接受账号密码**，用下面任一种：

| 方式 | 做法 |
| --- | --- |
| **Personal Access Token（推荐）** | GitHub → Settings → Developer settings → Personal access tokens → Tokens (classic) → Generate new token，勾选 `repo` 权限。推送时用户名填 GitHub 用户名，**密码栏粘贴 token** |
| SSH key | `ssh-keygen -t ed25519 -C "邮箱"` 生成后，把 `~/.ssh/id_ed25519.pub` 内容加到 GitHub → Settings → SSH and GPG keys，然后把远端地址换成 `git@github.com:1yu-viss/1yu-viss.github.io.git` |
| Git Credential Manager | Windows 装了 Git 通常自带，首次推送会弹浏览器登录，登录一次以后都不用再输 |

token 建议用 `git config --global credential.helper manager` 让它记住，别每推一次都贴一遍。

### 3. 打开 Pages

推送完马上去仓库：**Settings → Pages → Build and deployment → Source 选 `GitHub Actions`**。

（**这一步必须做**，否则 Actions 会报 `Get Pages site failed`。）

### 4. 等它跑完

仓库顶部 **Actions** 标签页能看到 `Deploy Blog` 在跑，绿了就说明发布成功。
首次大约 2 分钟，之后每次 push 都会自动重新构建。

地址：`https://1yu-viss.github.io`（DNS 生效偶尔要等几十秒到几分钟）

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

改完文章后有**三种方式**，任选一种：

**① 双击（最省事，不用碰命令行）**

在资源管理器里双击项目根目录的 `publish.cmd`。它会提交、推送，窗口停住让你看结果，按任意键关闭。提交说明自动用 `update: 日期 时间`。

**② 命令行，带自己的提交说明**

```bash
.\publish.cmd "post: 新增文章"
```

它做三件事：`git add -A` → 提交 → 推送（推送内部调用 `push.cmd`，直连失败会自动切代理重试）。

**③ 在 HexoHub 里点按钮**

先点 **生成**，再点 **推送**（等价于 `hexo generate` + `git push`）。

> ⚠️ 别点「**部署**」和「**一键发布**」：它们调用 `hexo deploy`，需要 `hexo-deployer-git`，本项目刻意没装（发布走 Actions）。点了会报 `Deployer not found`，无害但没用。

如果你习惯自己 commit，也可以只推：

```bash
.\push.cmd
```

等价于手动执行：

```bash
git add -A
git commit -m "post: 新增文章"
git push
```

就这样。剩下的交给 Actions。

> **改文件 ≠ 提交。** 直接 `git push` 只会推已有的 commit，工作区里的改动不会上网 —— 这就是 `push.cmd` 会提示 `Everything up-to-date` 的原因，那种情况要用 `publish.cmd`。

> GitHub 这一段链路会间歇性抽风：直连可能被拦（超时），走代理可能被中途掐断（`unexpected eof while reading`）。两种都是瞬时的，所以别急着改配置，重试往往就好了 —— `push.cmd` 干的就是这件事。

### 用 HexoHub 这类图形工具写作（可选）

如果装了 HexoHub / 其他 Hexo 桌面客户端，在软件里把项目目录选成：

```
C:\Users\36331\WorkBuddy\办公\hexo-blog
```

**安装**：双击下载好的 `HexoHub-Electron-Windows-Setup-4.0.0.exe`。安装包未签名，Windows 会弹「SmartScreen 已阻止」→ 点**更多信息** → **仍要运行**。

**界面上哪些按钮能用**：

| 按钮 | 实际做什么 | 状态 |
| --- | --- | --- |
| 新建文章 / 编辑 / 拖入图片 | 生成 md、实时预览、图片进资源文件夹 | ✅ 可用 |
| 启动服务 | 等价 `hexo server`（4000 端口） | ✅ 可用 |
| 生成 | 等价 `hexo generate` | ✅ 可用 |
| 推送 | 等价 `git push` | ✅ 可用（已修好代理挡路问题） |
| **部署 / 一键发布** | 走 `hexo deploy`，需要 `hexo-deployer-git` | ❌ 会报 `Deployer not found` |
| Hexo 配置 | 图形化改 `_config.yml` | ⚠️ 会重写整个文件，尽量别用 |

下面几件事已经为本项目改好了，用工具时不用再操心：

**1. 中文标题可以直接当文件名。** 以前中文文件名会生成 `/%E4%BD%BF%E7%94%A8...` 这种百分号 URL，现在 `scripts/slug-zh.js` 会在生成时自动转拼音：

| 你新建的文章文件名 | 实际 URL |
| --- | --- |
| `使用 HexoHub 搭建博客.md` | `/posts/shi-yong-hexohub-da-jian-bo-ke/` |
| `git-command-cheatsheet.md` | `/posts/git-command-cheatsheet/`（英文原名不动） |

页面上显示的标题仍是中文（front-matter 里的 `title`），只有地址变了。

**2. 图片拖进编辑框就能用。** `post_asset_folder` 和 `marked.postAsset` 都开着，图片会复制到同名资源文件夹，两种写法都能正确输出路径：

```markdown
![](demo.png)                → /posts/<slug>/demo.png
{% asset_img demo.png %}     → /posts/<slug>/demo.png
```

**3. 别用它界面上的「生成并推送 / 部署」按钮。** 那个按钮要求项目安装 `hexo-deployer-git`，本项目**故意没装**——发布走 GitHub Actions，装了两条发布链路会打架（最坏情况是把 `public/` 推到 `main` 覆盖掉源码）。写完按上面的「发布」那三步 `git push` 就行。

**4. 它的「配置管理」页少碰。** 图形化保存会重写 `_config.yml`，可能丢掉注释和 `marked` 段。真要改，先 `git commit`，改完 `git diff _config.yml` 对一眼，不对就 `git checkout -- _config.yml` 还原。

> 工具执行 `hexo` 命令依赖本地的 `node_modules`（已经装好），npm 源已在 `.npmrc` 指向淘宝镜像，它内部触发安装时不会卡。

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
  repo: 1yu-viss/1yu-viss.github.io
  repo_id: R_xxxxxxxx        # giscus.app 给的
  category_id: DIC_xxxxxxx   # giscus.app 给的
```

4. push 一次即可生效

---

## 五、可选：自定义域名

1. 域名商处加一条 CNAME 记录指向 `1yu-viss.github.io`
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
├── scripts/slug-zh.js        中文文件名 → 拼音 URL（生成时自动执行）
├── push.cmd                  一键推送（直连失败自动切代理重试）
├── publish.cmd               一键发布（提交 + 推送）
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
| **`git push` 卡住 / `Failed to connect to github.com:443`** | 直连被拦。用 `.\push.cmd` 会自动切到本机代理 `127.0.0.1:7897`（Clash Verge）重试。代理软件改了端口就改 `push.cmd` 里 `VIA_PROXY` 那一行 |
| **`TLS connect error ... unexpected eof while reading`** | 走代理时隧道被中途掐断，节点抖动。纯网络问题，重试即可；`push.cmd` 会自动换直连再试 |
| **代理开着反而全部失败，报 `over proxy 127.0.0.1`** | 全局配置里若有 `http.https://github.com.proxy`，它会**覆盖并挡住直连**。本机已删除该配置（默认直连，失败才切代理）。若再次出现：`git config --global --unset http.https://github.com.proxy` |
| **HexoHub 点「部署 / 一键发布」报 `Deployer not found`** | 这个项目发布走 Actions，没装 `hexo-deployer-git`。改用「生成」+「推送」两个按钮，或直接双击 `publish.cmd` |
| **`schannel: failed to receive handshake`** | Windows 原生 TLS 后端握手不稳定。本机已切到 `git config --global http.sslBackend openssl`（实测 5/5 成功，schannel 只有 2/3） |
| 推送时反复要用户名密码 | 用 PAT 当密码，或 `git config --global credential.helper manager` 让 GCM 记住 |
| Actions 里 `Get Pages site failed` | 没在 Settings → Pages 里把 Source 选成 `GitHub Actions` |
| 页面 404 | 仓库名与 `url` 配置不一致；或 CI 还在跑，看 Actions 是否绿了 |
| 样式全丢、图片不显示 | `url` 写错导致资源路径算错，改对再 push |
| 本地 `npx hexo server` 报错 | 先 `npm install` 装依赖；版本不对就删 `node_modules` 和 `package-lock.json` 重装 |
| 中文标题 URL 很长 | 已自动解决：`scripts/slug-zh.js` 会把中文文件名转拼音。若某篇想固定链接，在 front-matter 里加 `permalink: /posts/自定义英文/`（优先级最高） |
| 图片显示为 `/demo.png` 找不到 | `_config.yml` 里 `marked.postAsset` 必须为 `true`（本项目已设），否则资源文件夹的相对路径会算成根目录 |
| 想把仓库改名 | 改名后记得同步改 `_config.yml` 的 `url` |

---

## 八、已验证过的环境

- Node.js 22.22.2 / npm 10.9.7
- Hexo 8.x + Butterfly 主题
- Windows / macOS / Linux 均可，CI 跑在 Ubuntu 20 核 Node 环境

需要重新装依赖：`npm install`；清理构建缓存：`npm run clean`。
