import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/material.dart';
import '../models/card_data.dart';
import '../models/game_state.dart';
import '../models/relic_data.dart';
import '../logic/combat_engine.dart';
import '../game/tower_game.dart';
import '../widgets/card_widget.dart';
import '../widgets/player_info.dart';
import '../widgets/relic_bar.dart';
import 'reward_screen.dart';

class CombatScreen extends StatefulWidget {
  final List<RelicData>? relics;
  final VoidCallback? onVictory;

  const CombatScreen({super.key, this.relics, this.onVictory});

  @override
  State<CombatScreen> createState() => _CombatScreenState();
}

class _CombatScreenState extends State<CombatScreen> {
  late GameState _state;
  late TowerGame _flameGame;
  bool _showReward = false;

  @override
  void initState() {
    super.initState();
    _state = CombatEngine.initGame(relics: widget.relics);
    _flameGame = TowerGame(gameState: _state);
  }

  void _playCard(CardData card) {
    setState(() {
      CombatEngine.playCard(_state, card);

      if (card.type == CardType.skill) {
        if (card.block > 0) {
          _flameGame.playPlayerDefend();
        } else {
          _flameGame.playPlayerCast();
        }
      } else if (card.type == CardType.weapon) {
        _flameGame.playPlayerHeavyAttack();
      } else if (card.id == 'fatal_shot' || card.id == 'snipe' || card.id == 'sky_fire') {
        _flameGame.playPlayerHeavyAttack();
      } else {
        _flameGame.playPlayerAttack();
      }

      _flameGame.sync(_state);
    });
  }

  void _endTurn() {
    setState(() {
      CombatEngine.endPlayerTurn(_state);
      _flameGame.sync(_state);
    });
  }

  void _restart() {
    setState(() {
      _state = CombatEngine.initGame(relics: widget.relics);
      _flameGame = TowerGame(gameState: _state);
      _showReward = false;
    });
  }

  void _onRewardChosen() {
    widget.onVictory?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (_showReward) {
      return RewardScreen(onChosen: _onRewardChosen);
    }

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F0F23),
        title: const Text('塔之试炼',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text('回合 ${_state.turnCount}',
                  style: const TextStyle(
                      color: Color(0xFFFFD700),
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── 遗物栏 ──
          if (_state.relics.isNotEmpty)
            RelicBar(relics: _state.relics),

          // ── Flame 战场 ──
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                GameWidget(game: _flameGame),
                if (_state.gameOver) _buildGameOverOverlay(),
              ],
            ),
          ),

          // ── 玩家状态栏 ──
          if (!_state.gameOver)
            PlayerInfo(gameState: _state, onEndTurn: _endTurn),

          // ── 战斗日志 ──
          if (_state.log.isNotEmpty)
            Container(
              height: 26,
              color: const Color(0xFF0D0D1A),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                _state.log.last,
                style: const TextStyle(color: Colors.white54, fontSize: 11),
                overflow: TextOverflow.ellipsis,
              ),
            ),

          // ── 手牌区域 ──
          if (_state.isPlayerTurn && !_state.gameOver) _buildHandArea(),
        ],
      ),
    );
  }

  Widget _buildHandArea() {
    return Container(
      height: 175,
      decoration: const BoxDecoration(
        color: Color(0xFF12122A),
        border: Border(top: BorderSide(color: Color(0xFF2A2A4A), width: 1)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 6),
          Expanded(
            child: _state.hand.isEmpty
                ? const Center(
                    child: Text('手中无牌', style: TextStyle(color: Colors.white38)))
                : ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: _state.hand
                        .map((card) => CardWidget(
                              card: card,
                              gameState: _state,
                              onTap: () => _playCard(card),
                            ))
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameOverOverlay() {
    final won = _state.playerWon;
    return Container(
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.symmetric(horizontal: 60, vertical: 40),
      decoration: BoxDecoration(
        color: const Color(0xEE1A1A2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: won ? const Color(0xFF4ECCA3) : const Color(0xFFE94560),
            width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            won ? Icons.emoji_events : Icons.heart_broken,
            color: won ? const Color(0xFFFFD700) : const Color(0xFFE94560),
            size: 48,
          ),
          const SizedBox(height: 12),
          Text(
            won ? '战斗胜利！' : '战斗失败',
            style: TextStyle(
                color: won ? const Color(0xFF4ECCA3) : const Color(0xFFE94560),
                fontSize: 24,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            won ? '你击败了所有敌人！' : '你被击败了...',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 20),
          if (won)
            ElevatedButton.icon(
              onPressed: () => setState(() => _showReward = true),
              icon: const Icon(Icons.star),
              label: const Text('选择奖励'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                foregroundColor: Colors.black87,
              ),
            )
          else
            ElevatedButton.icon(
              onPressed: _restart,
              icon: const Icon(Icons.replay),
              label: const Text('再来一局'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B6B93),
                foregroundColor: Colors.white,
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
