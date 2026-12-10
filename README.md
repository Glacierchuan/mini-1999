# Mini 1999 · 2D 回合制卡牌战斗 Demo

> 独立开发的 Unity 2D 卡牌战斗 Demo，原型对标《重返未来：1999》的战斗内核：**3 人小队 + 合卡 + 激情大招**。

![status](https://img.shields.io/badge/status-Day%200-blue) ![unity](https://img.shields.io/badge/Unity-2022.3%20LTS-black) ![lang](https://img.shields.io/badge/C%23-9.0-purple) ![license](https://img.shields.io/badge/license-MIT-green)

**仓库**：[github.com/Glacierchuan/mini-1999](https://github.com/Glacierchuan/mini-1999)
**进度与交接**：[Docs/05-进度与交接.md](Docs/05-进度与交接.md)（跨对话/跨天续接用）

<!-- TODO Day 14: 换成战斗 GIF -->
![gameplay](Docs/images/gameplay.gif)

---

## 玩法（3–5 分钟一局）

- 3 名角色 vs 1 只 Boss，回合制。
- 每回合 **3 点行动点**：出牌或移动卡牌各消耗 1 点。
- 手牌中**同名同等级**的卡拖到一起可**合成**，最高 3 级，倍率 1.0 / 1.6 / 2.4。
- 打出某角色的卡 → 该角色**激情 +1**，满 5 点下回合获得「至终仪式」大招卡。
- Boss 会提前一回合**展示意图**（攻击 / 蓄力 / 回复 / 大招），需要根据意图决定这回合是输出还是垫刀。

操作：鼠标拖拽卡牌 → 点目标 → 松手；点「结束回合」进入敌方阶段。

---

## 技术架构

```text
BattleStateMachine  ← 回合流转（Init / PlayerTurn / EnemyTurn / Resolve / End）
        │
        ├── TurnManager ── ActionPointSystem
        ├── DeckManager ── HandManager ── CardEffect（策略对象）
        ├── BossBrain   ── BehaviourTree（Selector / Sequence / Condition / Action + Blackboard）
        └── EventBus ──── BattleHUD / DamagePopupPool / AudioService
Data: CardData / CharacterData / EnemyData（ScriptableObject）
Pool: ObjectPool<T> → CardView / DamagePopup / HitEffect
```

<!-- TODO Day 17: 换成 draw.io / Figma 架构图 -->
![architecture](Docs/images/architecture.png)

**为什么这么设计**

| 设计 | 解决的问题 |
|---|---|
| 状态机 + 事件总线 | 战斗逻辑不依赖 UI，表现层可替换、可单测 |
| ScriptableObject 配置 | 改数值不改代码，策划可直接调 |
| `ICardEffect` 策略 | 加卡不改出牌流程，符合开闭原则 |
| 对象池 | 卡牌/伤害数字高频创建 → 消除 GC 尖峰 |
| 行为树 | Boss 加条件不改状态转移表；意图提前 Tick，决策与执行解耦 |

---

## 性能数据（Profiler）

| 指标 | 优化前 | 优化后 | 手段 |
|---|---|---|---|
| GC Alloc / 帧 | TODO | TODO | 对象池、消除 `foreach` 装箱、缓存 `GetComponent` |
| Draw Call | TODO | TODO | Sprite Atlas、拆分 Canvas、关闭 Raycast Target |
| 平均帧时间（核显） | TODO | TODO | 减少 Overdraw、关闭 LayoutGroup 每帧重建 |
| 稳定帧率 | TODO | **60 fps** | 1920×1080 |

> TODO Day 12–13 填真实数据，截图放 `Docs/images/profiler-before.png` / `profiler-after.png`。

---

## 难点与解决

<!-- TODO Day 17 填 2 条，格式：现象 → 定位 → 方案 → 数据 -->
1. **合卡后的手牌状态错乱**：……
2. **UGUI 手牌区每帧重建**：……

---

## 运行方式

- 直接玩：下载 `Build/Mini1999_Windows.zip` 解压运行 `Mini1999.exe`（TODO Day 14）
- 视频演示：TODO 60 秒
- 源码：Unity 2022.3.62f2，`2D (Core)` 模板，打开 `Assets/Scenes/Battle.unity` 按 Play

---

## 目录结构

```text
Assets/
├── Scenes/     Battle.unity
├── Scripts/    Core / Battle / Cards / UI / AI / Data / Utils
├── Prefabs/    CardView、DamagePopup、CharacterView、EnemyView
├── Art/        Sprites / UI / Fonts
├── Audio/      SFX
└── Settings/   Sprite Atlas、质量设置
Docs/           设计文档、竞品拆解、devlog、性能截图
Tools/          编辑器/合并脚本
```

---

## 后续计划

- [ ] Day 7 v0.1：完整回合循环
- [ ] Day 14 MVP：6 卡 / 3 角色 / Boss / 行为树 / 性能数据
- [ ] Day 21：Shader、编辑器工具、终版 README + 视频

---

## 素材授权

- 美术占位：Kenney（CC0）、Unity 内置 UI
- 字体：思源黑体 / 阿里巴巴普惠体（可商用）
- 音效：TODO（注明来源与 license）
