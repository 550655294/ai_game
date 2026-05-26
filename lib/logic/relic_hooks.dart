import '../models/relic_data.dart';
import '../models/game_state.dart';
import '../models/card_data.dart';
import '../models/enemy_data.dart';

/// 遗物钩子系统 — 在战斗引擎的8个关键点触发遗物效果
class RelicHookSystem {
  final List<RelicData> relics;
  int _extraEnergyNextTurn = 0;
  int _cardsPlayedThisTurn = 0;
  final Map<String, int> _perTurnCounts = {}; // relicId -> times triggered this turn

  RelicHookSystem(this.relics);

  void resetForBattle() {
    _extraEnergyNextTurn = 0;
    _cardsPlayedThisTurn = 0;
    _perTurnCounts.clear();
  }

  void resetForTurn() {
    _cardsPlayedThisTurn = 0;
    _perTurnCounts.clear();
  }

  int get cardsPlayedThisTurn => _cardsPlayedThisTurn;
  void cardPlayed() => _cardsPlayedThisTurn++;

  // ── 钩子入口 ──

  void onBattleStart(GameState state) {
    for (final relic in relics) {
      for (final eff in relic.effects) {
        if (eff.hook == RelicHook.onBattleStart) _apply(state, relic, eff);
      }
      // Boss遗物代价
      if (relic.downside != null && relic.downside!.hook == RelicHook.onBattleStart) {
        _apply(state, relic, relic.downside!);
      }
    }
  }

  void onRoundStart(GameState state) {
    // apply accumulated extra energy
    if (_extraEnergyNextTurn > 0) {
      state.energy += _extraEnergyNextTurn;
      state.addLog('[遗物] 下回合+${_extraEnergyNextTurn}能量');
      _extraEnergyNextTurn = 0;
    }
    for (final relic in relics) {
      for (final eff in relic.effects) {
        if (eff.hook != RelicHook.onRoundStart) continue;
        // condition checks
        if (eff.condition == 'empty_hand' && state.hand.isNotEmpty) continue;
        if (eff.condition == 'low_hp' && state.playerHp > state.playerMaxHp / 2) continue;
        if (eff.condition == 'no_block' && state.playerBlock > 0) continue;
        if (eff.condition == 'early_turns' && state.turnCount > 3) continue;
        _apply(state, relic, eff);
      }
      // Boss downside on round start
      if (relic.downside != null && relic.downside!.hook == RelicHook.onRoundStart) {
        _apply(state, relic, relic.downside!);
      }
    }
  }

  void onRoundEnd(GameState state) {
    for (final relic in relics) {
      for (final eff in relic.effects) {
        if (eff.hook == RelicHook.onRoundEnd) _apply(state, relic, eff);
      }
    }
  }

  void onCardPlayed(GameState state, CardData card) {
    _cardsPlayedThisTurn++;
    for (final relic in relics) {
      for (final eff in relic.effects) {
        if (eff.hook != RelicHook.onCardPlayed) continue;
        // filter by card type
        if (eff.cardTypeFilter != null) {
          if (eff.cardTypeFilter == 'attack' && card.type != CardType.attack) continue;
          if (eff.cardTypeFilter == 'skill' && card.type != CardType.skill) continue;
        }
        // per-turn limit
        if (eff.limitPerTurn != null) {
          int used = _perTurnCounts[relic.id + eff.effectType] ?? 0;
          if (used >= eff.limitPerTurn!) continue;
          _perTurnCounts[relic.id + eff.effectType] = used + 1;
        }
        _apply(state, relic, eff);
      }
    }
  }

  void onDealDamage(GameState state, EnemyInstance target) {
    for (final relic in relics) {
      for (final eff in relic.effects) {
        if (eff.hook != RelicHook.onDealDamage) continue;
        _applyOnTarget(state, relic, eff, target);
      }
    }
  }

  void onTakeDamage(GameState state, int damage) {
    if (damage <= 0) return;
    for (final relic in relics) {
      for (final eff in relic.effects) {
        if (eff.hook != RelicHook.onTakeDamage) continue;
        // flight recorder condition: >4 damage
        if (eff.condition == 'big_hit' && damage < 4) continue;
        _apply(state, relic, eff);
      }
    }
  }

  void onEnemyKilled(GameState state) {
    for (final relic in relics) {
      for (final eff in relic.effects) {
        if (eff.hook == RelicHook.onEnemyKilled) _apply(state, relic, eff);
      }
    }
  }

  void onGainBlock(GameState state, int amount) {
    if (amount <= 0) return;
    for (final relic in relics) {
      for (final eff in relic.effects) {
        if (eff.hook == RelicHook.onGainBlock) _apply(state, relic, eff);
      }
    }
  }

