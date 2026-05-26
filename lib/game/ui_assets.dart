import 'dart:ui' as ui;
import 'package:flutter/services.dart';

/// UI 素材预加载与缓存服务
class UiAssets {
  static final Map<String, ui.Image> _cardBgs = {};
  static ui.Image? _battleBg;
  static ui.Image? _mapBg;
  static final Map<String, ui.Image> _nodeIcons = {};

  static bool _loaded = false;

  static bool get isLoaded => _loaded;

  /// 获取卡牌背景图（已预加载）
  static ui.Image? cardBg(String cardId) => _cardBgs[cardId];

  /// 获取战场背景图
  static ui.Image? get battleBg => _battleBg;

  /// 获取地图背景图
  static ui.Image? get mapBg => _mapBg;

  /// 获取节点图标（已预加载）
  static ui.Image? nodeIcon(String nodeType) => _nodeIcons[nodeType];

  /// 预加载全部 UI 素材（在应用启动时调用一次）
  static Future<void> preload() async {
    if (_loaded) return;

    const cardIds = [
      'strike', 'quick_reload', 'field_medic', 'recon_pulse',
      'kindling', 'focus_rage', 'evade',
      'slash', 'rapid_fire', 'shotgun', 'whirlwind',
      'thunder_strike', 'shield_bash', 'smash',
      'flashbang', 'smoke_grenade', 'armor_plate', 'med_stim', 'adrenaline',
      'battle_cry', 'expose', 'barricade', 'exoskeleton',
      'triple_shot', 'snipe', 'incendiary_shot', 'blast_shot',
      'shock_strike', 'assassinate',
      'jetpack', 'concrete_cover', 'awm', 'med_drone',
      'shockwave', 'fatal_shot', 'devastation_wave', 'sky_fire',
      'berserk_rage', 'fortress', 'power_overload',
      'full_scan', 'limit_break', 'inferno', 'barrett',
    ];

    // 并行加载所有卡牌背景
    final cardFutures = cardIds.map((id) async {
      final img = await _loadImage('assets/images/ui/cards/card_bg_$id.png');
      _cardBgs[id] = img;
    });

    // 并行加载所有资源
    await Future.wait([
      ...cardFutures,
      _loadImage('assets/images/ui/backgrounds/battle_background.png')
          .then((img) => _battleBg = img),
      _loadImage('assets/images/ui/backgrounds/map_background.png')
          .then((img) => _mapBg = img),
      _loadImage('assets/images/ui/nodes/node_battle.png')
          .then((img) => _nodeIcons['battle'] = img),
      _loadImage('assets/images/ui/nodes/node_elite.png')
          .then((img) => _nodeIcons['elite'] = img),
      _loadImage('assets/images/ui/nodes/node_shop.png')
          .then((img) => _nodeIcons['shop'] = img),
      _loadImage('assets/images/ui/nodes/node_campfire.png')
          .then((img) => _nodeIcons['campfire'] = img),
      _loadImage('assets/images/ui/nodes/node_event.png')
          .then((img) => _nodeIcons['event'] = img),
      _loadImage('assets/images/ui/nodes/node_chest.png')
          .then((img) => _nodeIcons['chest'] = img),
      _loadImage('assets/images/ui/nodes/node_boss.png')
          .then((img) => _nodeIcons['boss'] = img),
    ]);

    _loaded = true;
  }

  static Future<ui.Image> _loadImage(String assetPath) async {
    final data = await rootBundle.load(assetPath);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    return frame.image;
  }
}
