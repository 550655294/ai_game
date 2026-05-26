/// 卡牌类型
enum CardType { attack, skill, weapon }

/// 卡牌数据定义（不可变，所有实例共享）
class CardData {
  final String id;
  final String name;
  final int cost; // 能量费用
  final CardType type;
  final String description;
  final int damage; // 伤害值
  final int block; // 格挡值
  final int hitCount; // 攻击次数（多重打击）

  // ── 新增：增益 / 辅助 ──
  final int strength; // 获得力量（每点+1伤害）
  final int drawCards; // 抽牌
  final int energyGain; // 获得能量
  final int heal; // 回复生命

  // ── 新增：敌方负面效果 ──
  final int vulnerable; // 施加易伤层数（受伤×1.5）
  final int weak; // 施加虚弱层数（造成伤害-25%）
  final int burn; // 施加灼烧层数（回合结束扣血）
  final bool stun; // 眩晕（跳过下回合）

  // ── 新增：特殊属性 ──
  final bool aoe; // 全体攻击（对所有敌人）
  final bool exhaust; // 打出后消耗（不进入弃牌堆）
  final bool retain; // 保留（回合结束不弃牌）

  const CardData({
    required this.id,
    required this.name,
    required this.cost,
    required this.type,
    required this.description,
    this.damage = 0,
    this.block = 0,
    this.hitCount = 1,
    this.strength = 0,
    this.drawCards = 0,
    this.energyGain = 0,
    this.heal = 0,
    this.vulnerable = 0,
    this.weak = 0,
    this.burn = 0,
    this.stun = false,
    this.aoe = false,
    this.exhaust = false,
    this.retain = false,
  });
}

/// 卡牌库 —— 40张
///   ⚔ 攻击牌(19)：招式变种，直接造成伤害
///   🛡 技能牌(17)：辅助、控制、治疗、流派核心
///   🔫 武器牌(4)：具名装备，持续被动效果（均消耗）
class CardLibrary {
  // ════════════════════════════ 0 费 (4张) ════════════════════════════

  // ── 攻击 ──
  static const strike = CardData(
    id: 'strike', name: '刺击',
    cost: 0, type: CardType.attack,
    description: '造成 3 点伤害', damage: 3,
  );

  // ── 技能 ──
  static const quickReload = CardData(
    id: 'quick_reload', name: '快速换弹',
    cost: 0, type: CardType.skill,
    description: '抽 2 张牌', drawCards: 2,
  );

  static const fieldMedic = CardData(
    id: 'field_medic', name: '战地急救',
    cost: 0, type: CardType.skill,
    description: '回复 4 点生命\n消耗', heal: 4, exhaust: true,
  );

  static const reconPulse = CardData(
    id: 'recon_pulse', name: '侦察脉冲',
    cost: 0, type: CardType.skill,
    description: '施加 1 层易伤', vulnerable: 1,
  );

  // ── 流派 0费 ──
  static const kindling = CardData(
    id: 'kindling', name: '引燃',
    cost: 0, type: CardType.skill,
    description: '施加 2 层灼烧', burn: 2,
  );

  static const focusRage = CardData(
    id: 'focus_rage', name: '蓄怒',
    cost: 0, type: CardType.skill,
    description: '获得 1 点力量\n消耗', strength: 1, exhaust: true,
  );

  static const evade = CardData(
    id: 'evade', name: '闪避',
    cost: 0, type: CardType.skill,
    description: '获得 4 点格挡', block: 4,
  );

  // ════════════════════════════ 1 费 (13张) ════════════════════════════

  // ── 攻击 (7) ──
  static const slash = CardData(
    id: 'slash', name: '斩击',
    cost: 1, type: CardType.attack,
    description: '造成 6 点伤害', damage: 6,
  );

  static const rapidFire = CardData(
    id: 'rapid_fire', name: '连射',
    cost: 1, type: CardType.attack,
    description: '造成 2 点伤害 ×4', damage: 2, hitCount: 4,
  );

  static const shotgun = CardData(
    id: 'shotgun', name: '散射',
    cost: 1, type: CardType.attack,
    description: '造成 4 点伤害 ×3', damage: 4, hitCount: 3,
  );

  static const whirlwind = CardData(
    id: 'whirlwind', name: '旋风斩',
    cost: 1, type: CardType.attack,
    description: '对全体敌人\n造成 4 点伤害', damage: 4, aoe: true,
  );

  static const thunderStrike = CardData(
    id: 'thunder_strike', name: '雷击',
    cost: 1, type: CardType.attack,
    description: '造成 3 点伤害\n施加 1 层虚弱', damage: 3, weak: 1,
  );

