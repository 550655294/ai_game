# 🃏 塔之试炼 — 开发进度

> 卡牌肉鸽游戏 · 类杀戮尖塔 · Flutter + Flame 引擎

---

## 📋 项目概述

- **技术栈**: Flutter 3.41 (Dart 3.11) + Flame 1.37
- **目标平台**: Windows PC
- **开发方式**: 全 AI 辅助开发
- **状态**: Demo 阶段 —— 单场战斗可玩

---

## 🏗️ 架构分层

```
┌─────────────────────────────────────────────┐
│  Flutter Widget 层                           │
│  ├── 手牌区 (CardWidget)                     │
│  ├── 玩家状态栏 (PlayerInfo)                  │
│  ├── 战斗日志                                 │
│  └── 结束回合按钮 / 游戏结算                   │
├─────────────────────────────────────────────┤
│  Flame 游戏引擎层                             │
│  ├── 敌人渲染 (EnemyComponent)                │
│  ├── 玩家渲染 (PlayerComponent)               │
│  ├── 受击抖动动画                              │
│  ├── 浮动伤害数字 (FloatingText)               │
│  └── 死亡淡出动画                              │
├─────────────────────────────────────────────┤
│  纯 Dart 逻辑层                               │
│  ├── 战斗引擎 (CombatEngine) — 纯函数          │
│  ├── 数据模型 (CardData / EnemyData / GameState)│
│  └── 卡牌库 / 敌人库                           │
└─────────────────────────────────────────────┘
```

---

## 📁 当前文件结构

```
lib/
├── main.dart                          # 应用入口
├── models/
│   ├── card_data.dart                 # 卡牌模型 + 卡牌库 (40张牌/4流派)
│   ├── enemy_data.dart                # 敌人模型 + 意图系统 + 敌人库
│   └── game_state.dart                # 游戏统一状态
├── logic/
│   └── combat_engine.dart             # 战斗引擎 (纯函数)
├── game/
│   ├── tower_game.dart                # Flame 游戏主类 + 战场背景
│   ├── game_art.dart                  # 程序化素材绘制 (Card/BG)
│   └── components/
│       ├── enemy_component.dart        # 敌人 Flame 组件 (精灵表+受击动画)
│       ├── player_component.dart       # 企鹅玩家 Flame 组件 (Idle/Shield/Hit/Attack/Death)
│       └── floating_text.dart          # 浮动伤害数字
├── screens/
│   └── combat_screen.dart             # 战斗主界面 (Widget + Flame 混合)
└── widgets/
    ├── card_widget.dart                # 卡牌渲染 (CustomPaint + GameArt)
    └── player_info.dart                # 玩家状态栏
```

---

## ✅ 已实现功能

### Phase 1 — 核心战斗 Demo
| 功能 | 状态 |
|------|------|
| 回合制战斗循环 | ✅ |
| 能量系统 (3/回合) | ✅ |
| 抽牌/弃牌堆/手牌 | ✅ |
| 自动洗牌 (弃牌→抽牌堆) | ✅ |
| 格挡机制 (先扣格挡再扣HP) | ✅ |
| 多重打击 | ✅ |
| 敌人意图预测 | ✅ |
| 敌人行动模式循环 | ✅ |
| 胜负判定 + 结算弹窗 | ✅ |

### 卡牌池 (40张，4流派)
| 流派 | 核心机制 | 卡牌 |
|------|----------|------|
| 🔥 灼烧 | 灼烧层数 + 翻倍 | 引燃(2灼烧) / 烈焰风暴(5灼烧,AOE) / 炼狱(翻倍) |
| 💔 易伤 | 增伤收割 | 弱点暴露(3易伤) / 致命一击(18伤1易伤) / 暗杀(18伤1易伤) |
| 💪 力量 | 力量 + 连射 | 专注怒火(1力量) / 战斗怒吼(2力量抽1) / 极限突破(翻倍) |
| 🛡️ 防御 | 坚毅格挡 | 闪避(4格挡) / 壁垒(12格挡保留) / 防爆盾(武器,每回合格挡) |

初始牌组: 打击×3 / 防御×2 / 重击×1 / 盾击×1 / 双重打击×1 (共8张)

### 敌人 (2种)
| 敌人 | HP | 行动模式 |
|------|-----|----------|
| 史莱姆 | 24 | 攻击7→攻击7→防御5 (循环) |
| 史莱姆王 | 52 | 攻击15→攻击8→防御12 (循环) |

