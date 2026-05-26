import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../models/card_data.dart';
import 'ui_assets.dart';

/// 卡牌与 UI 元素绘制（背景用预加载素材，文字/Cost Orb 等动态内容仍需 Canvas 绘制）
class GameArt {

  // ══════════════════════════════════════
  // 卡牌绘制
  // ══════════════════════════════════════

  /// 完整卡面绘制（含边框/发光/不可用遮罩） —— 用于一次性渲染（如卡牌预览）
  static void drawCard(Canvas canvas, Size size, {
    required CardType cardType,
    required String name,
    required int cost,
    required String description,
    int damage = 0,
    int block = 0,
    int hitCount = 1,
    int heal = 0,
    int strength = 0,
    int vulnerable = 0,
    int weak = 0,
    int burn = 0,
    int drawCards = 0,
    int energyGain = 0,
    bool stun = false,
    bool aoe = false,
    bool exhaust = false,
    bool retain = false,
    bool canPlay = true,
    String? cardId,
  }) {
    drawCardBody(canvas, size,
      cardType: cardType, name: name, cost: cost, description: description,
      damage: damage, block: block, hitCount: hitCount, heal: heal,
      strength: strength, vulnerable: vulnerable, weak: weak, burn: burn,
      drawCards: drawCards, energyGain: energyGain, stun: stun,
      aoe: aoe, exhaust: exhaust, retain: retain,
      cardId: cardId,
    );

    final r = 10.0;
    final cardRect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(r));

    final isAttack = cardType == CardType.attack;
    final isWeapon = cardType == CardType.weapon;
    final accent = isWeapon
        ? const Color(0xFFFFA726)
        : isAttack
            ? const Color(0xFFE94560)
            : const Color(0xFF1B6B93);

    // 边框
    final borderColor = canPlay ? accent : Colors.grey.shade600;
    canvas.drawRRect(cardRect, Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = canPlay ? 2.0 : 1.2);

    // 发光
    if (canPlay) {
      canvas.drawRRect(cardRect, Paint()
        ..color = accent.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    }

    // 不可打出遮罩
    if (!canPlay) {
      canvas.drawRRect(cardRect, Paint()..color = Colors.black.withValues(alpha: 0.55));
    }
  }

  /// 卡面主体（素材背景图 + 代码叠加动态文字/数值）
  static void drawCardBody(Canvas canvas, Size size, {
    required CardType cardType,
    required String name,
    required int cost,
    required String description,
    int damage = 0,
    int block = 0,
    int hitCount = 1,
    int heal = 0,
    int strength = 0,
    int vulnerable = 0,
    int weak = 0,
    int burn = 0,
    int drawCards = 0,
    int energyGain = 0,
    bool stun = false,
    bool aoe = false,
    bool exhaust = false,
    bool retain = false,
    String? cardId,
  }) {
    final w = size.width;
    final h = size.height;
    final r = 10.0;

    final isAttack = cardType == CardType.attack;
    final isWeapon = cardType == CardType.weapon;

    final accent = isWeapon
        ? const Color(0xFFFFA726)
        : isAttack
            ? const Color(0xFFE94560)
            : const Color(0xFF1B6B93);

    final cardRect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(r));

    // ── 素材背景图（替代旧程序化背景渐变/斜线纹理/顶部横幅）──
    final bgImage = cardId != null ? UiAssets.cardBg(cardId) : null;
    if (bgImage != null) {
      canvas.save();
      canvas.clipRRect(cardRect);
      canvas.drawImageRect(
        bgImage,
        Offset.zero & Size(bgImage.width.toDouble(), bgImage.height.toDouble()),
        Offset.zero & size,
        Paint(),
      );
      canvas.restore();
    } else {
      // 回退：如果素材未加载，用简单暗色背景
      canvas.drawRRect(cardRect, Paint()..color = const Color(0xFF1E1E2E));
    }

