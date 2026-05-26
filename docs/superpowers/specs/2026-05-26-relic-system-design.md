# 遗物系统 + 地图系统 设计文档

**日期**: 2026-05-26  
**项目**: 塔之试炼 (Tower Trial)  
**版本**: v0.2.0

---

## 1. 目标

基于现有 104 个 PNG 收藏品素材，实现类似《杀戮尖塔》的遗物系统 + 地图获取系统。

- 104 个遗物，4 个稀有度（白色×50 / 蓝色×30 / 金色×18 / Boss×6）
- 8 个事件钩子覆盖战斗全流程
- 3 层塔地图，路线分叉，多节点类型
- 战斗奖励/商店/事件 多渠道获取遗物
- 现有卡牌、敌人、动画系统全部保持不变

---

## 2. 架构

### 2.1 文件变更清单

| 文件 | 操作 | 说明 |
|------|------|------|
| `lib/models/relic_data.dart` | **新建** | 104个遗物数据定义 + RelicLibrary |
| `lib/logic/relic_hooks.dart` | **新建** | 钩子系统 + RelicHookSystem |
| `lib/models/game_state.dart` | **修改** | +relics、gold、floor、map |
| `lib/logic/combat_engine.dart` | **修改** | 注入8个钩子调用点 |
| `lib/screens/combat_screen.dart` | **修改** | +顶部RelicBar、+战斗奖励弹窗 |
| `lib/widgets/relic_bar.dart` | **新建** | 横排遗物图标栏组件 |
| `lib/screens/map_screen.dart` | **新建** | 地图路线选择界面 |
| `lib/models/map_data.dart` | **新建** | 地图节点生成算法 |
| `lib/screens/shop_screen.dart` | **新建** | 商店界面 |
| `lib/screens/reward_screen.dart` | **新建** | 战斗奖励3选1弹窗 |
| `lib/main.dart` | **修改** | 入口改为 MapScreen |
| `pubspec.yaml` | **修改** | 注册 scp_red 资源目录 |

---

## 3. 遗物数据模型

### 3.1 RelicData

```dart
class RelicData {
  final String id;          // 如 "relic_gold_bar"
  final String name;        // 中文名，如 "万足金条"
  final Rarity rarity;      // common / uncommon / rare / boss
  final String description; // 效果描述
  final String spritePath;  // PNG文件路径
  final RelicEffect effect; // 效果定义
}

enum Rarity { common, uncommon, rare, boss }

class RelicEffect {
  final RelicHook hook;           // 触发时机
  final RelicEffectType type;     // 效果类型
  final int value;                // 数值
  final String? extraParam;       // 额外参数（如卡牌类型过滤）
}

enum RelicHook {
  onBattleStart,    // 战斗开始
  onRoundStart,     // 回合开始(玩家)
  onRoundEnd,       // 回合结束(玩家)
  onCardPlayed,     // 打出卡牌后
  onDealDamage,     // 造成伤害后
  onTakeDamage,     // 受到伤害后
  onEnemyKilled,    // 击杀敌人
  onGainBlock,      // 获得格挡后
  onHeal,           // 受到治疗后
  onOutOfEnergy,    // 能量耗尽
}
```

### 3.2 遗物列表（部分示例）

#### Boss 遗物 (6个，强大但有代价)

| 名称 | 效果 | 代价 |
|------|------|------|
| 微型反应炉 | 每回合+2能量 | 每回合结束时失去3HP |
| 量子存储 | 手牌上限+2 | 每回合少抽1张 |
| 试制聚变供能单元 | 所有牌费用-1(最低0) | 最大HP-20 |
| 暗星燃料单元 | 力量翻倍 | 每回合只能出3张牌 |
| 绝密服务器 | 每回合额外抽3张 | 每回合能量-1 |
| 勇者之证 | 战斗开始获得10力量 | 每局只能战斗3场 |

#### 金色遗物 (18个，强力效果)

