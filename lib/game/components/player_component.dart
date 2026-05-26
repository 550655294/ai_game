import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/flame.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/material.dart' hide Image;

/// 企鹅玩家 Flame 组件 —— 精灵表渲染 + 护盾动画系统
class PlayerComponent extends PositionComponent with HasGameReference {
  // ── 动画 Tickers ──
  SpriteAnimationTicker? _idleTicker;        // 待机
  SpriteAnimationTicker? _shieldIdleTicker;  // 护盾待机
  SpriteAnimationTicker? _attack1Ticker;     // 攻击1（普通）
  SpriteAnimationTicker? _attack2Ticker;     // 攻击2（重击）
  SpriteAnimationTicker? _shieldStartTicker; // 开盾
  SpriteAnimationTicker? _shieldEndTicker;   // 收盾
  SpriteAnimationTicker? _shieldBreakTicker; // 破盾
  SpriteAnimationTicker? _shieldHitTicker;   // 护盾受击
  SpriteAnimationTicker? _hitTicker;         // 受击（无盾）
  SpriteAnimationTicker? _deathTicker;       // 死亡
  SpriteAnimationTicker? _castTicker;        // 施法（buff/debuff 技能）
  SpriteAnimationTicker? _victoryTicker;     // 胜利

  SpriteAnimationTicker? _activeTicker;
  SpriteAnimationTicker? _nextIdle;
  bool _dead = false;
  bool _hasBlock = false;

  static const _stepTime = 0.083; // 12fps

  PlayerComponent() : super(size: Vector2(220, 220));

  @override
  Future<void> onLoad() async {
    _idleTicker        = await _loadAnimSafe('penguin/待机.png', loop: true);
    _shieldIdleTicker  = await _loadAnimSafe('penguin/护盾待机.png', loop: true, fallback: _idleTicker);
    _attack1Ticker     = await _loadAnimSafe('penguin/攻击1.png', loop: false, fallback: _idleTicker);
    _attack2Ticker     = await _loadAnimSafe('penguin/攻击2.png', loop: false, fallback: _attack1Ticker);
    _shieldStartTicker = await _loadAnimSafe('penguin/开盾.png', loop: false, fallback: _idleTicker);
    _shieldEndTicker   = await _loadAnimSafe('penguin/收盾.png', loop: false, fallback: _idleTicker);
    _shieldBreakTicker = await _loadAnimSafe('penguin/破盾.png', loop: false, fallback: _idleTicker);
    _shieldHitTicker   = await _loadAnimSafe('penguin/护盾受击.png', loop: false, fallback: _shieldIdleTicker);
    _hitTicker         = await _loadAnimSafe('penguin/受击.png', loop: false, fallback: _idleTicker);
    _deathTicker       = await _loadAnimSafe('penguin/死亡.png', loop: false, fallback: _idleTicker);
    _castTicker        = await _loadAnimSafe('penguin/施法.png', loop: false, fallback: _attack1Ticker);
    _victoryTicker     = await _loadAnimSafe('penguin/胜利.png', loop: false, fallback: _idleTicker);

    _activeTicker = _idleTicker;
  }

  Future<SpriteAnimationTicker> _loadAnim(String path, {bool loop = true}) async {
    try {
      final image = await Flame.images.load(path);
      debugPrint('Player sprite loaded: $path (${image.width}x${image.height})');
      final frameCount = (image.width / 128).floor();
      if (frameCount == 0) {
        debugPrint('ERROR: $path has 0 frames (width=${image.width})');
        return SpriteAnimation.spriteList(
          [Sprite(image)], stepTime: 1.0, loop: loop,
        ).createTicker();
      }
      final anim = SpriteAnimation.fromFrameData(
        image,
        SpriteAnimationData.sequenced(
          amount: frameCount,
          stepTime: _stepTime,
          textureSize: Vector2(128, 128),
          loop: loop,
        ),
      );
      return anim.createTicker();
    } catch (e) {
      debugPrint('ERROR loading player sprite $path: $e');
      rethrow;
    }
  }

  /// 安全加载动画，失败时使用 fallback
  Future<SpriteAnimationTicker> _loadAnimSafe(String path, {bool loop = true, SpriteAnimationTicker? fallback}) async {
    try {
      return await _loadAnim(path, loop: loop);
    } catch (e) {
      debugPrint('Sprite $path not found, using fallback: $e');
      if (fallback != null) return fallback;
      rethrow;
    }
  }

