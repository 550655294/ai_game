import 'package:flutter/material.dart';
import '../models/relic_data.dart';

/// 战斗界面顶部遗物横排展示栏
class RelicBar extends StatelessWidget {
  final List<RelicData> relics;
  final VoidCallback? onTap;

  const RelicBar({super.key, required this.relics, this.onTap});

  Color _rarityColor(Rarity r) {
    switch (r) {
      case Rarity.common: return Colors.grey.shade400;
      case Rarity.uncommon: return Colors.blue.shade300;
      case Rarity.rare: return Colors.amber.shade400;
      case Rarity.boss: return Colors.red.shade400;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (relics.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        itemCount: relics.length,
        itemBuilder: (context, index) {
          final relic = relics[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Tooltip(
              message: '${relic.name}\n${relic.description}',
              child: GestureDetector(
                onTap: onTap,
                child: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: _rarityColor(relic.rarity), width: 2),
                    color: Colors.black54,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.asset(relic.spritePath, fit: BoxFit.contain, errorBuilder: (_, __, ___) =>
                      Icon(Icons.diamond, color: _rarityColor(relic.rarity), size: 20)),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