### 动画 & 视觉效果
| 效果 | 状态 |
|------|------|
| 敌人受击抖动 | ✅ |
| 浮动伤害数字 | ✅ (飘起 + 淡出) |
| 敌人死亡淡出 | ✅ |
| 敌人精灵动画 | ✅ (SpriteAnimation + Ticker) |
| 企鹅玩家精灵动画 | ✅ (10精灵表: Idle/Shield/Attack/Defend/Hit/Death) |
| 程序化卡牌皮肤 | ✅ (横幅/费用球/剑盾图标/阴影) |
| 程序化战场背景 | ✅ (渐变 + 地面纹理) |

---

## 🔜 下一步计划 (Phase 2)

1. **地图系统**
   - 随机分支路线生成
   - 地图节点 (战斗/事件/商店/篝火/Boss)
   - 地图 UI 界面

2. **扩展卡牌池**
   - 增加至 15+ 张卡牌
   - 稀有度系统 (基础/普通/稀有)
   - 卡牌奖励选择 (战斗结束后3选1)

3. **状态效果系统** ✅ 已实现
   - 力量/虚弱/易伤/灼烧/眩晕等 Buff/Debuff
   - 效果结算时序 ✅

4. **遗物系统**
   - 被动触发效果
   - 战斗/事件获取

---

## 🐛 已知问题

- 当前只有一个固定战斗场景，无地图选择
- 玩家初始牌组固定，无卡牌获取/删除机制
- 无局外成长/解锁系统

---

## 🎨 素材方案

~~采用**程序化绘制**（Canvas 代码画图）~~ → **已切换为 PNG 精灵表**

- **企鹅 (主角)**: 19 个精灵表 (128×128px, 12fps), 包含待机/护盾待机/攻击1/攻击2/开盾/收盾/破盾/护盾受击/受击/死亡/跳跃/跑步等
- **敌人 (NPC)**: 11 个精灵表 (正方形帧), 包含 adventurer/guard/king/witch/fire_knight/crystal_mauler/etc.
- **卡牌**: 仍保持程序化绘制 (GameArt 横幅/费用球/剑盾图标)
- **战场背景**: 仍保持程序化绘制 (深色渐变 + 地面纹理)

## 📝 开发日志

### 2026-05-25 (v0.1.6) — 敌人攻击动画
- **敌人攻击动画**: 新增 `EnemyComponent.playAttackAnimation()` 
  - ✅ 冲锋阶段: `MoveEffect.by(-90, 60)` 0.18s ease-in（向左下冲向玩家）
  - ✅ 命中停顿: 0.08s（碰撞帧停留）
  - ✅ 退回原位: `MoveEffect.by(90, -60)` 0.14s ease-out
  - ✅ `tower_game.dart` sync() 中玩家受击时自动触发所有存活敌人的攻击动画
- **画师需求文档**: 创建 `SPRITE_SPEC_FOR_ARTIST.md`（12 个动画需求规范）

### 2026-05-25 (v0.1.5) — 企鹅主角替换 + 流派系统 + 卡面优化
- **企鹅主角替换**: 从骑士 11 精灵表 → 企鹅 19 精灵表 (128×128px 12fps)
  - ✅ 10 动画状态: 待机/护盾待机/攻击1/攻击2/开盾/收盾/破盾/护盾受击/受击/死亡
  - ✅ 护盾状态机: `_hasBlock` 自动切换 护盾待机/普通待机
  - ✅ `tower_game.dart` sync() 追踪 block 变化: 破盾/护盾受击/收盾 自动触发
  - ✅ 清理孤立的 `assets/images/knight/` 目录和 pubspec.yaml 引用
- **流派系统**: 4 流派 40 张卡牌 (灼烧/易伤/力量/防御)
  - ✅ 武器牌全部 exhaust (防止叠加)
  - ✅ 炼狱: 灼烧翻倍特殊处理
  - ✅ 力量翻倍、AOE、眩晕、保留、消耗 机制完整
- **卡面优化**: CustomPaint 重绘 (大数字属性/标签徽章/渐变横幅/纹理背景)
- **代码质量**: 修复 main.dart 硬编码绝对路径 → 相对路径; 修复静默异常捕获