| 名称 | 触发时机 | 效果 |
|------|---------|------|
| 万足金条 | 战斗开始 | 获得5力量 |
| 非洲之心 | 回合开始 | 回复3HP |
| 名贵机械表 | 回合开始 | 额外抽1张 |
| 万金泪冠 | 击杀敌人 | 获得2力量 |
| 棘龙爪化石 | 造成伤害 | 附加2层灼烧 |
| 海洋之泪 | 治疗时 | 额外回复50% |
| 至纯源石 | 回合结束 | 获得4格挡 |
| ... | | (其余略) |

#### 蓝色遗物 (30个，中等效果)

| 名称 | 触发时机 | 效果 |
|------|---------|------|
| 军用无人机 | 回合开始 | 随机敌人3伤害 |
| 刀片服务器 | 出技能牌 | 抽1张 |
| 高速磁盘阵列 | 出攻击牌 | 获得2格挡 |
| 幸运木雕 | 能量耗尽 | 下回合+1能量 |
| ... | | (其余略) |

#### 白色遗物 (50个，数值加成)

| 名称 | 触发时机 | 效果 |
|------|---------|------|
| 动力电池组 | 战斗开始 | 获得2力量 |
| 强化碳纤维板 | 战斗开始 | 最大HP+5 |
| 摄影机 | 回合开始 | 随机敌人1层易伤 |
| 空白存储 | 出牌时 | 随机敌人2伤害 |
| ... | | (其余略) |

---

## 4. 钩子系统设计

### 4.1 RelicHookSystem

```dart
class RelicHookSystem {
  final List<RelicData> relics;
  
  void onBattleStart(GameState state);
  void onRoundStart(GameState state);
  void onRoundEnd(GameState state);
  void onCardPlayed(GameState state, CardData card);
  void onDealDamage(GameState state, int damage, EnemyInstance target);
  void onTakeDamage(GameState state, int damage);
  void onEnemyKilled(GameState state, EnemyInstance enemy);
  void onGainBlock(GameState state, int amount);
  void onHeal(GameState state, int amount);
  void onOutOfEnergy(GameState state);
}
```

每个方法遍历 `relics`，筛选 `effect.hook == 当前钩子` 的遗物，执行对应效果。

### 4.2 CombatEngine 注入点

在 `combat_engine.dart` 的以下位置调用钩子：

| 方法 | 注入钩子 |
|------|---------|
| `initGame()` | `onBattleStart` |
| `startPlayerTurn()` | `onRoundStart` |
| `endPlayerTurn()` → 回合结束前 | `onRoundEnd` |
| `playCard()` → 出牌后 | `onCardPlayed` |
| `playCard()` → 伤害计算后 | `onDealDamage` |
| `playCard()` → 玩家受伤害 | `onTakeDamage` |
| `playCard()` → 击杀判定后 | `onEnemyKilled` |
| `playCard()` → 获得格挡 | `onGainBlock` |
| `playCard()` → 治疗 | `onHeal` |
| `playCard()` → 能量耗尽检查 | `onOutOfEnergy` |

---

## 5. 地图系统

### 5.1 塔结构

```
第1层 (入门)  →  ~12节点 → Boss(史莱姆)
第2层 (进阶)  →  ~12节点 → Boss(史莱姆王)
第3层 (终极)  →  ~10节点 → Boss(强化史莱姆王)
```

### 5.2 节点类型与分布

| 节点 | 占比 | 内容 |
|------|------|------|
| 普通战斗 (M) | 40% | 1-2个普通敌人，胜利3选1遗物 |
| 精英战斗 (E) | 15% | 1个强化敌人，胜利必掉蓝色+遗物 |
| 商店 ($) | 10% | 3遗物+3卡牌，用金币购买 |
| 篝火 (^) | 10% | 回复30%HP 或 升级1张卡牌 |
| 事件 (?) | 15% | 随机事件，获得/失去遗物/HP/金币 |
| 宝箱 (☐) | 10% | 直接获得1个随机遗物 |

### 5.3 地图生成算法

