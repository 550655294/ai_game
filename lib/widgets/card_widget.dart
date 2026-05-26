import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../models/card_data.dart';
import '../models/game_state.dart';
import '../game/game_art.dart';

/// 卡牌组件 —— 使用 CustomPaint + GameArt 程序化绘制卡面
/// 优化：卡面主体用 ui.Picture 预渲染缓存，消除每帧 TextPainter 开销
class CardWidget extends StatelessWidget {
  final CardData card;
  final GameState gameState;
  final VoidCallback? onTap;

  const CardWidget({
    super.key,
    required this.card,
    required this.gameState,
    this.onTap,
  });

  bool get _canPlay {
    if (gameState.energy < card.cost) return false;
    if (card.type == CardType.attack && gameState.aliveEnemies.isEmpty) return false;
    return gameState.isPlayerTurn && !gameState.gameOver;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _canPlay ? onTap : null,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: SizedBox(
          width: 105,
          height: 150,
          child: CustomPaint(
            painter: _CardFacePainter(
              card: card,
              canPlay: _canPlay,
            ),
          ),
        ),
      ),
    );
  }
}

class _CardFacePainter extends CustomPainter {
  final CardData card;
  final bool canPlay;

  _CardFacePainter({required this.card, required this.canPlay});

  // 全局卡面缓存：key = card.id[宽]x[高]
  static final Map<String, ui.Picture> _bodyCache = {};

  ui.Picture _getOrBuildBody(Size size) {
    final key = '${card.id}_${size.width.round()}x${size.height.round()}';
    if (_bodyCache.containsKey(key)) return _bodyCache[key]!;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    GameArt.drawCardBody(
      canvas,
      size,
      cardId: card.id,
      cardType: card.type,
      name: card.name,
      cost: card.cost,
      description: card.description,
      damage: card.damage,
      block: card.block,
      hitCount: card.hitCount,
      heal: card.heal,
      strength: card.strength,
      vulnerable: card.vulnerable,
      weak: card.weak,
      burn: card.burn,
      drawCards: card.drawCards,
      energyGain: card.energyGain,
      stun: card.stun,
      aoe: card.aoe,
      exhaust: card.exhaust,
      retain: card.retain,
    );
    final picture = recorder.endRecording();
    _bodyCache[key] = picture;
    return picture;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // 1) 绘制缓存的卡面主体（不含边框/发光/不可用遮罩）
    canvas.drawPicture(_getOrBuildBody(size));

    // 2) 动态叠加层（canPlay 变化时无需重建 Picture）
    final r = 10.0;
    final cardRect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(r));

    final isAttack = card.type == CardType.attack;
    final isWeapon = card.type == CardType.weapon;
    final accent = isWeapon
        ? const Color(0xFFFFA726)
        : isAttack
            ? const Color(0xFFE94560)
            : const Color(0xFF1B6B93);

    if (canPlay) {
      // 可打出：彩色边框 + 发光
      canvas.drawRRect(cardRect, Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0);
      canvas.drawRRect(cardRect, Paint()
        ..color = accent.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    } else {
      // 不可打出：灰色边框 + 暗色遮罩
      canvas.drawRRect(cardRect, Paint()
        ..color = Colors.grey.shade600
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2);
      canvas.drawRRect(cardRect, Paint()
        ..color = Colors.black.withValues(alpha: 0.55));
    }
  }

  @override
  bool shouldRepaint(covariant _CardFacePainter oldDelegate) {
    return oldDelegate.canPlay != canPlay || oldDelegate.card != card;
  }
}
