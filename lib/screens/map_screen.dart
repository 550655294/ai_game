import 'dart:math';
import 'package:flutter/material.dart';
import '../models/map_data.dart';
import 'combat_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late List<MapNode> _nodes;
  String? _selectedNodeId;
  int _currentFloor = 1;
  String? _currentNodeId = 'start';

  // 布局常量
  static const double _colW = 120.0;  // 列间距
  static const double _nodeR = 26.0;  // 节点半径
  static const double _rowH = 90.0;   // 行间距
  static const double _padLeft = 50.0;
  static const double _padTop = 50.0;
  static const double _padBottom = 80.0;

  @override
  void initState() {
    super.initState();
    _nodes = MapData.generateFloor(_currentFloor);
    _updateAccessible();
  }

  // ═══════════════════════════════
  // 树杈逻辑：仅连通到下一列的节点可选
  // ═══════════════════════════════
  void _updateAccessible() {
    // 清除所有 accessible
    for (final n in _nodes) {
      n.accessible = false;
    }
    if (_currentNodeId == null) return;

    final current = _nodes.firstWhere((n) => n.id == _currentNodeId);
    // 只开放「紧邻下一列」且「与当前位置连通」的节点
    for (final connId in current.connections) {
      final node = _nodes.firstWhere((n) => n.id == connId);
      if (node.col == current.col + 1) {
        node.accessible = true;
      }
    }
  }

  void _onNodeTap(MapNode node) {
    if (!node.accessible) return;
    setState(() {
      _selectedNodeId = node.id;
    });
  }

  void _enterNode() {
    if (_selectedNodeId == null) return;
    final node = _nodes.firstWhere((n) => n.id == _selectedNodeId);
    node.visited = true;
    _currentNodeId = node.id;

    Navigator.push(context, MaterialPageRoute(builder: (_) {
      switch (node.type) {
        case MapNodeType.battle:
        case MapNodeType.elite:
        case MapNodeType.boss:
          return _buildCombatLauncher(node);
        case MapNodeType.shop:
          return _buildShopLauncher();
        case MapNodeType.campfire:
          return _buildCampfireLauncher();
        case MapNodeType.event:
          return _buildEventLauncher();
        case MapNodeType.chest:
          return _buildChestLauncher();
      }
    })).then((_) {
      setState(() {
        _updateAccessible();
        _selectedNodeId = null;
      });
    });
  }

  Widget _buildCombatLauncher(MapNode node) {
    return CombatScreen(
      relics: null,
      onVictory: () {
        Navigator.pop(context);
        setState(() => _updateAccessible());
      },
    );
  }

  Widget _buildShopLauncher() => _placeholderScreen('商店', Icons.store, Colors.amber);
  Widget _buildCampfireLauncher() => _placeholderScreen('篝火', Icons.local_fire_department, Colors.orange);
  Widget _buildEventLauncher() => _placeholderScreen('事件', Icons.help_outline, Colors.purple);
  Widget _buildChestLauncher() => _placeholderScreen('宝箱', Icons.inventory_2, Colors.teal);

  Widget _placeholderScreen(String title, IconData icon, Color color) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(title: Text(title), backgroundColor: const Color(0xFF0F0F23)),
      body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 64, color: color),
        const SizedBox(height: 16),
        Text('$title (即将开放)', style: const TextStyle(color: Colors.white70, fontSize: 18)),
        const SizedBox(height: 20),
        ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('离开')),
      ])),
    );
  }

  // ═══════════════════════════════
  // 节点位置计算
  // ═══════════════════════════════
  Offset _nodePos(MapNode node) {
    // 垂直位置：行间距 × row，居中到行中间
    final offsetY = _padTop + node.row * _rowH + _rowH / 2;
    return Offset(_padLeft + node.col * _colW, offsetY);
  }

  // ═══════════════════════════════
  // 连线绘制
  // ═══════════════════════════════
  List<Widget> _buildLines() {
    final lines = <Widget>[];
    final drawn = <String>{};

    for (final node in _nodes) {
      for (final connId in node.connections) {
        final key = '${node.id}->$connId';
        if (drawn.contains(key)) continue;
        drawn.add(key);

        final target = _nodes.firstWhere((n) => n.id == connId, orElse: () => node);
        final from = _nodePos(node);
        final to = _nodePos(target);

        // 连线颜色：已走过=金色，当前可选=亮白，不可选=暗灰
        Color lineColor;
        if (node.visited && target.visited) {
          lineColor = const Color(0xFFFFD700);
        } else if (target.accessible) {
          lineColor = Colors.white54;
        } else {
          lineColor = Colors.white10;
        }

        lines.add(Positioned(
          left: 0, top: 0,
          child: CustomPaint(
            size: Size(
              max(from.dx, to.dx) + _nodeR + 10,
              max(from.dy, to.dy) + _nodeR + 10,
            ),
            painter: _TreeLinePainter(
              from: from, to: to, color: lineColor,
            ),
          ),
        ));
      }
    }
    return lines;
  }

  // ═══════════════════════════════
  // 节点 Widget
  // ═══════════════════════════════
  Widget _buildNodeWidget(MapNode node) {
    final pos = _nodePos(node);
    final isBoss = node.type == MapNodeType.boss;
    final size = isBoss ? _nodeR * 2.2 : _nodeR * 2;

    // 节点图片
    String nodeAsset;
    switch (node.type) {
      case MapNodeType.battle: nodeAsset = 'assets/images/ui/nodes/node_battle.png'; break;
      case MapNodeType.elite: nodeAsset = 'assets/images/ui/nodes/node_elite.png'; break;
      case MapNodeType.shop: nodeAsset = 'assets/images/ui/nodes/node_shop.png'; break;
      case MapNodeType.campfire: nodeAsset = 'assets/images/ui/nodes/node_campfire.png'; break;
      case MapNodeType.event: nodeAsset = 'assets/images/ui/nodes/node_event.png'; break;
      case MapNodeType.chest: nodeAsset = 'assets/images/ui/nodes/node_chest.png'; break;
      case MapNodeType.boss: nodeAsset = 'assets/images/ui/nodes/node_boss.png'; break;
    }

    // 不可选时变暗
    final dimmed = !node.accessible && !node.visited;
    final borderColor = _selectedNodeId == node.id ? Colors.white :
        node.accessible ? Colors.white54 : Colors.white12;
    final borderW = _selectedNodeId == node.id ? 2.5 : (node.accessible ? 1.5 : 0.8);

    return Positioned(
      left: pos.dx - size / 2,
      top: pos.dy - size / 2,
      child: GestureDetector(
        onTap: () => _onNodeTap(node),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: size, height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: borderW),
            boxShadow: [
              if (node.accessible && !node.visited)
                const BoxShadow(color: Colors.white38, blurRadius: 12, spreadRadius: 2),
              if (_selectedNodeId == node.id)
                const BoxShadow(color: Colors.white38, blurRadius: 16, spreadRadius: 3),
            ],
          ),
          child: ClipOval(
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                Colors.white.withValues(alpha: dimmed ? 0.25 : 1.0),
                BlendMode.modulate,
              ),
              child: Image.asset(
                nodeAsset,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.circle, color: Colors.white24),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════
  // 列标题（层数标记）
  // ═══════════════════════════════
  List<Widget> _buildColumnLabels(double maxY) {
    final labels = <Widget>[];
    final maxCol = _nodes.map((n) => n.col).reduce(max);
    for (int col = 0; col <= maxCol; col++) {
      final label = col == 0 ? '起点' : col == maxCol ? 'BOSS' : '第$col层';
      labels.add(Positioned(
        left: _padLeft + col * _colW - 24,
        top: 4,
        child: Text(label, style: TextStyle(
          color: Colors.white.withValues(alpha: 0.3), fontSize: 11,
          letterSpacing: 1,
        )),
      ));
    }
    return labels;
  }

  // ═══════════════════════════════
  // 构建地图主体
  // ═══════════════════════════════
  Widget _buildMap() {
    final maxCol = _nodes.map((n) => n.col).reduce(max);
    final maxRow = _nodes.map((n) => n.row).fold(0, max);
    final totalW = _padLeft * 2 + maxCol * _colW;
    final totalH = _padTop * 2 + maxRow * _rowH + _padBottom;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SingleChildScrollView(
        child: SizedBox(
          width: totalW,
          height: totalH,
          child: Stack(
            children: [
              // ── 背景图 ──
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _buildBackground(),
                ),
              ),
              // ── 连线 ──
              ..._buildLines(),
              // ── 列标签 ──
              ..._buildColumnLabels(totalH),
              // ── 节点 ──
              for (final node in _nodes) _buildNodeWidget(node),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackground() {
    return Image.asset(
      'assets/images/ui/backgrounds/map_background.png',
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(color: const Color(0xFF0A0A16)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F0F23),
        title: Text('第 $_currentFloor 层 — 塔之试炼',
            style: const TextStyle(color: Colors.white, fontSize: 16)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(child: _buildMap()),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    final selNode = _selectedNodeId != null
        ? _nodes.firstWhere((n) => n.id == _selectedNodeId)
        : null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: Color(0xFF0F0F23),
        border: Border(top: BorderSide(color: Color(0xFF2A2A4A), width: 1)),
      ),
      child: Row(
        children: [
          // 玩家状态
          _statChip('❤', '70', Colors.redAccent),
          const SizedBox(width: 16),
          _statChip('💰', '100', Colors.amber),
          const SizedBox(width: 16),
          _statChip('📿', '0', Colors.blueAccent),
          const Spacer(),
          // 选中节点信息
          if (selNode != null) ...[
            Text(selNode.description,
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(width: 16),
          ],
          // 前进按钮
          SizedBox(
            height: 40,
            child: ElevatedButton.icon(
              onPressed: _selectedNodeId != null ? _enterNode : null,
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('前进', style: TextStyle(fontSize: 14)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B6B93),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statChip(String emoji, String value, Color color) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Text(emoji, style: const TextStyle(fontSize: 16)),
      const SizedBox(width: 4),
      Text(value, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold)),
    ]);
  }
}

// ══════════════════════════════════════
// 树杈连线绘制（带弧度的贝塞尔曲线）
// ══════════════════════════════════════
class _TreeLinePainter extends CustomPainter {
  final Offset from;
  final Offset to;
  final Color color;

  _TreeLinePainter({required this.from, required this.to, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // 使用贝塞尔曲线
    final controlDx = (from.dx + to.dx) / 2;
    final path = Path()
      ..moveTo(from.dx, from.dy)
      ..cubicTo(controlDx, from.dy, controlDx, to.dy, to.dx, to.dy);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TreeLinePainter old) =>
      old.from != from || old.to != to || old.color != color;
}


