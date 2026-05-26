/// 遗物稀有度
enum Rarity { common, uncommon, rare, boss }

/// 遗物触发时机
enum RelicHook {
  onBattleStart,
  onRoundStart,
  onRoundEnd,
  onCardPlayed,
  onDealDamage,
  onTakeDamage,
  onEnemyKilled,
  onGainBlock,
  onHeal,
  onOutOfEnergy,
}

/// 遗物效果
class RelicEffect {
  final RelicHook hook;
  final String effectType; // strength, block, heal, draw, energy, damage, burn, vulnerable, weak, gold, max_hp, max_energy, pierce, hand_size
  final int value;
  final String? cardTypeFilter; // "attack" / "skill" / null(all)
  final int? limitPerTurn;
  final bool ignoresBlock;
  final String? condition; // "no_block" / "low_hp" / "early_turns" / null

  const RelicEffect({
    required this.hook,
    required this.effectType,
    required this.value,
    this.cardTypeFilter,
    this.limitPerTurn,
    this.ignoresBlock = false,
    this.condition,
  });
}

/// 遗物数据
class RelicData {
  final String id;
  final String name;
  final Rarity rarity;
  final String description;
  final String spritePath;
  final List<RelicEffect> effects;
  final RelicEffect? downside; // Boss遗物代价

  const RelicData({
    required this.id,
    required this.name,
    required this.rarity,
    required this.description,
    required this.spritePath,
    this.effects = const [],
    this.downside,
  });

  /// price in gold at shop
  int get price {
    switch (rarity) {
      case Rarity.common: return 100;
      case Rarity.uncommon: return 200;
      case Rarity.rare: return 300;
      case Rarity.boss: return 999; // shop only
    }
  }
}