  SpriteAnimationTicker? get _currentIdle =>
      _hasBlock ? _shieldIdleTicker : _idleTicker;

  // ══════════════════════════════════════
  // 公共动画接口
  // ══════════════════════════════════════

  void playAttack() {
    if (_dead || _attack1Ticker == null) return;
    _playTemp(_attack1Ticker!, _currentIdle);
  }

  void playHeavyAttack() {
    if (_dead || _attack2Ticker == null) return;
    _playTemp(_attack2Ticker!, _currentIdle);
  }

  /// 技能牌 → 开盾 → 护盾待机
  void playDefend() {
    if (_dead || _shieldStartTicker == null) return;
    _hasBlock = true;
    _shieldStartTicker!.reset();
    _activeTicker = _shieldStartTicker;
    _nextIdle = _shieldIdleTicker;
  }

  /// 受击：有盾 → 护盾受击，无盾 → 普通受击
  void playHit() {
    if (_dead) return;
    if (_hasBlock && _shieldHitTicker != null) {
      _playTemp(_shieldHitTicker!, _shieldIdleTicker);
    } else if (_hitTicker != null) {
      _playTemp(_hitTicker!, _currentIdle);
    }
  }

  /// 盾被打破 → 破盾 → 无盾待机
  void playShieldBreak() {
    if (_dead || _shieldBreakTicker == null) return;
    _hasBlock = false;
    _playTemp(_shieldBreakTicker!, _idleTicker);
  }

  /// 回合切换 → 收盾 → 无盾待机
  void playShieldEnd() {
    if (_dead || _shieldEndTicker == null) return;
    _hasBlock = false;
    _playTemp(_shieldEndTicker!, _idleTicker);
  }

  /// 施法动画（引燃、战斗怒吼等非防御技能）
  void playCast() {
    if (_dead || _castTicker == null) return;
    _playTemp(_castTicker!, _currentIdle);
  }

  /// 胜利动画
  void playVictory() {
    if (_dead || _victoryTicker == null) return;
    _victoryTicker!.reset();
    _activeTicker = _victoryTicker;
    _nextIdle = null;
  }

  void playDeath() {
    _dead = true;
    _deathTicker?.reset();
    _activeTicker = _deathTicker;
    _nextIdle = null;
  }

  void setHasBlock(bool v) {
    if (_dead) return;
    if (v == _hasBlock) return;
    _hasBlock = v;
    if (_nextIdle == null) {
      _activeTicker = _currentIdle;
    }
  }

  bool get hasBlock => _hasBlock;

  // ══════════════════════════════════════
  // 内部
  // ══════════════════════════════════════

  void _playTemp(SpriteAnimationTicker ticker, SpriteAnimationTicker? returnTo) {
    ticker.reset();
    _activeTicker = ticker;
    _nextIdle = returnTo;
  }

  @override
  void update(double dt) {
    _activeTicker?.update(dt);
    // 一次性动画播放完毕 → 切回 idle
    if (_nextIdle != null && _activeTicker?.done() == true) {
      _activeTicker = _nextIdle;
      _nextIdle = null;
    }
    super.update(dt);
  }

  @override
  void render(Canvas canvas) {
    final ticker = _activeTicker;

    // 调试：如果没有 ticker，画一个占位矩形
    if (ticker == null) {
      canvas.drawRect(
        Offset.zero & size.toSize(),
        Paint()..color = const Color(0x44FF0000),
      );
      final tp = TextPainter(
        text: const TextSpan(text: 'PLAYER\n(loading...)', style: TextStyle(color: Colors.white, fontSize: 12)),
        textDirection: ui.TextDirection.ltr,
        textAlign: ui.TextAlign.center,
      );
      tp.layout();
      tp.paint(canvas, Offset((size.x - tp.width) / 2, (size.y - tp.height) / 2));
      return;
    }

    final sprite = ticker.getSprite();
    final drawSize = Vector2(size.x * 0.95, size.y * 0.95);
    final drawPos = Vector2(
      (size.x - drawSize.x) / 2,
      size.y - drawSize.y,
    );
    sprite.render(canvas, position: drawPos, size: drawSize);
  }
}
