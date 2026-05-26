import 'package:flutter/material.dart';
import '../models/game_state.dart';

class PlayerInfo extends StatelessWidget {
  final GameState gameState;
  final VoidCallback onEndTurn;

  const PlayerInfo({
    super.key,
    required this.gameState,
    required this.onEndTurn,
  });

  @override
  Widget build(BuildContext context) {
    final hpRatio = gameState.playerHp / gameState.playerMaxHp;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFF12122A),
        border: Border(top: BorderSide(color: Color(0xFF2A2A4A), width: 1)),
      ),
      child: Row(
        children: [
          // HP bar
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('❤️ 生命', style: TextStyle(color: Colors.white70, fontSize: 10)),
                const SizedBox(height: 3),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SizedBox(
                    height: 16,
                    child: Stack(
                      children: [
                        Container(color: Colors.grey.shade800),
                        AnimatedFractionallySizedBox(
                          duration: const Duration(milliseconds: 300),
                          widthFactor: hpRatio,
                          child: Container(
                            color: hpRatio > 0.5 ? const Color(0xFF4ECCA3) : const Color(0xFFE94560),
                          ),
                        ),
                        Center(
                          child: Text(
                            '${gameState.playerHp} / ${gameState.playerMaxHp}',
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // Block
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: gameState.playerBlock > 0 ? const Color(0xFF1B3A5C) : Colors.black26,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.shield, color: Color(0xFF7BC8F6), size: 18),
              const SizedBox(width: 4),
              Text('${gameState.playerBlock}', style: const TextStyle(color: Color(0xFF7BC8F6), fontSize: 17, fontWeight: FontWeight.bold)),
            ]),
          ),
          const SizedBox(width: 16),

          // Energy
          ...List.generate(gameState.maxEnergy, (i) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(
              Icons.bolt,
              color: i < gameState.energy ? const Color(0xFFFFD700) : Colors.grey.shade700,
              size: 22,
            ),
          )),

          const Spacer(),

          // Deck counts
          _DeckCount(icon: Icons.inbox, label: '牌堆', count: gameState.drawPile.length),
          const SizedBox(width: 10),
          _DeckCount(icon: Icons.replay, label: '弃牌', count: gameState.discardPile.length),

          const SizedBox(width: 16),

          // End Turn Button
          ElevatedButton.icon(
            onPressed: onEndTurn,
            icon: const Icon(Icons.skip_next, size: 20),
            label: const Text('结束回合', style: TextStyle(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE94560),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeckCount extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  const _DeckCount({required this.icon, required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white54, size: 18),
        Text('$label: $count', style: const TextStyle(color: Colors.white54, fontSize: 10)),
      ],
    );
  }
}