    // ── 费用球（动态：由代码覆盖绘制在顶部 34px 区域的左侧）──
    final bannerH = 34.0;
    final orbR = 13.0;
    final orbC = Offset(orbR + 12, bannerH / 2 - 2);
    canvas.drawCircle(orbC, orbR + 2.5, Paint()..color = const Color(0xFFFFD700).withValues(alpha: 0.25));
    canvas.drawCircle(orbC, orbR, Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.35),
        colors: const [Color(0xFFFFF4B0), Color(0xFFFFD700), Color(0xFFB8860B)],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: orbC, radius: orbR)));
    _drawText(canvas, '$cost', orbC, Colors.black, 15, bold: true);

    // ── 卡名 ──
    _drawText(canvas, name, Offset(w / 2 + 4, bannerH / 2 - 2), Colors.white, 13, bold: true);

    // ── 横幅底部分隔 ──
    canvas.drawLine(Offset(16, bannerH), Offset(w - 16, bannerH),
        Paint()..color = accent.withValues(alpha: 0.3)..strokeWidth = 1);

    // ══════════════════════════════════════
    // 核心数值区（大字展示）
    // ══════════════════════════════════════
    final statsY = bannerH + 4;
    final statsH = 52.0;
    final isWeaponDmg = damage > 0 && isWeapon;
    final isDirectDmg = damage > 0 && !isWeapon;

    if (isDirectDmg || isWeaponDmg) {
      // 伤害数字
      final dmgTP = TextPainter(
        text: TextSpan(
          text: '$damage',
          style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, height: 1.0),
        ),
        textDirection: ui.TextDirection.ltr,
      );
      dmgTP.layout();
      double dmgX = (w - dmgTP.width) / 2;

      if (hitCount > 1) {
        // 多段标注居左移
        final hitTP = TextPainter(
          text: TextSpan(text: '×$hitCount', style: TextStyle(color: accent, fontSize: 14, fontWeight: FontWeight.bold)),
          textDirection: ui.TextDirection.ltr,
        );
        hitTP.layout();
        final combinedW = dmgTP.width + hitTP.width + 2;
        dmgX = (w - combinedW) / 2;
        dmgTP.paint(canvas, Offset(dmgX, statsY + 2));
        hitTP.paint(canvas, Offset(dmgX + dmgTP.width + 2, statsY + 12));
      } else {
        dmgTP.paint(canvas, Offset(dmgX, statsY + 2));
      }

      // 武器牌 "每回合" 标注
      if (isWeaponDmg) {
        _drawSmallLabel(canvas, '每回合', Offset(w / 2, statsY + 34), accent.withValues(alpha: 0.7), 9);
      }

      // 图标
      _drawSmallLabel(canvas, isWeapon ? '🔫' : '⚔', Offset(w / 2, statsY + statsH - 8), accent, 10);
    }

    // 格挡
    if (block > 0) {
      _drawStatWithLabel(canvas, '$block', '格挡', Offset(w * 0.25, statsY + 2), const Color(0xFF4ECCA3), accent);
    } else if (heal > 0) {
      _drawStatWithLabel(canvas, '$heal', isWeapon ? '回复' : '治疗', Offset(w / 2, statsY + 2), const Color(0xFF66BB6A), accent);
    }

    // 力量
    if (strength > 0) {
      _drawStatWithLabel(canvas, '+$strength', '力量', Offset(w / 2, statsY + 2), const Color(0xFFFF5252), accent);
    }

    // debuff
    if (vulnerable > 0) {
      _drawStatWithLabel(canvas, '$vulnerable', '易伤', Offset(w * 0.25, statsY + 2), const Color(0xFFCE93D8), accent);
    }
    if (weak > 0) {
      final xOff = vulnerable > 0 ? w * 0.75 : w / 2;
      _drawStatWithLabel(canvas, '$weak', '虚弱', Offset(xOff, statsY + 2), const Color(0xFF90CAF9), accent);
    }
    if (burn > 0) {
      _drawStatWithLabel(canvas, '$burn', '灼烧', Offset(w / 2, statsY + 2), const Color(0xFFFF7043), accent);
    }
    if (drawCards > 0) {
      _drawStatWithLabel(canvas, '$drawCards', '抽牌', Offset(w / 2, statsY + 2), const Color(0xFFBBDEFB), accent);
    }
    if (energyGain > 0) {
      final xOff = drawCards > 0 ? w * 0.75 : w / 2;
      _drawStatWithLabel(canvas, '+$energyGain', '能量', Offset(xOff, statsY + 2), const Color(0xFFFFD54F), accent);
    }
    if (stun) {
      _drawSmallLabel(canvas, '💫 眩晕', Offset(w / 2, statsY + statsH / 2), const Color(0xFFFFF176), 14);
    }

    // 无任何数值时的通用标签
    final hasAnyStat = damage > 0 || block > 0 || heal > 0 || strength > 0 ||
        vulnerable > 0 || weak > 0 || burn > 0 || drawCards > 0 ||
        energyGain > 0 || stun;
    if (!hasAnyStat) {
      final iconL = isWeapon ? '🔫' : (isAttack ? '⚔' : '🛡');
      _drawSmallLabel(canvas, iconL, Offset(w / 2, statsY + statsH / 2), accent, 20);
    }

    // ══════════════════════════════════════
    // 分隔线 + 描述
    // ══════════════════════════════════════
    final sep1Y = statsY + statsH;
    canvas.drawLine(Offset(18, sep1Y), Offset(w - 18, sep1Y),
        Paint()..color = accent.withValues(alpha: 0.25)..strokeWidth = 0.8);

    final descY = sep1Y + 5;
    final descTP = TextPainter(
      text: TextSpan(
        text: description,
        style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 10, height: 1.35),
      ),
      textDirection: ui.TextDirection.ltr,
      textAlign: ui.TextAlign.center,
    );
    descTP.layout(maxWidth: w - 16);
    descTP.paint(canvas, Offset(8, descY));

    // ══════════════════════════════════════
    // 特殊标签 Badge
    // ══════════════════════════════════════
    final tagsY = descY + descTP.height + 4;
    double tagX = 14;
    final tagDefs = <_TagDef>[];
    if (exhaust) tagDefs.add(_TagDef('消耗', const Color(0xFFB71C1C)));
    if (retain) tagDefs.add(_TagDef('保留', const Color(0xFF1B5E20)));
    if (aoe) tagDefs.add(_TagDef('AOE', const Color(0xFFE65100)));
    if (stun) tagDefs.add(_TagDef('眩晕', const Color(0xFF6A1B9A)));

    if (tagDefs.isNotEmpty) {
      for (final tag in tagDefs) {
        final tp = TextPainter(
          text: TextSpan(text: tag.label, style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w600)),
          textDirection: ui.TextDirection.ltr,
        );
        tp.layout();
        final boxW = tp.width + 8;
        final boxH = 14.0;
        final boxR = RRect.fromRectAndRadius(
          Rect.fromLTWH(tagX, tagsY, boxW, boxH), const Radius.circular(4),
        );
        canvas.drawRRect(boxR, Paint()..color = tag.color.withValues(alpha: 0.7));
        tp.paint(canvas, Offset(tagX + 4, tagsY + 1));
        tagX += boxW + 4;
      }
    }

    // ── 底部类型标签 ──
    final typeLabel = isWeapon ? '🔫 武器' : (isAttack ? '⚔ 攻击' : '🛡 技能');
    final typeTP = TextPainter(
      text: TextSpan(text: typeLabel, style: TextStyle(color: accent, fontSize: 9, fontWeight: FontWeight.w600)),
      textDirection: ui.TextDirection.ltr,
    );
    typeTP.layout();
    typeTP.paint(canvas, Offset(6, h - 14));

    // 右下费用
    final costTP = TextPainter(
      text: TextSpan(text: '$cost费', style: TextStyle(color: accent.withValues(alpha: 0.5), fontSize: 8)),
      textDirection: ui.TextDirection.ltr,
    );
    costTP.layout();
    costTP.paint(canvas, Offset(w - costTP.width - 6, h - 14));
  }

  /// 绘制数值 + 标签（两行：大字在上，小字标签在下）
  static void _drawStatWithLabel(Canvas canvas, String value, String label, Offset center, Color color, Color accent) {
    final valTP = TextPainter(
      text: TextSpan(text: value, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold, height: 1.0)),
      textDirection: ui.TextDirection.ltr,
    );
    valTP.layout();
    valTP.paint(canvas, Offset(center.dx - valTP.width / 2, center.dy));

    final lblTP = TextPainter(
      text: TextSpan(text: label, style: TextStyle(color: accent.withValues(alpha: 0.6), fontSize: 9)),
      textDirection: ui.TextDirection.ltr,
    );
    lblTP.layout();
    lblTP.paint(canvas, Offset(center.dx - lblTP.width / 2, center.dy + valTP.height - 2));
  }

  /// 绘制单行居中标签
  static void _drawSmallLabel(Canvas canvas, String text, Offset center, Color color, double fontSize) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: color, fontSize: fontSize, fontWeight: FontWeight.w500)),
      textDirection: ui.TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  // ══════════════════════════════════════
  // 工具
  // ══════════════════════════════════════

  static void _drawText(Canvas canvas, String text, Offset offset, Color color, double fontSize, {bool bold = false}) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color, fontSize: fontSize,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          shadows: const [Shadow(color: Colors.black54, blurRadius: 2)],
        ),
      ),
      textDirection: ui.TextDirection.ltr,
      textAlign: ui.TextAlign.center,
    );
    tp.layout();
    tp.paint(canvas, Offset(offset.dx - tp.width / 2, offset.dy - tp.height / 2));
  }
}

/// 标签定义（内部使用）
class _TagDef {
  final String label;
  final Color color;
  const _TagDef(this.label, this.color);
}