  static const shieldBash = CardData(
    id: 'shield_bash', name: '盾击',
    cost: 1, type: CardType.attack,
    description: '造成 5 点伤害\n获得 5 点格挡', damage: 5, block: 5,
  );

  static const smash = CardData(
    id: 'smash', name: '猛击',
    cost: 1, type: CardType.attack,
    description: '造成 8 点伤害', damage: 8,
  );

  // ── 技能 (5) ──
  static const flashbang = CardData(
    id: 'flashbang', name: '闪光弹',
    cost: 1, type: CardType.skill,
    description: '施加 2 层虚弱', weak: 2,
  );

  static const smokeGrenade = CardData(
    id: 'smoke_grenade', name: '烟雾弹',
    cost: 1, type: CardType.skill,
    description: '获得 8 点格挡', block: 8,
  );

  static const armorPlate = CardData(
    id: 'armor_plate', name: '防弹插板',
    cost: 1, type: CardType.skill,
    description: '获得 6 点格挡\n保留', block: 6, retain: true,
  );

  static const medStim = CardData(
    id: 'med_stim', name: '医疗针',
    cost: 1, type: CardType.skill,
    description: '回复 6 点生命\n消耗', heal: 6, exhaust: true,
  );

  static const adrenaline = CardData(
    id: 'adrenaline', name: '肾上腺素',
    cost: 1, type: CardType.skill,
    description: '获得 1 点能量\n抽 1 张牌\n消耗',
    energyGain: 1, drawCards: 1, exhaust: true,
  );

  // ── 流派 1费 ──
  static const battleCry = CardData(
    id: 'battle_cry', name: '战吼',
    cost: 1, type: CardType.skill,
    description: '获得 2 点力量\n抽 1 张牌', strength: 2, drawCards: 1,
  );

  static const expose = CardData(
    id: 'expose', name: '破绽',
    cost: 1, type: CardType.skill,
    description: '施加 3 层易伤\n消耗', vulnerable: 3, exhaust: true,
  );

  static const barricade = CardData(
    id: 'barricade', name: '路障',
    cost: 1, type: CardType.skill,
    description: '获得 12 点格挡\n保留', block: 12, retain: true,
  );

  // ── 武器 (1) ──
  static const exoskeleton = CardData(
    id: 'exoskeleton', name: '动力外骨骼',
    cost: 1, type: CardType.weapon,
    description: '获得 2 点力量\n每回合获得 4 点格挡\n消耗',
    strength: 2, block: 4, exhaust: true,
  );

  // ════════════════════════════ 2 费 (11张) ════════════════════════════

  // ── 攻击 (5) ──
  static const tripleShot = CardData(
    id: 'triple_shot', name: '三连射',
    cost: 2, type: CardType.attack,
    description: '造成 6 点伤害 ×3', damage: 6, hitCount: 3,
  );

  static const snipe = CardData(
    id: 'snipe', name: '狙击',
    cost: 2, type: CardType.attack,
    description: '造成 20 点伤害', damage: 20,
  );

  static const incendiaryShot = CardData(
    id: 'incendiary_shot', name: '烈焰弹',
    cost: 2, type: CardType.attack,
    description: '造成 5 点伤害\n施加 3 层灼烧', damage: 5, burn: 3,
  );

  static const blastShot = CardData(
    id: 'blast_shot', name: '爆裂弹',
    cost: 2, type: CardType.attack,
    description: '对全体敌人\n造成 12 点伤害', damage: 12, aoe: true,
  );

  static const shockStrike = CardData(
    id: 'shock_strike', name: '震击',
    cost: 2, type: CardType.attack,
    description: '造成 7 点伤害\n施加 1 层虚弱\n施加 1 层易伤', damage: 7, weak: 1, vulnerable: 1,
  );

  static const assassinate = CardData(
    id: 'assassinate', name: '暗杀',
    cost: 2, type: CardType.attack,
    description: '造成 18 点伤害\n施加 1 层易伤', damage: 18, vulnerable: 1,
  );

  // ── 技能 (2) ──
  static const jetpack = CardData(
    id: 'jetpack', name: '喷气背包',
    cost: 2, type: CardType.skill,
    description: '获得 12 点格挡\n获得 1 点能量', block: 12, energyGain: 1,
  );

  static const concreteCover = CardData(
    id: 'concrete_cover', name: '混凝土掩体',
    cost: 2, type: CardType.skill,
    description: '获得 16 点格挡', block: 16,
  );

  // ── 武器 (2) ──
  static const awm = CardData(
    id: 'awm', name: 'AWM 狙击步枪',
    cost: 2, type: CardType.weapon,
    description: '每回合开始\n造成 14 点伤害\n消耗', damage: 14, exhaust: true,
  );

