import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart' hide Image;

/// 浮动文字 —— 伤害数字/治疗数字飘起并消失
class FloatingText extends PositionComponent {
  final String _text;
  final Color _color;
  final double _fontSize;
  bool shouldRemove = false;
  TextPaint? _tp;
  double _opacity = 1.0;
  bool _fading = false;

  FloatingText({
    required String text,
    required Color color,
    Vector2? position,
    double fontSize = 20,
  })  : _text = text,
        _color = color,
        _fontSize = fontSize,
        super(position: position ?? Vector2.zero());

  @override
  Future<void> onLoad() async {
    _tp = TextPaint(
      style: TextStyle(
        color: _color,
        fontSize: _fontSize,
        fontWeight: FontWeight.bold,
        shadows: const [
          Shadow(color: Colors.black, blurRadius: 3, offset: Offset(1, 1)),
        ],
      ),
    );
    anchor = Anchor.center;

    // 向上飘 + 放大
    add(MoveEffect.by(
      Vector2(0, -60),
      EffectController(duration: 1.0),
    ));
    add(ScaleEffect.to(
      Vector2(1.3, 1.3),
      EffectController(duration: 0.3),
    ));

    // 500ms 后开始淡出
    Future.delayed(const Duration(milliseconds: 500), () {
      _fading = true;
    });

    // 1400ms 后标记移除
    Future.delayed(const Duration(milliseconds: 1400), () {
      shouldRemove = true;
    });
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_fading) {
      _opacity = (_opacity - dt * 2.0).clamp(0.0, 1.0);
    }
  }

  @override
  void render(Canvas canvas) {
    if (_tp == null || _opacity <= 0) return;
    canvas.saveLayer(
      null,
      Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: _opacity),
    );
    _tp!.render(canvas, _text, Vector2.zero(), anchor: Anchor.center);
    canvas.restore();
  }
}
