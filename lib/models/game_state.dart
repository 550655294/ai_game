import 'card_data.dart';
import 'enemy_data.dart';
import 'relic_data.dart';
import '../logic/relic_hooks.dart';

/// 游戏整体状态
class GameState {
  // ── 玩家属性 ──
  int playerHp;
  int playerMaxHp;
  int playerBlock;
  int energy;
  int maxEnergy;
  int playerStrength; // 力量（每点+1伤害）

  // ── 持续能力效果 ──
  int powerBlockPerTurn; // 每回合自动获得格挡（防爆盾等）
  int powerDamagePerTurn; // 每回合自动对敌伤害（刀片刺网等）
  int powerHealPerTurn; // 每回合自动回血（治疗无人机等）

  // ── 牌堆系统 ──
  List<CardData> drawPile; // 抽牌堆
  List<CardData> hand; // 手牌
  List<CardData> discardPile; // 弃牌堆
  List<CardData> exhaustPile; // 消耗牌堆

  // ── 敌人 ──
  List<EnemyInstance> enemies;

  // ── 回合 ──
  bool isPlayerTurn;
  int turnCount;
  bool gameOver;
  bool playerWon;

  // ── 战斗日志 ──
  List<String> log; // 最近操作的文字说明

  // ── 遗物系统 ──
  List<RelicData> relics;
  RelicHookSystem? hookSystem;
  int gold;
  int floor;
  int maxHandSize;
  int _pendingDraws; // 钩子系统排队的抽牌数

  GameState({
    required this.playerHp,
    required this.playerMaxHp,
    this.playerBlock = 0,
    required this.energy,
    required this.maxEnergy,
    required this.drawPile,
    List<CardData>? hand,
    List<CardData>? discardPile,
    required this.enemies,
    this.isPlayerTurn = true,
    this.turnCount = 1,
    this.gameOver = false,
    this.playerWon = false,
    List<String>? log,
    this.playerStrength = 0,
    this.powerBlockPerTurn = 0,
    this.powerDamagePerTurn = 0,
    this.powerHealPerTurn = 0,
    List<RelicData>? relics,
    this.gold = 100,
    this.floor = 1,
    this.maxHandSize = 10,
  })  : exhaustPile = [],
        hand = hand ?? [],
        discardPile = discardPile ?? [],
        log = log ?? [],
        relics = relics ?? [],
        _pendingDraws = 0;

  /// 添加日志
  void addLog(String message) {
    log.add(message);
    if (log.length > 30) {
      log.removeAt(0);
    }
  }

  /// 获取存活敌人
  List<EnemyInstance> get aliveEnemies =>
      enemies.where((e) => !e.isDead).toList();

  /// 手牌中可打出的牌（能量足够 + 有有效目标）
  List<CardData> get playableCards {
    if (energy <= 0) return [];
    return hand.where((card) {
      if (card.cost > energy) return false;
      if (card.type == CardType.attack && aliveEnemies.isEmpty) return false;
      return true;
    }).toList();
  }

  /// 增加排队抽牌数（供钩子系统使用）
  void addPendingDraws(int count) {
    _pendingDraws += count;
  }

  /// 取出排队的抽牌请求
  int consumePendingDraws() {
    int d = _pendingDraws;
    _pendingDraws = 0;
    return d;
  }

  /// 初始化钩子系统
  void initHookSystem() {
    hookSystem = RelicHookSystem(relics);
    hookSystem!.resetForBattle();
  }
}