  static const medDrone = CardData(
    id: 'med_drone', name: '治疗无人机',
    cost: 2, type: CardType.weapon,
    description: '回复 5 点生命\n每回合再回复 5 点生命\n消耗', heal: 5, exhaust: true,
  );

  // ════════════════════════════ 3 费 (8张) ════════════════════════════

  // ── 攻击 (5) ──
  static const shockwave = CardData(
    id: 'shockwave', name: '震荡波',
    cost: 3, type: CardType.attack,
    description: '造成 15 点伤害\n眩晕（跳过下回合）', damage: 15, stun: true,
  );

  static const fatalShot = CardData(
    id: 'fatal_shot', name: '致命狙击',
    cost: 3, type: CardType.attack,
    description: '造成 30 点伤害', damage: 30,
  );

  static const devastationWave = CardData(
    id: 'devastation_wave', name: '毁灭波',
    cost: 3, type: CardType.attack,
    description: '对全体敌人\n造成 10 点伤害\n施加 1 层虚弱', damage: 10, aoe: true, weak: 1,
  );

  static const skyFire = CardData(
    id: 'sky_fire', name: '天火',
    cost: 3, type: CardType.attack,
    description: '对全体敌人\n造成 18 点伤害\n消耗', damage: 18, aoe: true, exhaust: true,
  );

  static const berserkRage = CardData(
    id: 'berserk_rage', name: '狂战士之怒',
    cost: 3, type: CardType.attack,
    description: '造成 10 点伤害\n获得 2 点力量', damage: 10, strength: 2,
  );

  // ── 技能 (2) ──
  static const fortress = CardData(
    id: 'fortress', name: '壁垒阵地',
    cost: 3, type: CardType.skill,
    description: '获得 25 点格挡\n消耗', block: 25, exhaust: true,
  );

  static const powerOverload = CardData(
    id: 'power_overload', name: '动力过载',
    cost: 3, type: CardType.skill,
    description: '获得 4 点力量\n消耗', strength: 4, exhaust: true,
  );

  // ── 武器 (1) ──
  static const barrett = CardData(
    id: 'barrett', name: '巴雷特 反器材步枪',
    cost: 3, type: CardType.weapon,
    description: '每回合开始\n造成 22 点伤害\n消耗', damage: 22, exhaust: true,
  );

  // ═══════════════════════════════════════════════════════════
  // 特殊机制牌
  // ═══════════════════════════════════════════════════════════
  static const fullScan = CardData(
    id: 'full_scan', name: '终极扫描',
    cost: 3, type: CardType.skill,
    description: '抽 5 张牌\n获得 2 点能量\n消耗', drawCards: 5, energyGain: 2, exhaust: true,
  );

  static const limitBreak = CardData(
    id: 'limit_break', name: '极限突破',
    cost: 3, type: CardType.skill,
    description: '力量翻倍\n抽 2 张牌\n消耗', drawCards: 2, exhaust: true,
  );

  static const inferno = CardData(
    id: 'inferno', name: '炼狱',
    cost: 3, type: CardType.skill,
    description: '敌人灼烧层数翻倍\n消耗', burn: 0, exhaust: true,
  );

  // ═══════════════════════════════════════════════════════════
  // 初始牌组 (10张)
  // ═══════════════════════════════════════════════════════════

  static List<CardData> get startingDeck => [
        slash, slash, slash,          // 3×斩击
        smokeGrenade, smokeGrenade, smokeGrenade, // 3×烟雾弹
        whirlwind,     // 1×旋风斩
        armorPlate,    // 1×防弹插板
        adrenaline,    // 1×肾上腺素
        reconPulse,    // 1×侦察脉冲
      ];

  /// 全部卡牌（奖励池）
  static List<CardData> get allCards => [
        // 0费
        strike, quickReload, fieldMedic, reconPulse,
        kindling, focusRage, evade,
        // 1费 ─ 攻击
        slash, rapidFire, shotgun, whirlwind,
        thunderStrike, shieldBash, smash,
        // 1费 ─ 技能
        flashbang, smokeGrenade, armorPlate, medStim, adrenaline,
        battleCry, expose, barricade,
        // 1费 ─ 武器
        exoskeleton,
        // 2费 ─ 攻击
        tripleShot, snipe, incendiaryShot, blastShot, shockStrike,
        assassinate,
        // 2费 ─ 技能
        jetpack, concreteCover,
        // 2费 ─ 武器
        awm, medDrone,
        // 3费 ─ 攻击
        shockwave, fatalShot, devastationWave, skyFire, berserkRage,
        // 3费 ─ 技能
        fortress, powerOverload, fullScan, limitBreak,
        inferno,
        // 3费 ─ 武器
        barrett,
      ];
}
