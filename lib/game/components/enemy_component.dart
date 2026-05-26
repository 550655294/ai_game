import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/flame.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/material.dart' hide Image;
import '../../models/enemy_data.dart';

/// Flame 敌人组件 —— 使用精灵表渲染
class EnemyComponent extends PositionComponent with HasGameReference {
  EnemyInstance enemy;
  int lastKnownHp;
  SpriteAnimation? _animation;
  SpriteAnimationTicker? _ticker;
  String _loadedSprite = '';
  double _deathOpacity = 1.0;
  double _deathYOffset = 0;

  // 攻击动画状态标记
  bool _flashRed = false;
  bool _onHit = false;

  EnemyComponent({required this.enemy})
      : lastKnownHp = enemy.currentHp,
        super(size: Vector2(240, 280));

  Future<void> loadSprite(String spriteName) async {
    if (_loadedSprite == spriteName && _ticker != null) return;
    _loadedSprite = spriteName;

    try {
      final image = await Flame.images.load('enemies/$spriteName');
      final frameHeight = image.height.toDouble();
      final frameWidth = frameHeight; // 假设正方形帧
      final frameCount = (image.width / frameWidth).floor();

      _animation = SpriteAnimation.fromFrameData(
        image,
        SpriteAnimationData.sequenced(
          amount: frameCount,
          stepTime: 0.2,
          textureSize: Vector2(frameWidth, frameHeight),
          loop: true,
        ),
      );
      _ticker = _animation!.createTicker();
    } catch (e) {
      // 加载失败时动画为空，不渲染精灵
      debugPrint('敌人精灵加载失败: $spriteName ($e)');
      _animation = null;
      _ticker = null;
    }
  }

  void refresh(EnemyInstance newEnemy) {
    lastKnownHp = enemy.currentHp;
    enemy = newEnemy;
  }

  void playHitAnimation() {
    add(SequenceEffect([
      MoveEffect.by(Vector2(-8, 0), EffectController(duration: 0.04)),
      MoveEffect.by(Vector2(16, 0), EffectController(duration: 0.04)),
      MoveEffect.by(Vector2(-12, 0), EffectController(duration: 0.04)),
      MoveEffect.by(Vector2(8, 0), EffectController(duration: 0.04)),
      MoveEffect.by(Vector2(-4, 0), EffectController(duration: 0.04)),
    ]));
  }

  /// 敌人攻击动画：蓄力放大 → 猛冲 → 命中 → 弹回
  void playAttackAnimation() {
    if (enemy.isDead) return;
    _flashRed = true;

    final chargeX = -220.0;
    final chargeY = 150.0;

    final grow = ScaleEffect.to(
      Vector2(1.35, 1.35),
      EffectController(duration: 0.15, curve: Curves.easeOutBack),
    );
    final charge = MoveEffect.by(
      Vector2(chargeX, chargeY),
      EffectController(duration: 0.14, curve: Curves.easeIn),
    );
    final shrink = ScaleEffect.to(
      Vector2(1.0, 1.0),
      EffectController(duration: 0.06),
    )..onComplete = () {
        _flashRed = false;
        _onHit = true;
      };
    final pause = MoveEffect.by(
      Vector2.zero(),
      EffectController(duration: 0.10),
    )..onComplete = () => _onHit = false;
    final retreat = MoveEffect.by(
      Vector2(-chargeX, -chargeY),
      EffectController(duration: 0.20, curve: Curves.easeOut),
    );

    add(SequenceEffect([grow, charge, shrink, pause, retreat]));
  }

  void playDeathAnimation() {
    _deathOpacity = 1.0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _ticker?.update(dt);

    // 死亡动画：渐隐 + 下坠
    if (enemy.isDead && _deathOpacity > 0) {
      _deathOpacity = (_deathOpacity - dt * 2.0).clamp(0.0, 1.0);
      _deathYOffset += dt * 40;
    }
  }

