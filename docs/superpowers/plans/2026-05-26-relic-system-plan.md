# 遗物+地图系统 实施计划

**目标**: 实现杀戮尖塔式遗物系统 + 3层塔地图

**依赖链**:
```
relic_data.dart → relic_hooks.dart → game_state.dart → combat_engine.dart
                                                          ↓
map_data.dart (独立) → map_screen.dart            combat_screen.dart ← relic_bar.dart + reward_screen.dart
                                                                       ↑
shop_screen.dart ← → main.dart
```

**任务清单**:

- [ ] Task 1: `relic_data.dart` — 遗物数据模型 + 104遗物库
- [ ] Task 2: `relic_hooks.dart` — 钩子系统
- [ ] Task 3: `game_state.dart` — 扩展 +relics/gold/floor/map
- [ ] Task 4: `combat_engine.dart` — 注入8个钩子调用
- [ ] Task 5: `relic_bar.dart` — 战斗顶部遗物图标栏
- [ ] Task 6: `reward_screen.dart` — 战斗奖励3选1弹窗
- [ ] Task 7: `map_data.dart` — 地图节点生成算法
- [ ] Task 8: `map_screen.dart` — 地图路线选择界面
- [ ] Task 9: `shop_screen.dart` — 商店界面
- [ ] Task 10: `combat_screen.dart` — 集成RelicBar+奖励弹窗
- [ ] Task 11: `pubspec.yaml` — 注册scp_red资源
- [ ] Task 12: `main.dart` — 入口改为MapScreen
- [ ] Task 13: 编译验证
- [ ] Task 14: 更新DEVELOPMENT.md