- 层数×节点宽度 = 12列 × 4行
- 每列固定2-3个可选节点（分叉路线）
- 随机填充节点类型，保证精英≥2、商店≥1、篝火≥2、宝箱≥1
- 起终点固定：玩家→...→Boss

### 5.4 MapScreen UI

- 卷轴式路线图，从下到上排列
- 已走过的路高亮，可走的节点可点击，未解锁的灰色
- 点击可走节点 → 进入对应场景（战斗/商店/篝火/事件/宝箱）
- 右下角：金币数、HP、遗物数

---

## 6. 商店系统

### 6.1 ShopScreen

- 上方：3个遗物卡片（价格100/200/300对应白/蓝/金）
- 中部：3张卡牌卡片（价格50/75/100对应1/2/3费）
- 下方：离开按钮
- 购买后该格子变灰，不可重复买

### 6.2 金币系统
- 初始 100 金币
- 普通战斗 +30 金币
- 精英战斗 +50 金币
- 事件可增减金币

---

## 7. 篝火系统

- 回复30%最大HP
- 升级卡牌：从手牌/牌组中选1张升级（数值+30%）
- 升级逻辑：CardData 新增 `upgraded` 字段，`damage +=2, block +=2`

---

## 8. GameState 扩展

```dart
class GameState {
  // === 已有字段保持不变 ===
  
  // === 新增遗物系统字段 ===
  List<RelicData> relics;           // 当前拥有的遗物
  RelicHookSystem? hookSystem;      // 钩子系统引用
  int gold;                         // 金币
  int floor;                        // 当前楼层(1-3)
  int maxFloor;                     // 总楼层(3)
  
  // === 新增地图系统字段 ===
  List<MapNode> currentMap;         // 当前楼层地图
  int currentNodeIndex;             // 当前所在节点索引
  MapNodeType currentNodeType;      // 当前节点类型
  
  // === 新增升级系统字段 ===
  List<String> upgradedCardIds;     // 已升级的卡牌ID列表
}
```

---

## 9. UI 布局变更

### 9.1 战斗界面新布局

```
┌──────────────────────────────────┐
│ [遗物1][遗物2][遗物3]...[遗物N]  │ ← RelicBar (32px 高)
├──────────────────────────────────┤
│                                  │
│        Flame 战场 (flex:5)        │
│                                  │
├──────────────────────────────────┤
│  PlayerInfo (HP/格挡/能量)       │
├──────────────────────────────────┤
│  战斗日志                         │
├──────────────────────────────────┤
│  手牌区 (175px)                   │
│  [卡1][卡2][卡3]...[结束回合]     │
└──────────────────────────────────┘
```

### 9.2 RelicBar 交互
- 横排显示遗物图标 PNG (28×28)
- 稀有度边框颜色：白/蓝/金/红
- hover/点击弹出 Tooltip：遗物名称 + 效果描述
- 数量过多时显示 "...+N"

---

## 10. 实现顺序

| 阶段 | 内容 | 优先级 |
|------|------|--------|
| **P1** | GameState扩展 + RelicData + RelicLibrary | 🔴 核心 |
| **P2** | RelicHookSystem + CombatEngine注入 | 🔴 核心 |
| **P3** | RelicBar 组件 | 🔴 核心 |
| **P4** | 战斗奖励弹窗 (RewardScreen) | 🟡 重要 |
| **P5** | MapData + MapScreen | 🟡 重要 |
| **P6** | ShopScreen 商店 | 🟢 辅助 |
| **P7** | 篝火/事件系统 | 🟢 辅助 |
| **P8** | main.dart 入口改造 | 🔴 核心 |

---

## 11. 风险与注意事项

- **钩子系统要线程安全**：Flame 渲染线程与 Dart 逻辑层分离，钩子只在逻辑层触发
- **遗物叠加**：同类型遗物可重复获得，效果叠加（如2个力量遗物 = +4力量）
- **Boss遗物代价**：需要特殊逻辑检查（如"每回合只能出3张牌"）
- **地图复用**：每层重新生成，不保存旧层地图
- **向后兼容**：现有 CombatScreen 必须仍然可单独运行（用于调试）
