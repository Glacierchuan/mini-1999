# Day 0 devlog · 2026-12-10

## 做了什么

- 探明机器：i7-1165G7 / 16GB / Iris Xe（驱动 2020-11-19，**待更新**）；C 盘 13.5GB、F 盘 64GB 可用
- 建仓库目录 `F:\Projects\Mini1999`，写入 Unity 专用 `.gitignore` / `.gitattributes`
- 写设计文档（核心循环、6 卡 3 角色数值、Boss 行为树、UI 线框、架构、范围控制）
- 写竞品拆解表（1999 的 3 行动点 / 合卡 3 级 / 激情 5 点换大招 / 3+1 阵容 / 敌人意图）
- 装 Unity Hub 4.0.3 + Unity 2022.3.62f2（中国版），装到 `F:\Unity\Hub\Editor`
- 建 Unity 工程并合并进仓库：`com.unity.feature.2d` / TMP / uGUI / ide.vscode，`Default Behavior Mode = 2D`
- 生成 `Assets/Scenes/Battle.unity`：正交相机 + Canvas(1920×1080) + EventSystem + BattleRoot，已进 Build Settings
- 集成 DOTween 1.3.045（`Assets/ThirdParty/DOTween`）
- GitHub：`gh` 授权 → 建库 `mini-1999` → 推送（https://github.com/Glacierchuan/mini-1999）

## 卡在哪

- GitHub 设备码授权首次失败：`github.com:443` 超时（`api.github.com` 正常），22:40 网络恢复后一次通过
- Unity 2022.3.62f3 安装包在 CDN 上 404（发布记录有、文件未同步）→ 固定 62f2
- PowerShell 5.1 读取无 BOM 的 UTF-8 `.ps1` 会乱码 → 工具脚本统一存 UTF-8 BOM

## 明天第一件事

- Day 1：在 `Battle.unity` 里搭 3 角色占位 + 1 敌人 + 相机，能 Play 不报错

## 游戏内观察（10 条）

1. 画风很吸引人
2. 
3. 
4. 
5. 
6. 
7. 
8. 
9. 
10. 
11. 
