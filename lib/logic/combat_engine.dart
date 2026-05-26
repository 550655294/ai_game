import 'dart:math';
import '../models/card_data.dart';
import '../models/enemy_data.dart';
import '../models/game_state.dart';
import '../models/relic_data.dart';

/// 战斗引擎 —— 支持力量/易伤/虚弱/灼烧/眩晕/AOE/抽牌/能量/治疗/消耗/保留等全部机制
class CombatEngine {
  static final _rng = Random();

  /// 洗牌（Fisher-Yates）
  static void shuffle(List list) {
    for (int i = list.length - 1; i > 0; i--) {
      int j = _rng.nextInt(i + 1);
      var tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
  }

  /// 初始化新游戏（带遗物）
  static GameState initGame({List<RelicData>? relics}) {
    final deck = List<CardData>.from(CardLibrary.startingDeck);
    shuffle(deck);

    final state = GameState(
      playerHp: 70,
      playerMaxHp: 70,
      energy: 3,
      maxEnergy: 3,
      drawPile: deck,
      enemies: [
        EnemyInstance(template: EnemyLibrary.slimeBoss),
      ],
      relics: relics ?? [],
    );
    state.initHookSystem();
    state.hookSystem?.onBattleStart(state);

    drawCards(state, 5);
    return state;
  }

  /// 抽 N 张牌（牌堆不够时洗入弃牌堆）
  static void drawCards(GameState state, int count) {
    for (int i = 0; i < count; i++) {
      if (state.drawPile.isEmpty) {
        if (state.discardPile.isEmpty) break; // 无牌可抽
        state.drawPile.addAll(state.discardPile);
        state.discardPile.clear();
        shuffle(state.drawPile);
      }
      state.hand.add(state.drawPile.removeLast());
    }
  }

  /// 开始玩家回合
  static void startPlayerTurn(GameState state) {
    state.playerBlock = 0; // 格挡重置
    state.energy = state.maxEnergy;
    state.turnCount++;
    state.addLog('── 第 ${state.turnCount} 回合 ──');

    // ── 遗物: 回合开始 ──
    state.hookSystem?.onRoundStart(state);
    // 处理遗物排队的抽牌
    int pending = state.consumePendingDraws();
    if (pending > 0) drawCards(state, pending);

    // ── 持续能力效果 ──
    if (state.powerBlockPerTurn > 0) {
      state.playerBlock += state.powerBlockPerTurn;
      state.addLog('装备: 获得 ${state.powerBlockPerTurn} 点格挡');
    }
    if (state.powerDamagePerTurn > 0) {
      final target = state.aliveEnemies.isNotEmpty ? state.aliveEnemies.first : null;
      if (target != null) {
        final dealt = target.takeDamage(state.powerDamagePerTurn);
        state.addLog('装备: 对 ${target.name} 造成 $dealt 点伤害');
      }
    }
    if (state.powerHealPerTurn > 0) {
      final healed = (state.playerHp + state.powerHealPerTurn)
          .clamp(0, state.playerMaxHp) - state.playerHp;
      state.playerHp += healed;
      if (healed > 0) state.addLog('装备: 回复 $healed 点生命');
    }

    drawCards(state, 5);
    state.addLog('抽了 5 张牌');
    if (state.playerStrength > 0) {
      state.addLog('当前力量: ${state.playerStrength}');
    }
  }

  /// 打出一张手牌
  /// 返回 null 表示成功，否则返回错误信息
  static String? playCard(GameState state, CardData card) {
    if (!state.hand.contains(card)) return '这张牌不在手中';
    if (state.energy < card.cost) return '能量不足';

    // 攻击牌需要目标（武器牌的 damage 是持续效果，不需要目标）
    final needsTarget = card.type == CardType.attack ||
        (card.damage > 0 && card.type != CardType.weapon) ||
        card.burn > 0;
    if (needsTarget) {
      if (state.aliveEnemies.isEmpty) return '没有可攻击的目标';
    }

    // ── Boss遗物检查: 暗星燃料每回合限3张 ──
    final maxCards = state.relics.any((r) => r.id == 'r_dark_star') ? 3 : 999;
    if (state.hookSystem != null && state.hookSystem!.cardsPlayedThisTurn >= maxCards) {
      return '暗星燃料: 每回合只能出$maxCards张牌';
    }

    // ── 记录伤害前敌人生存状态 ──
    final enemiesBefore = state.aliveEnemies.toList();
    int hpBefore = state.playerHp;

    // ── 消耗能量 ──
    state.energy -= card.cost;

    // ══════════════════════════════════════
    // 攻击效果（武器牌的 damage 走持续效果，不在此处直接攻击）
    // ══════════════════════════════════════
    if (card.damage > 0 && card.type != CardType.weapon) {
      _applyDamage(state, card);
    }

    // ══════════════════════════════════════
    // 格挡
    // ══════════════════════════════════════
    if (card.block > 0) {
      state.playerBlock += card.block;
      state.addLog('${card.name}: 获得 ${card.block} 点格挡');
    }

    // ══════════════════════════════════════
    // 力量
    // ══════════════════════════════════════
    if (card.strength > 0) {
      state.playerStrength += card.strength;
      state.addLog('${card.name}: 获得 ${card.strength} 点力量（当前: ${state.playerStrength}）');
    }

    // ══════════════════════════════════════
    // 力量翻倍（极限突破）
    // ══════════════════════════════════════
    if (card.id == 'limit_break') {
      final old = state.playerStrength;
      state.playerStrength *= 2;
      state.addLog('${card.name}: 力量翻倍！$old → ${state.playerStrength}');
    }

    // ══════════════════════════════════════
    // 灼烧翻倍（炼狱）
    // ══════════════════════════════════════
    if (card.id == 'inferno') {
      for (final enemy in state.aliveEnemies) {
        if (enemy.burn > 0) {
          final old = enemy.burn;
          enemy.burn *= 2;
          state.addLog('炼狱: ${enemy.name} 灼烧 $old → ${enemy.burn} 层');
        }
      }
    }

    // ══════════════════════════════════════
    // 抽牌
    // ══════════════════════════════════════
    if (card.drawCards > 0) {
      drawCards(state, card.drawCards);
      state.addLog('${card.name}: 抽了 ${card.drawCards} 张牌');
    }

    // ══════════════════════════════════════
    // 能量获取
    // ══════════════════════════════════════
    if (card.energyGain > 0) {
      state.energy += card.energyGain;
      state.addLog('${card.name}: 获得 ${card.energyGain} 点能量');
    }

    // ══════════════════════════════════════
    // 治疗
    // ══════════════════════════════════════
    if (card.heal > 0) {
      final healed = (state.playerHp + card.heal)
          .clamp(0, state.playerMaxHp) - state.playerHp;
      state.playerHp += healed;
      state.addLog('${card.name}: 回复 $healed 点生命');
    }

    // ══════════════════════════════════════
    // 负面效果（对敌人）
    // ══════════════════════════════════════
    if (card.vulnerable > 0 || card.weak > 0 || card.burn > 0 || card.stun) {
      _applyDebuffs(state, card);
    }

    // ══════════════════════════════════════
    // 武器牌持续效果
    // ══════════════════════════════════════
    if (card.type == CardType.weapon) {
      _applyWeaponEffect(state, card);
    }

    // ══════════════════════════════════════
    // 遗物钩子: 出牌后、造成伤害、击杀、格挡、治疗
    // ══════════════════════════════════════
    state.hookSystem?.onCardPlayed(state, card);
    // 伤害钩子: 对每个受伤的敌人触发
    if (card.damage > 0 && card.type != CardType.weapon) {
      for (final enemy in enemiesBefore.where((e) => e.block > 0 || e.currentHp > 0)) {
        state.hookSystem?.onDealDamage(state, enemy);
      }
    }
    // 格挡钩子
    if (card.block > 0) {
      state.hookSystem?.onGainBlock(state, card.block);
    }
    // 治疗钩子
    if (card.heal > 0) {
      int healed = state.playerHp - hpBefore;
      if (healed > 0) state.hookSystem?.onHeal(state, healed);
    }
    // 击杀钩子: 对比前后存活敌人
    for (final enemy in enemiesBefore) {
      if (enemy.isDead && !state.aliveEnemies.contains(enemy)) {
        state.hookSystem?.onEnemyKilled(state);
      }
    }
    // 能量耗尽钩子
    if (state.energy <= 0) {
      state.hookSystem?.onOutOfEnergy(state);
    }

    // ══════════════════════════════════════
    // 手牌移除
    // ══════════════════════════════════════
    state.hand.remove(card);
    if (card.exhaust) {
      state.exhaustPile.add(card);
      state.addLog('${card.name} 被消耗');
    } else {
      state.discardPile.add(card);
    }

    _checkWin(state);
    return null;
  }

  /// 应用伤害（支持力量/AOE/多段）
  static void _applyDamage(GameState state, CardData card) {
    final targets = card.aoe
        ? state.aliveEnemies.toList()
        : [state.aliveEnemies.first];
    if (targets.isEmpty) return;

    for (final target in targets) {
      int totalDealt = 0;
      for (int i = 0; i < card.hitCount; i++) {
        // 力量加成伤害
        final effectiveDmg = card.damage + state.playerStrength;
        totalDealt += target.takeDamage(effectiveDmg);
      }

      if (card.hitCount == 1) {
        final bonus = state.playerStrength > 0 ? ' (+${state.playerStrength}力量)' : '';
        state.addLog('${card.name}: 对 ${target.name} 造成 $totalDealt 点伤害$bonus');
      } else {
        final bonus = state.playerStrength > 0 ? ' (+力量加成)' : '';
        state.addLog('${card.name}: ${card.hitCount}×${card.damage} → ${target.name} 受到 $totalDealt 点伤害$bonus');
      }
    }
  }

  /// 应用负面效果
  static void _applyDebuffs(GameState state, CardData card) {
    final targets = card.aoe
        ? state.aliveEnemies.toList()
        : [state.aliveEnemies.first];

    for (final target in targets) {
      final parts = <String>[];

      if (card.vulnerable > 0) {
        target.vulnerable += card.vulnerable;
        parts.add('${card.vulnerable} 层易伤');
      }
      if (card.weak > 0) {
        target.weak += card.weak;
        parts.add('${card.weak} 层虚弱');
      }
      if (card.burn > 0) {
        target.burn += card.burn;
        parts.add('${card.burn} 层灼烧');
      }
      if (card.stun) {
        target.stunned = true;
        parts.add('眩晕');
      }

      if (parts.isNotEmpty) {
        final prefix = targets.length > 1 ? '${target.name}: ' : '';
        state.addLog('${card.name}: $prefix施加 ${parts.join('、')}');
      }
    }
  }

  /// 应用武器牌持续效果
  static void _applyWeaponEffect(GameState state, CardData card) {
    if (card.block > 0) {
      state.powerBlockPerTurn += card.block;
      state.addLog('装备激活: 每回合获得 ${state.powerBlockPerTurn} 点格挡');
    }
    if (card.damage > 0 && card.type == CardType.weapon) {
      final perTurn = card.damage * card.hitCount;
      state.powerDamagePerTurn += perTurn;
      state.addLog('武器部署: 每回合自动造成 $perTurn 点伤害');
    }
    if (card.heal > 0) {
      state.powerHealPerTurn += card.heal;
      state.addLog('装备激活: 每回合回复 ${state.powerHealPerTurn} 点生命');
    }
  }

  /// 结束玩家回合 → 敌人行动
  static void endPlayerTurn(GameState state) {
    state.isPlayerTurn = false;
    state.addLog('── 结束回合 ──');

    // ── 遗物: 回合结束 ──
    state.hookSystem?.onRoundEnd(state);
    int pending = state.consumePendingDraws();
    if (pending > 0) drawCards(state, pending);

    // ── 处理手牌：保留牌留在手中，其余弃掉 ──
    final toDiscard = <CardData>[];
    for (final card in List<CardData>.from(state.hand)) {
      if (card.retain) continue;
      toDiscard.add(card);
      state.hand.remove(card);
    }
    state.discardPile.addAll(toDiscard);
    if (toDiscard.isNotEmpty) {
      state.addLog('弃掉 ${toDiscard.length} 张牌');
    }
    if (state.hand.isNotEmpty) {
      state.addLog('保留了 ${state.hand.length} 张牌');
    }

    // ── 每个存活敌人行动 ──
    for (final enemy in state.aliveEnemies.toList()) {
      if (enemy.isDead) continue;

      // ── 眩晕：跳过行动 ──
      if (enemy.stunned) {
        enemy.stunned = false;
        state.addLog('${enemy.name} 被眩晕，跳过行动');
        enemy.advanceAction();
        continue;
      }

      final action = enemy.currentAction;
      final weakNote = enemy.weak > 0 ? ' [虚弱]' : '';
      state.addLog('${enemy.name} 准备行动: ${action.intent.description}$weakNote');

      switch (action.intent.type) {
        case EnemyIntentType.attack:
          // 虚弱：伤害-25%
          int rawDamage = action.damage;
          if (enemy.weak > 0) {
            rawDamage = (rawDamage * 0.75).round();
            enemy.weak--;
          }
          int remaining = rawDamage;
          if (state.playerBlock > 0) {
            final blocked = state.playerBlock >= remaining ? remaining : state.playerBlock;
            state.playerBlock -= blocked;
            remaining -= blocked;
            if (blocked > 0) {
              state.addLog('格挡吸收了 $blocked 点伤害');
            }
          }
          if (remaining > 0) {
            state.playerHp -= remaining;
            state.addLog('${enemy.name} 造成 $remaining 点伤害');
            // 遗物: 受到伤害
            state.hookSystem?.onTakeDamage(state, remaining);
          }
          break;

        case EnemyIntentType.defend:
          enemy.block += action.block;
          state.addLog('${enemy.name} 获得 ${action.block} 点格挡');
          break;
      }

      enemy.advanceAction();

      // ── 灼烧伤害（敌人行动后触发） ──
      if (enemy.burn > 0) {
        final burnDmg = enemy.applyBurn();
        if (burnDmg > 0) {
          state.addLog('🔥 灼烧对 ${enemy.name} 造成 $burnDmg 点伤害');
        }
      }
    }

    _checkLose(state);

    // ── 如果没有结束，开始新回合 ──
    if (!state.gameOver) {
      state.isPlayerTurn = true;
      startPlayerTurn(state);
    }
  }

  /// 检查胜利条件
  static void _checkWin(GameState state) {
    if (state.aliveEnemies.isEmpty) {
      state.gameOver = true;
      state.playerWon = true;
      state.addLog('🎉 胜利！所有敌人已被消灭！');
    }
  }

  /// 检查失败条件
  static void _checkLose(GameState state) {
    if (state.playerHp <= 0) {
      state.playerHp = 0;
      state.gameOver = true;
      state.playerWon = false;
      state.addLog('💀 失败...你被击败了');
    }
  }
}