  void onHeal(GameState state, int amount) {
    if (amount <= 0) return;
    for (final relic in relics) {
      for (final eff in relic.effects) {
        if (eff.hook == RelicHook.onHeal) _apply(state, relic, eff);
      }
    }
  }

  void onOutOfEnergy(GameState state) {
    for (final relic in relics) {
      for (final eff in relic.effects) {
        if (eff.hook == RelicHook.onOutOfEnergy) _apply(state, relic, eff);
      }
    }
  }

  // ── 效果应用 ──

  void _apply(GameState state, RelicData relic, RelicEffect effect) {
    void log(String msg) { state.addLog('[${relic.name}] $msg'); }

    switch (effect.effectType) {
      case 'strength':
        state.playerStrength += effect.value;
        log('获得${effect.value}点力量(当前:${state.playerStrength})');
        break;
      case 'block':
        state.playerBlock += effect.value;
        log('获得${effect.value}点格挡');
        break;
      case 'heal':
        if (effect.value < 0) {
          state.playerHp += effect.value;
          if (state.playerHp < 0) state.playerHp = 0;
          log('失去${-effect.value}HP');
        } else {
          int actualHeal = effect.value;
          // ocean tear: +50% heal
          for (final r in relics) {
            for (final e in r.effects) {
              if (e.hook == RelicHook.onHeal && e.effectType == 'heal' && e.value > 0 && r.id != relic.id) {
                actualHeal = (actualHeal * (100 + e.value) / 100).round();
              }
            }
          }
          int healed = (state.playerHp + actualHeal).clamp(0, state.playerMaxHp) - state.playerHp;
          state.playerHp += healed;
          if (healed > 0) log('回复${healed}HP');
        }
        break;
      case 'draw':
        // will be handled by CombatEngine.drawCards
        // we store the draw request on state for the engine to pick up
        state.addPendingDraws(effect.value);
        break;
      case 'energy':
        state.energy += effect.value;
        if (state.energy < 0) state.energy = 0;
        log('${effect.value > 0 ? "获得" : "减少"}${effect.value.abs()}点能量');
        break;
      case 'damage':
        if (state.aliveEnemies.isNotEmpty) {
          var target = state.aliveEnemies.first;
          int dmg = effect.value;
          // pierce effect from another relic during onDealDamage
          int dealt = target.takeDamage(dmg);
          log('对${target.name}造成${dealt}点伤害');
        }
        break;
      case 'burn':
        if (state.aliveEnemies.isNotEmpty) {
          state.aliveEnemies.first.burn += effect.value;
          log('施加${effect.value}层灼烧');
        }
        break;
      case 'vulnerable':
        if (state.aliveEnemies.isNotEmpty) {
          state.aliveEnemies.first.vulnerable += effect.value;
          log('施加${effect.value}层易伤');
        }
        break;
      case 'weak':
        if (state.aliveEnemies.isNotEmpty) {
          state.aliveEnemies.first.weak += effect.value;
          log('施加${effect.value}层虚弱');
        }
        break;
      case 'gold':
        state.gold += effect.value;
        log('获得${effect.value}金币(余额:${state.gold})');
        break;
      case 'max_hp':
        state.playerMaxHp += effect.value;
        state.playerHp += effect.value; // also heal
        if (state.playerHp > state.playerMaxHp) state.playerHp = state.playerMaxHp;
        log('最大HP${effect.value > 0 ? "+" : ""}${effect.value}(当前:${state.playerHp}/${state.playerMaxHp})');
        break;
      case 'max_energy':
        state.maxEnergy += effect.value;
        log('最大能量+${effect.value}');
        break;
      case 'hand_size':
        // stored separately, handled by draw system
        log('手牌上限${effect.value > 0 ? "+" : ""}${effect.value}');
        break;
      case 'pierce':
        // handled during onDealDamage - stored as context
        break;
      default:
        break;
    }
  }

  void _applyOnTarget(GameState state, RelicData relic, RelicEffect effect, EnemyInstance target) {
    void log(String msg) { state.addLog('[${relic.name}] $msg'); }
    switch (effect.effectType) {
      case 'damage':
        int dmg = effect.value;
        // pierce: reduce target block before damage
        int pierceTotal = 0;
        for (final r in relics) {
          for (final e in r.effects) {
            if (e.hook == RelicHook.onDealDamage && e.effectType == 'pierce') {
              pierceTotal += e.value;
            }
          }
        }
        int effectiveBlock = target.block;
        if (pierceTotal > 0) {
          int pierced = pierceTotal > effectiveBlock ? effectiveBlock : pierceTotal;
          target.block -= pierced;
          log('无视${pierced}点格挡');
        }
        int dealt = target.takeDamage(dmg);
        log('额外造成${dealt}点伤害');
        break;
      case 'burn':
        target.burn += effect.value;
        log('施加${effect.value}层灼烧');
        break;
      default:
        _apply(state, relic, effect);
    }
  }
}
