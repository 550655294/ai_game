import 'package:flutter/material.dart';
import '../models/relic_data.dart';
import '../models/relic_library.dart';
import 'dart:math';

/// 战斗奖励弹窗 — 3选1遗物
class RewardScreen extends StatefulWidget {
  final VoidCallback onChosen;

  const RewardScreen({super.key, required this.onChosen});

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen> {
  late List<RelicData> _choices;
  bool _chosen = false;
  static final _rng = Random();

  @override
  void initState() {
    super.initState();
    _generateChoices();
  }

  void _generateChoices() {
    final pool = <RelicData>[];
    // 随机组合: 优先从各池抽取
    final roll = _rng.nextDouble();
    if (roll < 0.10) {
      // 10% 出现金色
      pool.addAll([...RelicLibrary.rarePool, ...RelicLibrary.uncommonPool, ...RelicLibrary.commonPool]);
    } else if (roll < 0.35) {
      pool.addAll([...RelicLibrary.uncommonPool, ...RelicLibrary.commonPool]);
    } else {
      pool.addAll(RelicLibrary.commonPool);
    }
    pool.shuffle(_rng);
    _choices = pool.take(3).toList();
  }

  Color _rarityColor(Rarity r) {
    switch (r) {
      case Rarity.common: return Colors.grey;
      case Rarity.uncommon: return Colors.blue;
      case Rarity.rare: return Colors.amber;
      case Rarity.boss: return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            Text('选择一件遗物', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.amber.shade200)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _choices.map((relic) => _buildChoice(relic)).toList(),
            ),
            const SizedBox(height: 20),
            if (_chosen)
              ElevatedButton(onPressed: widget.onChosen, child: const Text('继续'))
          ],
        ),
      ),
    );
  }

  Widget _buildChoice(RelicData relic) {
    return GestureDetector(
      onTap: _chosen ? null : () => setState(() => _chosen = true),
      child: Container(
        width: 160,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _chosen ? Colors.grey.shade800 : Colors.grey.shade900,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _rarityColor(relic.rarity), width: 3),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(relic.spritePath, width: 80, height: 80, fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(Icons.image, size: 60, color: _rarityColor(relic.rarity))),
            ),
            const SizedBox(height: 8),
            Text(relic.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _rarityColor(relic.rarity)), textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(relic.rarity.name.toUpperCase(), style: TextStyle(fontSize: 11, color: _rarityColor(relic.rarity).withValues(alpha: 0.7))),
            const SizedBox(height: 8),
            Text(relic.description, style: const TextStyle(fontSize: 12, color: Colors.white70), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
