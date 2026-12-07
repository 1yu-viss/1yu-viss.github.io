---
title: 文件上传功能的常见校验缺陷与修复思路
date: 2026-12-05 20:15:00
updated: 2026-12-05 20:15:00
categories:
  - 安全
tags:
  - Web安全
  - 文件上传
  - CTF
description: 从 CTF 题目里常见的绕过思路反推：一个上传接口在校验环节容易漏掉什么，以及服务端应该怎么写。
cover: /img/cover-3.svg
top_img: /img/banner.svg
---

文件上传是 Web 里最容易被写歪的功能之一。前端限制一下扩展名、后端看一眼 MIME，看起来"防住了"，实际上大多经不起推敲。这篇从攻击者的视角梳理常见缺陷，重点放在**服务端应该怎么校验**。

> 以下内容用于理解防御原理与自查自有系统，请勿用于未授权测试。

<!-- more -->

## 上传链路里哪些环节可以被绕过

一个上传请求会经过好几个环节，每个环节都可能被单独绕过：

| 环节 | 常见做法 | 为什么不可靠 |
| --- | --- | --- |
| 前端 `accept` / JS 校验 | 限制可选文件类型 | 抓包直接改，前端校验只影响体验 |
| `Content-Type` | 白名单 `image/png` 等 | 该头由客户端提供，可任意伪造 |
| 扩展名黑名单 | 禁止 `php`、`jsp` | 黑名单永远列不全（大小写、多后缀、解析差异） |
| 扩展名白名单 | 只允许 `jpg/png/gif` | 思路正确，但落地时常年被解析配置坑到 |
| 文件内容检测 | 读文件头 magic bytes | 通常只校验头部字节，图片马照样过 |
| 存储位置 | 存到 web 目录 | 可执行目录 + 可上传 = 最危险的组合 |
| 文件名 | 直接用用户提交的名字 | 路径穿越、覆盖已有文件、特殊字符 |

CTF 里的题目基本都是围绕上面某一行设计的。换句话说，**每一条"看起来做了校验"的地方，都可能只是一个可以被绕过的假设**。

## 几个典型的坑

### 1. 黑名单而非白名单

```php
// 反面示例
$ban = ['php', 'php3', 'php4', 'php5', 'phtml'];
if (in_array(pathinfo($_FILES['f']['name'], PATHINFO_EXTENSION), $ban)) {
    die('不允许的类型');
}
```

问题在于漏项。`php7`、`pht`、`.user.ini`、`.htaccess`，或者服务器配置里额外映射的扩展名，都能让这段代码形同虚设。**黑名单的思路本身就错了**，应该改成"只允许什么"。

### 2. 只取最后一个点之前/之后的段

`shell.php.jpg` 取最后一个扩展名是 `jpg`，通过；但某些老版本 Apache 会从右往左找第一个能识别的 handler，把 `.php` 当成脚本执行。这类差异是"解析器与校验器不一致"导致的，属于经典问题。

### 3. 只看 `Content-Type`

```http
POST /upload HTTP/1.1
Content-Type: multipart/form-data; boundary=xxx

--xxx
Content-Disposition: form-data; name="file"; filename="a.png"
Content-Type: image/png
```

第二行的 `Content-Type` 完全由客户端决定，改成 `image/png` 不影响文件真实内容。任何以它为唯一判据的实现都等于没有校验。

### 4. 文件名直接落地

```php
move_uploaded_file($_FILES['f']['tmp_name'], 'uploads/' . $_FILES['f']['name']);
```

`filename` 里塞 `../../` 就能写到目录外；塞一个同名文件就能覆盖别人的头像。**用户提交的文件名不应该参与路径拼接**。

### 5. 存储目录可执行

文件本身没问题，但存到了 `www/upload/` 下，而该目录允许执行脚本。这时候哪怕只是上传了一个"图片"，配合解析漏洞也可能变成代码执行。

## 服务端应该怎么写

核心原则三条：**白名单 + 重命名 + 不可执行目录**。

### 1. 服务端重新判定类型，不信任何客户端字段

```python
import imghdr  # Python 3.11 前；新版可用 Pillow

ALLOWED = {"jpeg", "png", "gif", "webp"}

def sniff_image_kind(raw: bytes) -> str | None:
    kind = imghdr.what(None, h=raw[:32])
    if kind == "jpg":
        kind = "jpeg"
    return kind if kind in ALLOWED else None
```

更稳的做法是用 Pillow 真正打开一次：

```python
from PIL import Image, UnidentifiedImageError
from io import BytesIO

def verify_image(raw: bytes):
    try:
        img = Image.open(BytesIO(raw))
        img.verify()                     # 校验结构完整性
        return Image.open(BytesIO(raw)).format.lower()
    except (UnidentifiedImageError, OSError):
        return None
```

`verify()` 能挡掉大部分"在图片尾部拼接脚本"的构造，因为那些文件通常结构不合法。

### 2. 文件名自己生成

```python
import uuid, pathlib

ext = {"jpeg": ".jpg", "png": ".png", "gif": ".gif", "webp": ".webp"}[kind]
safe_name = f"{uuid.uuid4().hex}{ext}"
dest = pathlib.Path("/var/data/uploads") / safe_name
```

UUID 的好处是：不可预测、无路径分隔符、天然去重、不泄露原始文件名。原始名字只存进数据库，仅用于展示。

### 3. 存储与访问分离

- 上传目录放在 **web 根目录之外**，通过后端接口读取后返回。
- 如果一定要放 web 目录，在 `nginx` 里对这个 location 关闭脚本执行：

```nginx
location /upload/ {
    location ~* \.(php|jsp|asp|aspx|cgi|pl)$ {
        deny all;
    }
    add_header Content-Disposition "attachment";
}
```

- 单独域名或对象存储（COS / OSS / S3）+ 私有读权限，是更彻底的做法。

### 4. 其他必须有但容易被忽略的

- **大小限制**：Nginx `client_max_body_size` + 应用层再限一次，防磁盘打满。
- **图片重编码**：对图片做一次缩放/重新编码，物理上清掉附加数据（EXIF、尾部 payload）。
- **鉴权**：上传接口必须校验登录态与权限，别让匿名用户往你的存储里塞东西。
- **限速**：按用户/IP 限流，避免被当图床刷流量。

## 自查清单

上线前对着过一遍：

- [ ] 类型判定在服务端，且基于文件内容，不是 `Content-Type`
- [ ] 使用白名单，且白名单足够小
- [ ] 文件名由服务端生成，原始名不进路径
- [ ] 上传目录不可执行，或完全在 web 根之外
- [ ] 有大小与频率限制
- [ ] 图片经过重编码，清除元数据与附加内容

## 一点体会

CTF 里的上传题之所以能出，往往不是因为某个函数写错了，而是因为**校验的假设不成立**——以为客户端会老实、以为扩展名只有那几种、以为解析器和自己想的一样。

写业务代码时多问一句"这个校验是谁在做、我能绕过它吗"，比事后补 WAF 有用得多。

## 参考

- OWASP: Unrestricted File Upload
- OWASP File Upload Cheat Sheet（服务端校验的具体实现建议）
