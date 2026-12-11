import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const BlockOutApp());
}

class BlockOutApp extends StatelessWidget {
  const BlockOutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Block Out Color Puzzle',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF241710),
      ),
      home: const GameScreen(),
    );
  }
}

enum BlockColor { red, blue, green, amber, purple }

enum GateSide { top, bottom, left, right }

extension BlockColorExt on BlockColor {
  Color get primary {
    switch (this) {
      case BlockColor.red:
        return const Color(0xFFE53935);
      case BlockColor.blue:
        return const Color(0xFF1E88E5);
      case BlockColor.green:
        return const Color(0xFF43A047);
      case BlockColor.amber:
        return const Color(0xFFFB8C00);
      case BlockColor.purple:
        return const Color(0xFF8E24AA);
    }
  }

  Color get dark {
    switch (this) {
      case BlockColor.red:
        return const Color(0xFFB71C1C);
      case BlockColor.blue:
        return const Color(0xFF0D47A1);
      case BlockColor.green:
        return const Color(0xFF1B5E20);
      case BlockColor.amber:
        return const Color(0xFFE65100);
      case BlockColor.purple:
        return const Color(0xFF4A148C);
    }
  }

  Color get light {
    switch (this) {
      case BlockColor.red:
        return const Color(0xFFFF8A80);
      case BlockColor.blue:
        return const Color(0xFF82B1FF);
      case BlockColor.green:
        return const Color(0xFFA5D6A7);
      case BlockColor.amber:
        return const Color(0xFFFFCC80);
      case BlockColor.purple:
        return const Color(0xFFEA80FC);
    }
  }
}

class PuzzleBlock {
  final String id;
  final BlockColor color;
  int row;
  int col;
  final List<(int dr, int dc)> cells;

  PuzzleBlock({
    required this.id,
    required this.color,
    required this.row,
    required this.col,
    required this.cells,
  });

  PuzzleBlock copy() => PuzzleBlock(
        id: id,
        color: color,
        row: row,
        col: col,
        cells: List.from(cells),
      );

  Iterable<(int r, int c)> occupiedCells([int? testRow, int? testCol]) sync* {
    final r0 = testRow ?? row;
    final c0 = testCol ?? col;
    for (final (dr, dc) in cells) {
      yield (r0 + dr, c0 + dc);
    }
  }
}

class ExitGate {
  final GateSide side;
  final int start;
  final int length;
  final BlockColor color;

  const ExitGate({
    required this.side,
    required this.start,
    required this.length,
    required this.color,
  });
}

class LevelData {
  final String name;
  final String difficulty;
  final int parMoves;
  final List<ExitGate> gates;
  final List<PuzzleBlock> blocks;

  const LevelData({
    required this.name,
    required this.difficulty,
    required this.parMoves,
    required this.gates,
    required this.blocks,
  });
}