  @override
  void render(Canvas canvas) {
    final canvasSize = size.toSize();

    if (enemy.isDead) {
      // 死亡状态：半透明精灵 + 下坠
      canvas.save();
      canvas.translate(0, _deathYOffset);
      if (_deathOpacity < 1.0) {
        canvas.saveLayer(
          Offset.zero & canvasSize,
          Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: _deathOpacity),
        );
        _drawSprite(canvas, canvasSize);
        canvas.restore();
      } else {
        _drawSprite(canvas, canvasSize);
      }
      canvas.restore();
    } else {
      // ── 意图（头顶气泡） ──
      _drawIntentBubble(canvas);

      // 正常绘制精灵
      _drawSprite(canvas, canvasSize);

      // ── 名字 + HP 条（脚下） ──
      _drawHpBar(canvas);

      // ── 格挡指示 ──
      if (enemy.block > 0) {
        _drawBlockIndicator(canvas);
      }
    }
  }

  void _drawSprite(Canvas canvas, Size canvasSize, {double alpha = 1.0}) {
    if (_ticker == null) {
      // 调试占位：半透明矩形 + 文字
      canvas.drawRect(
        Offset.zero & canvasSize,
        Paint()..color = const Color(0x444444FF),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: 'ENEMY\n$_loadedSprite\n(no sprite)',
          style: const TextStyle(color: Colors.white, fontSize: 10),
        ),
        textDirection: ui.TextDirection.ltr,
        textAlign: ui.TextAlign.center,
      );
      tp.layout();
      tp.paint(canvas, Offset((canvasSize.width - tp.width) / 2, (canvasSize.height - tp.height) / 2));
      return;
    }

    final sprite = _ticker!.getSprite();

    // 闪红效果：攻击时红色叠加
    Color spriteColor = Colors.white;
    if (_flashRed) {
      spriteColor = const Color(0xFFFF4444);
    } else if (_onHit) {
      spriteColor = const Color(0xFFFFAA00);
    }

    final paint = Paint()..color = spriteColor.withValues(alpha: alpha);

    // 精灵放大，占据组件上半部分
    final spriteSize = Vector2(size.x * 0.9, size.y * 0.62);
    final spritePos = Vector2(
      (canvasSize.width - spriteSize.x) / 2,
      canvasSize.height * 0.22,
    );

    sprite.render(
      canvas,
      position: spritePos,
      size: spriteSize,
      overridePaint: paint,
    );

    // 命中特效：画一道斩击线
    if (_onHit) {
      _drawSlashEffect(canvas);
    }
  }

  void _drawSlashEffect(Canvas canvas) {
    final slashPaint = Paint()
      ..color = const Color(0xAAFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final cx = size.x / 2;
    final cy = size.y / 2 + 20;
    canvas.drawLine(Offset(cx - 30, cy - 20), Offset(cx + 25, cy + 15), slashPaint);
    canvas.drawLine(Offset(cx - 30, cy - 20), Offset(cx + 5, cy + 30), slashPaint..strokeWidth = 2.0);
  }

  void _drawHpBar(Canvas canvas) {
    final hpW = size.x - 20;
    final hpH = 12.0;
    final hpY = size.y - 28;
    final hpRatio = (enemy.currentHp / enemy.maxHp).clamp(0.0, 1.0);
    final hpColor = hpRatio > 0.5
        ? const Color(0xFF4ECCA3)
        : hpRatio > 0.25
            ? const Color(0xFFFFD700)
            : const Color(0xFFE94560);

    // HP 底色
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(10, hpY, hpW, hpH), const Radius.circular(4)),
      Paint()..color = Colors.black54,
    );
    // HP 填充
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(10, hpY, hpW * hpRatio, hpH), const Radius.circular(4)),
      Paint()..color = hpColor,
    );
    // HP 边框
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(10, hpY, hpW, hpH), const Radius.circular(4)),
      Paint()..color = Colors.white24..style = PaintingStyle.stroke..strokeWidth = 1,
    );
    // 名字 + HP 数字
    final tp = TextPainter(
      text: TextSpan(
        text: '${enemy.name}  ${enemy.currentHp}/${enemy.maxHp}',
        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
      ),
      textDirection: ui.TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset((size.x - tp.width) / 2, hpY - 17));
  }

  void _drawBlockIndicator(Canvas canvas) {
    // 格挡显示在右下角
    final shieldBP = Paint()..color = const Color(0xFF7BC8F6);
    canvas.drawCircle(Offset(size.x - 20, size.y - 20), 12, shieldBP);
    final tp = TextPainter(
      text: TextSpan(
        text: '${enemy.block}',
        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
      ),
      textDirection: ui.TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(size.x - 26, size.y - 26));
  }

  /// 意图气泡 —— 显示在敌人头顶
  void _drawIntentBubble(Canvas canvas) {
    final intent = enemy.currentIntent;
    final isAttack = intent.type == EnemyIntentType.attack;
    final intentColor = isAttack ? const Color(0xFFE94560) : const Color(0xFF7BC8F6);
    final intentIcon = isAttack ? '⚔️' : '🛡️';
    final intentText = '$intentIcon  ${intent.description}\n$intentValueText';

    final tp = TextPainter(
      text: TextSpan(
        text: intentText,
        style: TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.bold,
          height: 1.3,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
      textAlign: ui.TextAlign.center,
    );
    tp.layout(maxWidth: size.x - 20);

    final bubbleW = tp.width + 20;
    final bubbleH = tp.height + 12;
    final bubbleX = (size.x - bubbleW) / 2;
    final bubbleY = 4.0;

    // 气泡背景
    final bubbleRR = RRect.fromRectAndRadius(
      Rect.fromLTWH(bubbleX, bubbleY, bubbleW, bubbleH),
      const Radius.circular(10),
    );
    canvas.drawRRect(bubbleRR, Paint()..color = intentColor.withValues(alpha: 0.85));

    // 小三角指向精灵
    final trianglePath = Path()
      ..moveTo(size.x / 2 - 6, bubbleY + bubbleH)
      ..lineTo(size.x / 2, bubbleY + bubbleH + 8)
      ..lineTo(size.x / 2 + 6, bubbleY + bubbleH)
      ..close();
    canvas.drawPath(
        trianglePath, Paint()..color = intentColor.withValues(alpha: 0.85));

    tp.paint(canvas, Offset(bubbleX + 10, bubbleY + 6));
  }

  String get intentValueText {
    final intent = enemy.currentIntent;
    if (intent.type == EnemyIntentType.attack) {
      return '造成 ${intent.value} 伤害';
    } else {
      return '获得 ${intent.value} 格挡';
    }
  }
}
