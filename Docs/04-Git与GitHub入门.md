# Git 与 GitHub 入门（写给第一次用的人）

> 你现在的仓库：`F:\Projects\Mini1999`（本地） ↔ https://github.com/Glacierchuan/mini-1999 （云端）
> 目标：看完这页，你能独立完成"改代码 → 存档 → 推上 GitHub → 出问题能回滚"。

---

## 1. 一句话理解

| 东西 | 类比 | 作用 |
|---|---|---|
| **Git** | 游戏里的「存档 + 时间机器」 | 记录每次改动，随时回到任意一次存档 |
| **GitHub** | 云存档 + 作品展示柜 | 备份、到处能看、HR 点开就能看代码和 README |

Git 装在**你自己电脑**上，不需要网；GitHub 是**网站**，需要网。二者靠 `push` / `pull` 同步。

---

## 2. 四个区域（Git 的全部秘密在这张图里）

```text
 你正在编辑的文件            git add             git commit              git push
┌──────────────┐      ┌──────────────┐      ┌──────────────┐      ┌──────────────┐
│   工作区      │ ───▶ │   暂存区      │ ───▶ │  本地仓库     │ ───▶ │  远端 origin  │
│ (Working Dir) │      │  (Staging)   │      │  (.git 里)    │      │  (GitHub)     │
└──────────────┘      └──────────────┘      └──────────────┘      └──────────────┘
   改了但没登记            "这次要存这些"         "存档，写一句备注"        "上传到云端"
```

- **工作区**：你打开的 `F:\Projects\Mini1999` 文件夹，随便改。
- **暂存区**：一个"待提交清单"。`git add` 就是往清单里放东西。
- **本地仓库**：`.git` 文件夹，存着所有历史版本。**删了 .git 就等于删了全部历史**。
- **远端（origin）**：GitHub 上那一份。`git push` 上传，`git pull` 下载。

> 关键点：`commit` 是本地操作（不联网也能存），`push` 才是上传。所以"我 commit 了但 GitHub 上没有"是正常的——忘了 push。

---

## 3. 你这台机器上刚刚发生了什么（按时间顺序）

```text
0d23355  day0: 推送 GitHub，补 devlog 与仓库链接
e534369  docs: 记录 GitHub 网络受阻情况与代理推送步骤
246fbba  docs: 记录 Day 0 环境搭建完成情况
3113bbe  day0: Unity 2022.3 2D 工程 + Battle 场景骨架
bbf66b0  day0: 一键建工程脚本
07a092f  day0: 集成 DOTween 1.3.045
5ae070b  day0: 固定 Unity 2022.3.62f2
7a19886  day0: 项目骨架、设计文档、1999 拆解、Unity 目录结构
```

对应执行的命令：

```powershell
cd F:\Projects\Mini1999        # 进入项目目录（每条命令前都要先 cd）
git init -b main               # 把这个文件夹变成 Git 仓库，主分支叫 main
git config user.name  "汪页川"          # 每次存档会记录"谁存的"（只在本仓库生效）
git config user.email "wangyc2525@126.com"

git add -A                     # 把当前所有改动放进暂存区（-A = 全部）
git commit -m "day0: 项目骨架…"  # 存档，并写一句说明

# 以下是与 GitHub 相关的
gh auth login                  # 让命令行登录你的 GitHub 账号（浏览器输入设备码）
gh repo create mini-1999 --public --source=. --remote=origin --push
#   ↑ 在 GitHub 建一个空仓库 + 把本地 remote 指过去 + 立刻 push
git push origin main           # 以后每次就是这一条
```

`origin` 只是"远端地址"的**默认名字**，等于 `https://github.com/Glacierchuan/mini-1999.git`。

---

## 4. 每天你只需要这 5 条命令

```powershell
cd F:\Projects\Mini1999     # ① 进目录
git status                  # ② 看现在有哪些改动（最常用，随时可以敲）
git add -A                  # ③ 全部加入暂存区
git commit -m "day1: 搭好战斗场景"   # ④ 存档
git push                    # ⑤ 上传到 GitHub
```

就这五条。**每天至少一次**，commit 信息写"dayN: 做了什么"，坚持 21 天就是一条漂亮的活动记录。

### `git status` 怎么读

```text
On branch main
Your branch is up to date with 'origin/main'.

Changes not staged for commit:        ← 改了但没 add
        modified:   Assets/Scripts/Battle/TurnManager.cs

Untracked files:                      ← 新文件，Git 还不认识
        Assets/Scripts/Battle/DeckManager.cs
```

- 红的/`not staged`：改了没 add
- 绿的/`to be committed`：add 了没 commit
- `nothing to commit, working tree clean`：干净，可以 push 或休息

### 查看历史

```powershell
git log --oneline --graph     # 一行一个 commit，带分支线
git show 3113bbe              # 看某次 commit 具体改了什么
git diff                      # 看"还没 add"的改动内容
git diff --staged             # 看"已 add 待 commit"的改动内容
```

