import 'dart:math';

enum MapNodeType { battle, elite, shop, campfire, event, chest, boss }

class MapNode {
  final String id;
  MapNodeType type;
  final int col;   // 列（层级），0=起点, 1-5=中间, 6=boss
  final int row;   // 行（同列中的位置）
  final List<String> connections; // 连接到下一列的节点ID
  bool visited;
  bool accessible; // 当前是否可选

  MapNode({required this.id, required this.type, required this.col, required this.row,
    List<String>? connections, this.visited = false, this.accessible = false})
    : connections = connections ?? [];

  String get label {
    switch (type) {
      case MapNodeType.battle: return '战';
      case MapNodeType.elite: return '精';
      case MapNodeType.shop: return '商';
      case MapNodeType.campfire: return '火';
      case MapNodeType.event: return '?';
      case MapNodeType.chest: return '箱';
      case MapNodeType.boss: return 'BOSS';
    }
  }

  String get description {
    switch (type) {
      case MapNodeType.battle: return '普通战斗';
      case MapNodeType.elite: return '精英战斗';
      case MapNodeType.shop: return '商店';
      case MapNodeType.campfire: return '篝火';
      case MapNodeType.event: return '事件';
      case MapNodeType.chest: return '宝箱';
      case MapNodeType.boss: return 'BOSS';
    }
  }
}

class MapData {
  static final _rng = Random();

  /// 生成树杈型地图：层次结构，每层2~3个节点，相邻列之间按行差<=1连线
  static List<MapNode> generateFloor(int floor) {
    final nodes = <MapNode>[];
    int counter = 0;

    // ── 0列：起点 ──
    final start = MapNode(
      id: 'start', type: MapNodeType.battle,
      col: 0, row: 1, accessible: true, visited: true,
    );
    nodes.add(start);

    // ── 生成1~5列（中间层），每一列是独立的一次选择 ──
    // 每层2~3个节点，row用于同一列内的排列
    for (int col = 1; col <= 5; col++) {
      final count = 2 + (col % 2 == 0 ? _rng.nextInt(2) : 0); // 2或3
      for (int row = 0; row < count; row++) {
        final id = 'n${floor}_$counter';
        final type = _randomType(floor, col);
        nodes.add(MapNode(id: id, type: type, col: col, row: row));
        counter++;
      }
    }

    // ── 6列：Boss ──
    final boss = MapNode(
      id: 'boss_$floor', type: MapNodeType.boss,
      col: 6, row: 1,
    );
    nodes.add(boss);

    // ── 建立树杈连线：相邻列之间，行差 ≤ 1 即连通 ──
    for (int col = 0; col <= 5; col++) {
      final curCol = nodes.where((n) => n.col == col).toList();
      final nextCol = nodes.where((n) => n.col == col + 1).toList();
      for (final cur in curCol) {
        for (final nxt in nextCol) {
          if ((cur.row - nxt.row).abs() <= 1) {
            cur.connections.add(nxt.id);
          }
        }
      }
    }

    // ── 保证精英/商店/篝火/宝箱的基本数量 ──
    _ensureMinimums(nodes, floor);

    return nodes;
  }

  static MapNodeType _randomType(int floor, int col) {
    final roll = _rng.nextDouble();
    if (roll < 0.35) return MapNodeType.battle;
    if (roll < 0.50) return MapNodeType.elite;
    if (roll < 0.60) return MapNodeType.shop;
    if (roll < 0.70) return MapNodeType.campfire;
    if (roll < 0.85) return MapNodeType.event;
    return MapNodeType.chest;
  }

  static void _ensureMinimums(List<MapNode> nodes, int floor) {
    final midNodes = nodes.where((n) => n.col >= 1 && n.col <= 5).toList();

    // 至少2个精英
    int elites = midNodes.where((n) => n.type == MapNodeType.elite).length;
    var pool = midNodes.where((n) => n.type == MapNodeType.battle).toList();
    while (elites < 2 && pool.isNotEmpty) {
      pool.removeAt(_rng.nextInt(pool.length)).type = MapNodeType.elite;
      elites++;
      pool = midNodes.where((n) => n.type == MapNodeType.battle).toList();
    }

    // 至少1个商店
    int shops = midNodes.where((n) => n.type == MapNodeType.shop).length;
    pool = midNodes.where((n) => n.type == MapNodeType.battle || n.type == MapNodeType.event).toList();
    if (shops < 1 && pool.isNotEmpty) {
      pool.first.type = MapNodeType.shop;
    }

    // 至少1个篝火
    int fires = midNodes.where((n) => n.type == MapNodeType.campfire).length;
    pool = midNodes.where((n) => n.type == MapNodeType.battle || n.type == MapNodeType.event).toList();
    if (fires < 1 && pool.isNotEmpty) {
      pool.first.type = MapNodeType.campfire;
    }

    // 至少1个宝箱
    int chests = midNodes.where((n) => n.type == MapNodeType.chest).length;
    pool = midNodes.where((n) => n.type == MapNodeType.battle).toList();
    if (chests < 1 && pool.isNotEmpty) {
      pool.last.type = MapNodeType.chest;
    }
  }
}