### 2026-05-25 (v0.1.4) — 精灵集成完成 + Flame API 升级
- **完成精灵集成**: v0.1.3 四项待办全部完成
  - ✅ `tower_game.dart` → `_spawnEnemies()` 改为 `async`，`await comp.loadSprite()` 后才 add 组件
  - ✅ `player_component.dart` — 新建骑士火焰组件，支持 Idle/Hit/Attack/Death 四态状态机
  - ✅ `combat_screen.dart` — 无改动（之前已无 enemy_widget 导入）
  - ✅ `dart analyze lib/` — 零问题通过
- **API 适配**: 从 `SpriteAnimation.update()/getSprite()` 迁移到 `SpriteAnimationTicker` 模式
  - 添加 `import 'package:flame/sprite.dart'`
  - 使用 `animation.createTicker()` 创建 ticker
  - `Sprite.render()` 参数 `paint:` → `overridePaint:`
  - `HasGameRef` → `HasGameReference`
- **火焰组件架构**:
  - `EnemyComponent`: `PositionComponent` + 自定义 render（HP条/格挡/意图） + `SpriteAnimationTicker`
  - `PlayerComponent`: `PositionComponent` + `KnightState` 枚举状态机 + `SpriteAnimationTicker`
  - 骑士位置：战场底部居中；敌人：顶部水平排列

### 2026-05-25 (v0.1.3) — 精灵图素材集成（素材准备 + 敌人重写）
- **素材方案变更**: 从程序化绘制 → PNG 精灵表（用户提供 `骑士.zip` + `npc.zip`）
- **清理**: 删除 `game_art.dart` 中 `drawSlime()` 和 `_drawEye()` 手绘方法
- **删除**: `enemy_widget.dart`（已废弃的纯Widget版敌人）
- **重写**: `enemy_component.dart` — 从 CustomPainter 改为 Flame 精灵渲染
  - 新增 `loadSprite()` 异步方法，通过 `Flame.images.load()` 加载精灵表
  - 新增 `_drawSprite()` 渲染精灵 + HP条 + 格挡蓝圈 + 意图图标
  - 保留所有原有动画：受击抖动、死亡淡出
- **更新**: `enemy_data.dart` — `EnemyTemplate` 新增 `spriteName` 字段
  - 史莱姆 → `adventurer.png`，史莱姆王 → `fire_knight.png`
- **更新**: `pubspec.yaml` 添加 `assets/images/knight/` 和 `assets/images/enemies/` 资源声明
- **资产整理**:
  - 骑士 11 个精灵表 (128×96px/帧): idle(5帧), run(8帧), attack1(11帧), attack2(7帧), hit(3帧), death(7帧), parry(6帧), jump(5帧), fall_loop(4帧), land(2帧), start_run(1帧)
  - 敌人 11 个精灵表 (正方形帧): adventurer, guard, king, witch, fire_knight, crystal_mauler, water_priestess, wind_hashashin, ground_monk, blacksmith, beggar
  - 清理了 18 个登录/captcha 相关垃圾文件

### 2026-05-25 (v0.1.2)
- **素材方案**: 全部改用程序化绘制（Canvas），无需外部下载
- **新增**: `game_art.dart` — 统一绘制 Slime/Card/Background 的静态方法
- **更新**: 史莱姆从纯色矩形 → 渐变 blob + 眼睛 + 角(Boss) + 嘴
- **更新**: 卡牌从简单 Container → 横幅/费用球/剑盾图标/阴影/边框
- **更新**: 战场从纯色 → 深色渐变 + 地面纹理
- **修复**: EnemyComponent/CardWidget/TowerGame 接入 GameArt
- **开发流程**: 创建 `dev-progress-tracking` skill，自动读/写 DEVELOPMENT.md

### 2026-05-25 (v0.1.1)
- **重构**: 将敌人渲染从 Flutter Widget 迁移到 Flame 引擎
- **新增**: 敌人受击抖动动画
- **新增**: 浮动伤害数字效果
- **新增**: 敌人死亡淡出动画
- **架构**: 保留 Flutter Widget 处理手牌/HUD，Flame 处理战场动画，逻辑层保持不变
- **依赖**: 新增 flame 1.27

### 2026-05-25 (v0.1.0)
- 项目初始化: Flutter PC 项目创建
- 数据模型: CardData, EnemyData, GameState
- 战斗引擎: CombatEngine (纯函数)
- 基础 UI: 敌人/手牌/玩家状态/战斗日志
- Demo 可玩: 初始8张牌 vs 2种敌人
