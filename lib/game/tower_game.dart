import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart' hide Image;
import '../models/game_state.dart';

import 'ui_assets.dart';
import 'components/enemy_component.dart';
import 'components/floating_text.dart';
import 'components/player_component.dart';

/// Flame 游戏主类 —— 管理战场渲染和动画
class TowerGame extends FlameGame {
  GameState gameState;
  final Map<String, EnemyComponent> _enemyMap = {};
  late final BackgroundComponent _bg;
  late final PlayerComponent _player;
  bool _initialized = false;
  int _previousPlayerBlock = 0;

  TowerGame({required this.gameState});

  @override
  Future<void> onLoad() async {
    debugPrint('TowerGame.onLoad() started');
    _bg = BackgroundComponent();
    add(_bg);

    // 添加企鹅玩家
    _player = PlayerComponent();
    add(_player);

    // 异步加载敌人精灵
    await _spawnEnemies();

    _initialized = true;
    debugPrint('TowerGame.onLoad() complete, calling _layoutComponents');
    // 立即执行一次布局
    _layoutComponents();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _layoutComponents();
  }

  void _layoutComponents() {
    if (!_initialized || size.x <= 0 || size.y <= 0) {
      debugPrint('_layoutComponents skipped: _initialized=$_initialized size=${size.x}x${size.y}');
      return;
    }

    debugPrint('_layoutComponents: canvas=${size.x}x${size.y}');

    // 企鹅玩家（左下）
    _player.position = Vector2(50, size.y - 270);
    debugPrint('Player pos: ${_player.position}, size: ${_player.size}');

    // 敌人（右上，单个敌人）
    final enemies = gameState.enemies;
    for (int i = 0; i < enemies.length; i++) {
      final key = enemies[i].template.id + i.toString();
      final comp = _enemyMap[key];
      if (comp != null) {
        comp.position = Vector2(size.x - 310, 50);
        debugPrint('Enemy[$key] pos: ${comp.position}, size: ${comp.size}');
      }
    }
  }

  Future<void> _spawnEnemies() async {
    _enemyMap.clear();
    for (int i = 0; i < gameState.enemies.length; i++) {
      final enemy = gameState.enemies[i];
      final comp = EnemyComponent(enemy: enemy);
      // 先加载精灵再添加
      await comp.loadSprite(enemy.template.spriteName);
      add(comp);
      _enemyMap[enemy.template.id + i.toString()] = comp;
    }
  }

  void sync(GameState newState) {
    final previousHpByKey = <String, int>{};
    for (final entry in _enemyMap.entries) {
      previousHpByKey[entry.key] = entry.value.lastKnownHp;
    }

    for (int i = 0; i < newState.enemies.length; i++) {
      final key = newState.enemies[i].template.id + i.toString();
      final comp = _enemyMap[key];
      if (comp != null) {
        final oldHp = previousHpByKey[key] ?? newState.enemies[i].maxHp;
        final newEnemy = newState.enemies[i];

        // 检测死亡
        if (!comp.enemy.isDead && newEnemy.isDead) {
          comp.playDeathAnimation();
        }
        comp.refresh(newEnemy);

        if (newEnemy.currentHp < oldHp) {
          final dmg = oldHp - newEnemy.currentHp;
          comp.playHitAnimation();
          _spawnDamageNumber(comp.position.clone()..x += comp.size.x / 2, dmg);
        }
      }
    }

    // ══ 玩家受击：根据护盾状态播放不同动画 ══
    final prevBlock = _previousPlayerBlock;
    final currBlock = newState.playerBlock;

    if (newState.playerHp < gameState.playerHp) {
      final dmg = gameState.playerHp - newState.playerHp;
      _spawnPlayerDamage(dmg);

      // 屏幕震动
      _triggerShake();

      // 触发所有存活敌人的攻击动画（冲向玩家）
      for (final comp in _enemyMap.values) {
        if (!comp.enemy.isDead) {
          comp.playAttackAnimation();
        }
      }

      if (prevBlock > 0) {
        if (currBlock == 0) {
          // 护盾被打破 → 破盾动画
          _player.playShieldBreak();
        } else {
          // 护盾吸收了部分伤害 → 护盾受击
          _player.playHit();
        }
      } else {
        // 无护盾 → 普通受击
        _player.playHit();
      }
    } else if (prevBlock > 0 && currBlock == 0 && !newState.gameOver) {
      // 回合结束，护盾自然消失 → 收盾动画
      _player.playShieldEnd();
    }

    if (newState.playerHp <= 0) {
      _player.playDeath();
    }

    // 胜利动画
    if (newState.gameOver && newState.playerWon) {
      _player.playVictory();
    }

    _previousPlayerBlock = newState.playerBlock;
    gameState = newState;
  }

  /// 外部调用：触发企鹅普通攻击动画
  void playPlayerAttack() {
    _player.playAttack();
  }

  /// 外部调用：触发企鹅重击动画
  void playPlayerHeavyAttack() {
    _player.playHeavyAttack();
  }

  /// 外部调用：触发企鹅开盾动画
  void playPlayerDefend() {
    _player.playDefend();
  }

  /// 外部调用：触发企鹅施法动画（buff/debuff技能）
  void playPlayerCast() {
    _player.playCast();
  }

  /// 外部调用：触发企鹅胜利动画
  void playPlayerVictory() {
    _player.playVictory();
  }

  void _spawnDamageNumber(Vector2 pos, int damage) {
    add(FloatingText(
      text: '-$damage',
      color: const Color(0xFFE94560),
      position: pos.clone()..y -= 10,
      fontSize: 20,
    ));
  }

  void _spawnPlayerDamage(int damage) {
    add(FloatingText(
      text: '-$damage',
      color: const Color(0xFFE94560),
      position: Vector2(size.x / 2, size.y - 100),
      fontSize: 26,
    ));
  }

  /// 屏幕震动 —— 通过背景组件高速抖动实现
  void _triggerShake() {
    _bg.add(SequenceEffect([
      MoveEffect.by(Vector2(10, 4), EffectController(duration: 0.03)),
      MoveEffect.by(Vector2(-18, -6), EffectController(duration: 0.03)),
      MoveEffect.by(Vector2(14, 6), EffectController(duration: 0.03)),
      MoveEffect.by(Vector2(-10, -4), EffectController(duration: 0.03)),
      MoveEffect.by(Vector2(6, 2), EffectController(duration: 0.03)),
      MoveEffect.by(Vector2(-2, 0), EffectController(duration: 0.03)),
    ]));
  }

  @override
  void update(double dt) {
    super.update(dt);

    children.whereType<FloatingText>().where((f) => f.shouldRemove).toList().forEach(remove);
  }
}

/// 战场背景组件（使用画师素材图片）
class BackgroundComponent extends PositionComponent {
  BackgroundComponent() : super(size: Vector2.zero(), priority: -10);

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size = size;
  }

  @override
  void render(Canvas canvas) {
    final bgImage = UiAssets.battleBg;
    if (bgImage != null) {
      canvas.drawImageRect(
        bgImage,
        Offset.zero & Size(bgImage.width.toDouble(), bgImage.height.toDouble()),
        Offset.zero & size.toSize(),
        Paint(),
      );
    } else {
      // 回退：纯色背景
      canvas.drawRect(Offset.zero & size.toSize(), Paint()..color = const Color(0xFF1A1A2E));
    }
  }
}
