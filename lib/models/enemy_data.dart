/// 敌人意图类型
enum EnemyIntentType { attack, defend }

/// 敌人意图（显示给玩家看的信息）
class EnemyIntent {
  final EnemyIntentType type;
  final String description;
  final int value; // 伤害值或格挡值

  const EnemyIntent({
    required this.type,
    required this.description,
    this.value = 0,
  });
}

/// 敌人的一个行动
class EnemyAction {
  final EnemyIntent intent;
  final int damage;
  final int block;

  const EnemyAction({
    required this.intent,
    this.damage = 0,
    this.block = 0,
  });
}

/// 敌人的模板/配置
class EnemyTemplate {
  final String id;
  final String name;
  final int maxHp;
  final String spriteName; // 精灵表文件名（assets/sprites/enemies/ 下）
  final List<EnemyAction> actionPattern; // 行动模式（循环）

  const EnemyTemplate({
    required this.id,
    required this.name,
    required this.maxHp,
    required this.spriteName,
    required this.actionPattern,
  });
}

/// 战斗中的敌人实例（包含运行时状态）
class EnemyInstance {
  final EnemyTemplate template;
  int currentHp;
  int block;
  int actionIndex; // 当前行动模式索引
  bool isDead;

  // ── 负面状态 ──
  int vulnerable; // 易伤层数（每层使受伤×1.5，受伤后消耗1层）
  int weak; // 虚弱层数（每层使造成伤害-25%，攻击后消耗1层）
  int burn; // 灼烧层数（回合结束扣血，每回合-1层）
  bool stunned; // 眩晕（跳过下回合行动）

  EnemyInstance({
    required this.template,
    int? currentHp,
    this.block = 0,
    this.actionIndex = 0,
    this.isDead = false,
    this.vulnerable = 0,
    this.weak = 0,
    this.burn = 0,
    this.stunned = false,
  }) : currentHp = currentHp ?? template.maxHp;

  String get name => template.name;
  int get maxHp => template.maxHp;

  /// 获取当前意图（即将执行的行动）
  EnemyIntent get currentIntent =>
      template.actionPattern[actionIndex % template.actionPattern.length].intent;

  /// 获取当前行动
  EnemyAction get currentAction =>
      template.actionPattern[actionIndex % template.actionPattern.length];

  /// 推进到下一个行动（循环）
  void advanceAction() {
    actionIndex = (actionIndex + 1) % template.actionPattern.length;
  }

  /// 受到伤害（先扣格挡，再扣HP；考虑易伤）
  int takeDamage(int amount) {
    if (isDead || amount <= 0) return 0;

    // 易伤：伤害 ×1.5
    int effectiveAmount = amount;
    if (vulnerable > 0) {
      effectiveAmount = (amount * 1.5).round();
      vulnerable--;
    }

    int actualDamage = 0;

    // 先扣格挡
    if (block > 0) {
      if (block >= effectiveAmount) {
        block -= effectiveAmount;
        return 0; // 格挡完全吸收
      } else {
        actualDamage = effectiveAmount - block;
        block = 0;
      }
    } else {
      actualDamage = effectiveAmount;
    }

    currentHp -= actualDamage;
    if (currentHp <= 0) {
      currentHp = 0;
      isDead = true;
    }

    return actualDamage;
  }

  /// 执行灼烧伤害
  int applyBurn() {
    if (isDead || burn <= 0) return 0;
    final dmg = burn;
    currentHp -= dmg;
    burn = (burn - 1).clamp(0, 999);
    if (currentHp <= 0) {
      currentHp = 0;
      isDead = true;
    }
    return dmg;
  }
}

/// 敌人模板库
class EnemyLibrary {
  static final slime = EnemyTemplate(
    id: 'slime',
    name: '史莱姆',
    maxHp: 24,
    spriteName: 'adventurer.png',
    actionPattern: const [
      EnemyAction(intent: EnemyIntent(type: EnemyIntentType.attack, description: '攻击', value: 7), damage: 7),
      EnemyAction(intent: EnemyIntent(type: EnemyIntentType.attack, description: '攻击', value: 7), damage: 7),
      EnemyAction(intent: EnemyIntent(type: EnemyIntentType.defend, description: '防御', value: 5), block: 5),
    ],
  );

  static final slimeBoss = EnemyTemplate(
    id: 'slime_boss',
    name: '史莱姆王',
    maxHp: 52,
    spriteName: 'fire_knight.png',
    actionPattern: const [
      EnemyAction(intent: EnemyIntent(type: EnemyIntentType.attack, description: '猛撞', value: 15), damage: 15),
      EnemyAction(intent: EnemyIntent(type: EnemyIntentType.attack, description: '连击', value: 8), damage: 8),
      EnemyAction(intent: EnemyIntent(type: EnemyIntentType.defend, description: '硬化', value: 12), block: 12),
    ],
  );
}