---

## 5. 撤销：写错了怎么办

按危险程度从低到高：

| 场景 | 命令 | 说明 |
|---|---|---|
| 改坏了某个文件，想恢复到上次 commit | `git restore 文件名` | 只影响这一个文件，**未提交的修改会丢** |
| add 错了，想撤出暂存区 | `git restore --staged 文件名` | 改动还在，只是不在清单里了 |
| commit 信息写错 / 漏了文件 | `git commit --amend -m "新信息"` | 改写**最后一次** commit（还没 push 时安全） |
| 想回到某次 commit 的状态 | `git reset --hard 3113bbe` | ⚠️ 之后的所有改动都会消失，慎用 |
| 已经 push 了想撤回 | 别硬来，先问，或 `git revert <hash>` | 生成一个"反向 commit"，历史保留 |

> 记住一句话：**没 commit 的东西 Git 救不了你；commit 过的东西几乎都能救回来。**
> 所以"先 commit 再说"是个好习惯。

---

## 6. 分支：现在可以先不用

- 单人做 Demo，**一直在 `main` 上提交完全够用**。
- 分支的用途：同时做两个功能互不干扰、或者想试一个可能失败的想法。

等你想试的时候：

```powershell
git switch -c feature/behaviour-tree   # 从当前状态开一个新分支
# ...写代码、commit...
git switch main                        # 切回 main
git merge feature/behaviour-tree       # 把分支合并进来
git branch -d feature/behaviour-tree   # 删掉分支
```

---

## 7. Unity 项目用 Git 的 4 个坑

1. **`.meta` 文件必须提交**。Unity 靠 `.meta` 里的 GUID 认资源，丢了就变成"missing reference"。
   - 好消息：`.gitignore` 只忽略 `Library/`、`Temp/`、`Logs/`、`UserSettings/`，`.meta` 会正常提交。
2. **不要提交 `Library/`**。它有几 GB，是 Unity 自己生成的缓存，删了会重建。
3. **场景/预制体是文本 YAML，能看 diff**，但也容易冲突。单人开发基本不会遇到；遇到冲突时优先用 Unity 里重做，不要手改 YAML。
4. **大二进制资源**（音频、PSD、spine）谨慎提交。本项目目前只有 DOTween 的 DLL 和几张 png，没问题。

### 新增文件的标准流程

```powershell
# 在 Unity 里新建了脚本/场景/图片之后
git status                  # 确认新文件出现在 Untracked 里（包括 .meta）
git add -A
git commit -m "day2: 加手牌 UI"
git push
```

---

## 8. GitHub 网页上能干什么

打开 https://github.com/Glacierchuan/mini-1999 ：

| 区域 | 作用 | 对求职的价值 |
|---|---|---|
| **Code** | 看文件、看每次 commit 改了什么 | 面试官会点这里看你的代码结构 |
| **README** | 仓库首页自动显示 | 你的"作品介绍页"，GIF、架构图、性能数据都放这 |
| **Commits** | 提交历史 | 能看出你是"21 天持续做"还是"最后一天上传" |
| **Releases** | 挂打包好的 exe/zip | Day 14 把 Windows build 传上来，HR 点开就能玩 |
| **Issues** | 记 bug / TODO | 加分项：能看出你有工程习惯 |
| **Insights → Pulse** | 活跃度 | 顺带证明不是买的代码 |

> 公开仓库 = 任何人可看。**别把密码、token、付费素材传上去**。本项目目前是 Public。

---

## 9. 出错了先看这里

| 报错 | 原因 | 解决 |
|---|---|---|
| `not a git repository` | 不在项目目录 | `cd F:\Projects\Mini1999` |
| `nothing to commit, working tree clean` | 没有新改动 | 正常，直接 `git push` |
| `rejected ... fetch first` | 远端有你本地没有的提交 | `git pull --rebase` 再 `git push` |
| `Authentication failed` | GitHub 登录过期 | `gh auth login` 重新授权 |
| `error: pathspec ... did not match` | 文件名写错/已被删 | 用 `git status` 复制准确路径 |
| 中文 commit 信息乱码 | 终端编码 | 已设 `i18n.commitEncoding utf-8`；用 Windows Terminal 更稳 |
| push 很慢/超时 | 网络 | 开代理，或 `git config --global http.proxy http://127.0.0.1:7890` |

---

## 10. 一页速查

```powershell
# 每天
cd F:\Projects\Mini1999
git status
git add -A
git commit -m "dayN: xxx"
git push

# 看
git log --oneline --graph
git show <hash>
git diff

# 救
git restore <file>              # 丢弃未提交修改
git restore --staged <file>     # 撤出暂存区
git commit --amend -m "..."     # 改最后一次 commit

# 分支（需要时）
git switch -c feature/xxx
git switch main
git merge feature/xxx
```