final List<LevelData> kLevels = [
  LevelData(
    name: 'First Jam',
    difficulty: 'Easy',
    parMoves: 4,
    gates: const [
      ExitGate(side: GateSide.top, start: 2, length: 2, color: BlockColor.red),
      ExitGate(side: GateSide.bottom, start: 2, length: 2, color: BlockColor.blue),
    ],
    blocks: [
      PuzzleBlock(id: 'R1', color: BlockColor.red, row: 4, col: 2, cells: const [(0, 0), (0, 1)]),
      PuzzleBlock(id: 'B1', color: BlockColor.blue, row: 1, col: 2, cells: const [(0, 0), (1, 0)]),
      PuzzleBlock(id: 'R2', color: BlockColor.red, row: 1, col: 3, cells: const [(0, 0), (1, 0)]),
      PuzzleBlock(id: 'B2', color: BlockColor.blue, row: 3, col: 2, cells: const [(0, 0), (0, 1)]),
    ],
  ),
  LevelData(
    name: 'Color Cross',
    difficulty: 'Medium',
    parMoves: 7,
    gates: const [
      ExitGate(side: GateSide.left, start: 2, length: 2, color: BlockColor.green),
      ExitGate(side: GateSide.right, start: 1, length: 2, color: BlockColor.red),
      ExitGate(side: GateSide.bottom, start: 1, length: 2, color: BlockColor.blue),
    ],
    blocks: [
      PuzzleBlock(id: 'G1', color: BlockColor.green, row: 0, col: 3, cells: const [(0, 0), (1, 0), (1, 1)]),
      PuzzleBlock(id: 'R1', color: BlockColor.red, row: 1, col: 1, cells: const [(0, 0), (0, 1), (1, 0), (1, 1)]),
      PuzzleBlock(id: 'B1', color: BlockColor.blue, row: 3, col: 1, cells: const [(0, 0), (0, 1)]),
      PuzzleBlock(id: 'G2', color: BlockColor.green, row: 2, col: 0, cells: const [(0, 0), (1, 0)]),
      PuzzleBlock(id: 'R2', color: BlockColor.red, row: 2, col: 4, cells: const [(0, 0), (0, 1)]),
      PuzzleBlock(id: 'B2', color: BlockColor.blue, row: 3, col: 3, cells: const [(0, 0), (1, 0)]),
    ],
  ),
  LevelData(
    name: 'Sharp Mind',
    difficulty: 'Hard',
    parMoves: 12,
    gates: const [
      ExitGate(side: GateSide.top, start: 2, length: 2, color: BlockColor.amber),
      ExitGate(side: GateSide.bottom, start: 2, length: 2, color: BlockColor.purple),
      ExitGate(side: GateSide.left, start: 2, length: 2, color: BlockColor.red),
      ExitGate(side: GateSide.right, start: 2, length: 2, color: BlockColor.blue),
    ],
    blocks: [
      PuzzleBlock(id: 'A1', color: BlockColor.amber, row: 3, col: 2, cells: const [(0, 0), (0, 1), (1, 0), (1, 1)]),
      PuzzleBlock(id: 'P1', color: BlockColor.purple, row: 1, col: 2, cells: const [(0, 0), (0, 1)]),
      PuzzleBlock(id: 'R1', color: BlockColor.red, row: 2, col: 4, cells: const [(0, 0), (1, 0)]),
      PuzzleBlock(id: 'B1', color: BlockColor.blue, row: 2, col: 1, cells: const [(0, 0), (1, 0)]),
      PuzzleBlock(id: 'A2', color: BlockColor.amber, row: 0, col: 2, cells: const [(0, 0), (0, 1)]),
      PuzzleBlock(id: 'P2', color: BlockColor.purple, row: 5, col: 2, cells: const [(0, 0), (0, 1)]),
      PuzzleBlock(id: 'R2', color: BlockColor.red, row: 0, col: 0, cells: const [(0, 0), (1, 0), (1, 1)]),
      PuzzleBlock(id: 'B2', color: BlockColor.blue, row: 0, col: 4, cells: const [(0, 0), (0, 1)]),
    ],
  ),
];

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const int gridSize = 6;

  int currentLevelIndex = 0;
  late List<PuzzleBlock> blocks;
  final List<List<PuzzleBlock>> undoStack = [];
  int moves = 0;
  int secondsElapsed = 0;
  Timer? _timer;
  bool levelWon = false;

  String? activeBlockId;
  double dragDx = 0;
  double dragDy = 0;
  bool movedDuringDrag = false;
  List<PuzzleBlock>? preDragSnapshot;

  @override
  void initState() {
    super.initState();
    _loadLevel(0);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _loadLevel(int index) {
    _timer?.cancel();
    setState(() {
      currentLevelIndex = index;
      blocks = kLevels[index].blocks.map((b) => b.copy()).toList();
      undoStack.clear();
      moves = 0;
      secondsElapsed = 0;
      levelWon = false;
      activeBlockId = null;
      dragDx = 0;
      dragDy = 0;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!levelWon && mounted) {
        setState(() => secondsElapsed++);
      }
    });
  }

  bool _canMoveTo(PuzzleBlock block, int targetRow, int targetCol) {
    for (final (r, c) in block.occupiedCells(targetRow, targetCol)) {
      if (r < 0 || r >= gridSize || c < 0 || c >= gridSize) {
        return false;
      }
      for (final other in blocks) {
        if (other.id == block.id) continue;
        for (final (or, oc) in other.occupiedCells()) {
          if (or == r && oc == c) return false;
        }
      }
    }
    return true;
  }

  bool _checkGateExit(PuzzleBlock block, int dr, int dc) {
    final gates = kLevels[currentLevelIndex].gates;
    final occupied = block.occupiedCells().toList();

    if (dc == -1) {
      final minC = occupied.map((e) => e.$2).reduce(min);
      if (minC != 0) return false;
      final rows = occupied.map((e) => e.$1).toSet();
      return gates.any((g) =>
          g.side == GateSide.left &&
          g.color == block.color &&
          rows.every((r) => r >= g.start && r < g.start + g.length));
    }
    if (dc == 1) {
      final maxC = occupied.map((e) => e.$2).reduce(max);
      if (maxC != gridSize - 1) return false;
      final rows = occupied.map((e) => e.$1).toSet();
      return gates.any((g) =>
          g.side == GateSide.right &&
          g.color == block.color &&
          rows.every((r) => r >= g.start && r < g.start + g.length));
    }
    if (dr == -1) {
      final minR = occupied.map((e) => e.$1).reduce(min);
      if (minR != 0) return false;
      final cols = occupied.map((e) => e.$2).toSet();
      return gates.any((g) =>
          g.side == GateSide.top &&
          g.color == block.color &&
          cols.every((c) => c >= g.start && c < g.start + g.length));
    }
    if (dr == 1) {
      final maxR = occupied.map((e) => e.$1).reduce(max);
      if (maxR != gridSize - 1) return false;
      final cols = occupied.map((e) => e.$2).toSet();
      return gates.any((g) =>
          g.side == GateSide.bottom &&
          g.color == block.color &&
          cols.every((c) => c >= g.start && c < g.start + g.length));
    }
    return false;
  }

  void _onPanStart(PuzzleBlock block) {
    if (levelWon) return;
    activeBlockId = block.id;
    dragDx = 0;
    dragDy = 0;
    movedDuringDrag = false;
    preDragSnapshot = blocks.map((b) => b.copy()).toList();
  }

  void _onPanUpdate(PuzzleBlock block, DragUpdateDetails details, double cellSize) {
    if (levelWon || activeBlockId != block.id) return;
    if (!blocks.any((b) => b.id == block.id)) return;

    dragDx += details.delta.dx;
    dragDy += details.delta.dy;

    final threshold = cellSize * 0.55;

    while (dragDx.abs() >= threshold) {
      final dc = dragDx > 0 ? 1 : -1;
      if (_canMoveTo(block, block.row, block.col + dc)) {
        setState(() {
          block.col += dc;
          movedDuringDrag = true;
        });
        dragDx -= dc * cellSize;
      } else if (_checkGateExit(block, 0, dc)) {
        _clearBlock(block);
        return;
      } else {
        dragDx = 0;
        break;
      }
    }

    while (dragDy.abs() >= threshold) {
      final dr = dragDy > 0 ? 1 : -1;
      if (_canMoveTo(block, block.row + dr, block.col)) {
        setState(() {
          block.row += dr;
          movedDuringDrag = true;
        });
        dragDy -= dr * cellSize;
      } else if (_checkGateExit(block, dr, 0)) {
        _clearBlock(block);
        return;
      } else {
        dragDy = 0;
        break;
      }
    }
  }

  void _clearBlock(PuzzleBlock block) {
    if (preDragSnapshot != null) {
      undoStack.add(preDragSnapshot!);
      preDragSnapshot = null;
    }
    setState(() {
      blocks.removeWhere((b) => b.id == block.id);
      moves++;
      activeBlockId = null;
      dragDx = 0;
      dragDy = 0;
      movedDuringDrag = false;
    });

    if (blocks.isEmpty) {
      _handleWin();
    }
  }

  void _onPanEnd(PuzzleBlock block) {
    if (movedDuringDrag && preDragSnapshot != null) {
      undoStack.add(preDragSnapshot!);
      setState(() => moves++);
    }
    activeBlockId = null;
    dragDx = 0;
    dragDy = 0;
    movedDuringDrag = false;
    preDragSnapshot = null;
  }

  void _handleWin() {
    _timer?.cancel();
    setState(() => levelWon = true);
    final level = kLevels[currentLevelIndex];
    final stars = moves <= level.parMoves
        ? 3
        : (moves <= level.parMoves + 4 ? 2 : 1);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF3E2723),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Board Cleared!',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFFFFD54F), fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (i) => Icon(
                  i < stars ? Icons.star_rounded : Icons.star_border_rounded,
                  color: const Color(0xFFFFCA28),
                  size: 40,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Moves: $moves (Par ${level.parMoves})\nTime: ${_formatTime(secondsElapsed)}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFD7CCC8), fontSize: 16),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _loadLevel(currentLevelIndex);
            },
            child: const Text('Replay', style: TextStyle(color: Color(0xFFFFCC80))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF43A047),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context);
              _loadLevel((currentLevelIndex + 1) % kLevels.length);
            },
            child: Text(
              currentLevelIndex + 1 < kLevels.length ? 'Next Level' : 'Play Again',
            ),
          ),
        ],
      ),
    );
  }

  void _undo() {
    if (undoStack.isEmpty || levelWon) return;
    setState(() {
      blocks = undoStack.removeLast();
      moves = max(0, moves - 1);
    });
  }

  String _formatTime(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final level = kLevels[currentLevelIndex];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LEVEL ${currentLevelIndex + 1} · ${level.name}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFFFE0B2),
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${level.difficulty} · Match blocks to colored gates',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFBCAAA4),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  DropdownButton<int>(
                    value: currentLevelIndex,
                    dropdownColor: const Color(0xFF3E2723),
                    style: const TextStyle(color: Color(0xFFFFE0B2)),
                    underline: const SizedBox(),
                    items: List.generate(
                      kLevels.length,
                      (i) => DropdownMenuItem(
                        value: i,
                        child: Text('Lv ${i + 1}: ${kLevels[i].name}'),
                      ),
                    ),
                    onChanged: (val) {
                      if (val != null) _loadLevel(val);
                    },
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _StatChip(label: 'BLOCKS', value: '${blocks.length}'),
                  _StatChip(label: 'MOVES', value: '$moves'),
                  _StatChip(label: 'TIME', value: _formatTime(secondsElapsed)),
                ],
              ),
            ),

            // Responsive board sized for 4" to 7" screens
            Expanded(
              child: Center(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final maxSide = min(
                      constraints.maxWidth - 44,
                      constraints.maxHeight - 36,
                    );
                    final boardSide = max(180.0, min(maxSide, 380.0));
                    final cellSize = boardSide / gridSize;
                    final boardSize = cellSize * gridSize;

                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF5D4037),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFF8D6E63),
                          width: 4,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black54,
                            blurRadius: 18,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: SizedBox(
                        width: boardSize,
                        height: boardSize,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            GridView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: gridSize,
                              ),
                              itemCount: gridSize * gridSize,
                              itemBuilder: (_, __) => Container(
                                margin: const EdgeInsets.all(1.5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF3A241C),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                            ),
                            ...level.gates.map(
                              (gate) => _buildGateWidget(gate, cellSize, boardSize),
                            ),
                            ...blocks.map((block) {
                              return AnimatedPositioned(
                                key: ValueKey(block.id),
                                duration: const Duration(milliseconds: 80),
                                curve: Curves.easeOut,
                                left: block.col * cellSize,
                                top: block.row * cellSize,
                                child: GestureDetector(
                                  onPanStart: (_) => _onPanStart(block),
                                  onPanUpdate: (d) =>
                                      _onPanUpdate(block, d, cellSize),
                                  onPanEnd: (_) => _onPanEnd(block),
                                  child: _PolyominoBlockWidget(
                                    block: block,
                                    cellSize: cellSize,
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(bottom: 18, left: 20, right: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: undoStack.isEmpty ? null : _undo,
                    icon: const Icon(Icons.undo_rounded),
                    label: const Text('Undo'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5D4037),
                      foregroundColor: const Color(0xFFFFE0B2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _loadLevel(currentLevelIndex),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Restart'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5D4037),
                      foregroundColor: const Color(0xFFFFE0B2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGateWidget(ExitGate gate, double cellSize, double boardSize) {
    const thickness = 12.0;
    double left = 0, top = 0, width = 0, height = 0;

    switch (gate.side) {
      case GateSide.top:
        left = gate.start * cellSize + 4;
        top = -thickness - 2;
        width = gate.length * cellSize - 8;
        height = thickness;
        break;
      case GateSide.bottom:
        left = gate.start * cellSize + 4;
        top = boardSize + 2;
        width = gate.length * cellSize - 8;
        height = thickness;
        break;
      case GateSide.left:
        left = -thickness - 2;
        top = gate.start * cellSize + 4;
        width = thickness;
        height = gate.length * cellSize - 8;
        break;
      case GateSide.right:
        left = boardSize + 2;
        top = gate.start * cellSize + 4;
        width = thickness;
        height = gate.length * cellSize - 8;
        break;
    }

    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: Container(
        decoration: BoxDecoration(
          color: gate.color.primary,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: gate.color.light, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: gate.color.primary.withValues(alpha: 0.65),
              blurRadius: 8,
            ),
          ],
        ),
      ),
    );
  }
}

class _PolyominoBlockWidget extends StatelessWidget {
  final PuzzleBlock block;
  final double cellSize;

  const _PolyominoBlockWidget({
    required this.block,
    required this.cellSize,
  });

  @override
  Widget build(BuildContext context) {
    final maxDr = block.cells.map((e) => e.$1).reduce(max) + 1;
    final maxDc = block.cells.map((e) => e.$2).reduce(max) + 1;

    return SizedBox(
      width: maxDc * cellSize,
      height: maxDr * cellSize,
      child: Stack(
        children: block.cells.map((offset) {
          final (dr, dc) = offset;
          return Positioned(
            left: dc * cellSize + 2,
            top: dr * cellSize + 2,
            width: cellSize - 4,
            height: cellSize - 4,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [block.color.primary, block.color.dark],
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: block.color.light, width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black38,
                    blurRadius: 4,
                    offset: Offset(1, 2),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF3E2723),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF6D4C41)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFFBCAAA4), fontSize: 10),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFFFFE0B2),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
