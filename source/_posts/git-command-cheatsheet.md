---
title: Git 常用命令速查：那些每次都要翻文档的操作
date: 2026-12-06 21:00:00
updated: 2026-12-06 21:00:00
categories:
  - 工具
tags:
  - Git
  - 效率
description: 把日常真正会用到的 Git 命令整理成一页，含撤销场景和分支策略。
cover: /img/cover-2.svg
top_img: /img/banner.svg
---

Git 的命令有上百个，但日常反复用的就那二十来个。这篇按场景整理，忘的时候直接查。

<!-- more -->

## 首次配置

```bash
git config --global user.name "你的名字"
git config --global user.email "you@example.com"
git config --global init.defaultBranch main
git config --global core.autocrlf input   # Windows 上建议设 input，避免换行符抖动
```

检查当前配置来源（有时候被仓库级配置覆盖了，很迷惑）：

```bash
git config --show-origin --get-all user.email
```

## 日常三件套

```bash
git status -sb        # 带分支信息的简洁状态
git add -p            # 交互式挑选要提交的片段，比 git add . 安全得多
git commit -m "feat: 支持导出 CSV"
```

`git add -p` 值得单独说：它把每个改动块逐个问你 `y/n`，可以只提交其中一部分。改了两个功能想分两次提交时，这比 stash 顺手。

## 查看历史

```bash
git log --oneline --graph --decorate -20   # 图形化最近 20 条
git log -p -- path/to/file                 # 某个文件的完整变更历史
git log -L 10,20:file.py                   # 追踪某几行的演变
git blame -L 30,50 file.py                 # 谁改的这几行
git show HEAD~2:file.py                    # 看两个版本前的文件内容
```

`-L` 和 `blame -L` 是最被低估的两个参数，定位"这行奇怪的代码是什么时候进来的"非常有效。

## 撤销：按危险程度排序

### 只改了工作区，想丢弃

```bash
git restore file.py            # 丢弃未暂存的修改
git restore --staged file.py   # 从暂存区取出，改动保留
```

### 提交了但还没 push

```bash
git commit --amend             # 改最后一次提交的信息或补文件
git reset --soft HEAD~1        # 撤销提交，改动回到暂存区
git reset --mixed HEAD~1       # 撤销提交，改动回到工作区（默认）
git reset --hard HEAD~1        # 连改动一起扔掉（危险）
```

### 已经 push 了

不要 `push --force`。用反向提交，历史保留、对协作者友好：

```bash
git revert <commit>
```

如果确实需要重写已推送的历史（比如误提交了密钥），先确认没人基于它工作，再用 `--force-with-lease`：

```bash
git push --force-with-lease
```

`--force-with-lease` 比 `--force` 安全：远程有别人的新提交时会拒绝推送，不会覆盖掉。

### 误删分支 / 误 reset

```bash
git reflog                     # 所有 HEAD 移动记录，几乎能找回任何东西
git branch rescue <sha>        # 从 reflog 里的 sha 恢复分支
```

`reflog` 是最后的安全网，默认保留 90 天。

## 分支

```bash
git switch -c feat/login       # 新建并切换（新写法）
git switch main                # 切换
git branch -vv                 # 列出分支及上游跟踪关系
git branch -d feat/login       # 删除已合并的分支
git push -u origin feat/login  # 首次推送并建立跟踪
```

`git checkout` 一个命令干三件事（切分支、还原文件、游离 HEAD），容易误操作。新版把它拆成了 `switch` 和 `restore`，建议改用新命令。

## merge 还是 rebase

- **merge**：保留真实历史，产生合并提交。适合合并到主干、多人协作的分支。
- **rebase**：把自己的提交搬到目标分支最新提交之后，历史是一条直线。适合「提交前把自己的分支整理干净」。

```bash
git fetch origin
git rebase origin/main         # 把本地提交搬到最新 main 之上
```

{% note warning flat %}
**别 rebase 已经推送并被别人拉取的分支。** 会改写提交 SHA，别人再 pull 就是一场灾难。规则简单记：自己的分支随便 rebase，共享分支只 merge。
{% endnote %}

冲突处理：

```bash
git rebase --continue    # 解决冲突后继续
git rebase --abort       # 放弃，回到 rebase 之前
```

## 暂存与临时保存

```bash
git stash push -m "调试到一半"       # 存起来
git stash list                       # 看列表
git stash pop                        # 恢复最近一次并删除记录
git stash apply stash@{1}            # 恢复指定记录，保留记录
git stash show -p stash@{0}          # 看内容
```

## 找东西

```bash
git log -S "function_name" --oneline    # 某段代码是什么时候加/删的
git log --grep="fix bug" --oneline      # 按提交信息搜
git grep "TODO" $(git rev-parse HEAD)   # 在某个版本里搜内容
git diff main...feat/login              # 分支分叉点之后的差异
```

注意 `..` 和 `...` 的区别：`A..B` 是 B 有而 A 没有的提交；`A...B` 是两者的分叉点之后的提交，做代码评审对比时用后者。

## 提交信息规范

不是硬性要求，但坚持一段时间后 `git log` 会变得非常可读：

```text
<type>(<scope>): <subject>

type: feat | fix | docs | style | refactor | perf | test | chore
```

```bash
git commit -m "fix(auth): 修复 token 过期后未刷新导致的 401"
git commit -m "perf(query): 列表接口改为分页查询，P95 从 1.2s 降到 180ms"
```

重点是 subject 写清楚「做了什么、为什么」，而不是「修改了代码」。

## 常用别名

```bash
git config --global alias.st "status -sb"
git config --global alias.lg "log --oneline --graph --decorate -20"
git config --global alias.last "show HEAD"
git config --global alias.undo "reset --soft HEAD~1"
```

配完之后 `git st`、`git lg` 就是日常输入了。

## 一张表收尾

| 想做什么 | 命令 |
| --- | --- |
| 看简洁状态 | `git status -sb` |
| 挑选片段提交 | `git add -p` |
| 改最后一次提交 | `git commit --amend` |
| 撤销本地提交 | `git reset --soft HEAD~1` |
| 撤销已推送提交 | `git revert <sha>` |
| 找回丢失的提交 | `git reflog` |
| 整理自己的分支 | `git rebase origin/main` |
| 临时存一下 | `git stash push -m "说明"` |
| 找代码何时引入 | `git log -S "代码片段"` |

命令本身不难，难的是知道「该用哪个」。希望这张表能少翻几次文档。
