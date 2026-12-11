import 'dart:async';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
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
      home: const HomeView(),
    );
  }
}

// ============================================================================
// AUDIO CONTROLLER (Background Music + SFX)
// ============================================================================
class SoundManager {
  SoundManager._();
  static final SoundManager instance = SoundManager._();

  final AudioPlayer _bgmPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();

  bool musicEnabled = true;
  bool sfxEnabled = true;
  bool _bgmStarted = false;

  Future<void> startMusicIfEnabled() async {
    if (!musicEnabled || _bgmStarted) return;
    try {
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.setVolume(0.32);
      await _bgmPlayer.play(AssetSource('audio/bgm.wav'));
      _bgmStarted = true;
    } catch (_) {}
  }

  Future<void> toggleMusic() async {
    musicEnabled = !musicEnabled;
    try {
      if (musicEnabled) {
        if (_bgmStarted) {
          await _bgmPlayer.resume();
        } else {
          await startMusicIfEnabled();
        }
      } else {
        await _bgmPlayer.pause();
      }
    } catch (_) {}
  }

  Future<void> playPop() async {
    if (!sfxEnabled) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.setVolume(0.65);
      await _sfxPlayer.play(AssetSource('audio/pop.wav'));
    } catch (_) {}
  }

  Future<void> playWin() async {
    if (!sfxEnabled) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.setVolume(0.75);
      await _sfxPlayer.play(AssetSource('audio/win.wav'));
    } catch (_) {}
  }
}

// ============================================================================
// CUSTOM GAME ICON PAINTER (Matches your Orange Wrap-Around Arrow + Square)
// ============================================================================
class GameLogoIcon extends StatelessWidget {
  final double size;
  const GameLogoIcon({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.22),
        boxShadow: const [
          BoxShadow(
            color: Colors.black45,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _GameLogoPainter(),
      ),
    );
  }
}

class _GameLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    const orange = Color(0xFFEB5E28);

    // Center rounded square
    final squarePaint = Paint()..color = orange;
    final sqSize = s * 0.25;
    final sqRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(s * 0.535, s * 0.525),
        width: sqSize,
        height: sqSize,
      ),
      Radius.circular(s * 0.048),
    );
    canvas.drawRRect(sqRect, squarePaint);

    // Wrap-around U-loop path
    final strokePaint = Paint()
      ..color = orange
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.095
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(s * 0.51, s * 0.21)
      ..lineTo(s * 0.72, s * 0.21)
      ..quadraticBezierTo(s * 0.83, s * 0.21, s * 0.83, s * 0.32)
      ..lineTo(s * 0.83, s * 0.72)
      ..quadraticBezierTo(s * 0.83, s * 0.83, s * 0.72, s * 0.83)
      ..lineTo(s * 0.33, s * 0.83)
      ..quadraticBezierTo(s * 0.22, s * 0.83, s * 0.22, s * 0.72)
      ..lineTo(s * 0.22, s * 0.22);

    canvas.drawPath(path, strokePaint);

    // Top-left upward triangle arrow
    final arrowPaint = Paint()
      ..color = orange
      ..style = PaintingStyle.fill;
    final arrowPath = Path()
      ..moveTo(s * 0.22, s * 0.09)
      ..lineTo(s * 0.10, s * 0.23)
      ..lineTo(s * 0.34, s * 0.23)
      ..close();
    canvas.drawPath(arrowPath, arrowPaint);

    // Soft rounding on arrowhead
    final arrowBorder = Paint()
      ..color = orange
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.025
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(arrowPath, arrowBorder);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============================================================================
// DATA MODELS & 8 VERIFIED SOLVABLE LEVELS
// ============================================================================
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
        return const Color(0xFF8E0000);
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
  final int gridSize;
  final int parMoves;
  final List<ExitGate> gates;
  final List<PuzzleBlock> blocks;

  const LevelData({
    required this.name,
    required this.difficulty,
    required this.gridSize,
    required this.parMoves,
    required this.gates,
    required this.blocks,
  });
}

final Map<int, int> kBestStars = {};
final Map<int, int> kBestMoves = {};

final List<LevelData> kLevels = [
  // Level 1 (6x6 Easy)
  LevelData(
    name: 'First Jam',
    difficulty: 'Easy',
    gridSize: 6,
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

  // Level 2 (6x6 Easy)
  LevelData(
    name: 'Color Cross',
    difficulty: 'Easy',
    gridSize: 6,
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

  // Level 3 (6x6 Medium)
  LevelData(
    name: 'Gate Keeper',
    difficulty: 'Medium',
    gridSize: 6,
    parMoves: 9,
    gates: const [
      ExitGate(side: GateSide.top, start: 1, length: 2, color: BlockColor.purple),
      ExitGate(side: GateSide.right, start: 2, length: 2, color: BlockColor.amber),
      ExitGate(side: GateSide.bottom, start: 3, length: 2, color: BlockColor.green),
      ExitGate(side: GateSide.left, start: 4, length: 2, color: BlockColor.red),
    ],
    blocks: [
      PuzzleBlock(id: 'P1', color: BlockColor.purple, row: 2, col: 1, cells: const [(0, 0), (0, 1), (1, 0), (1, 1)]),
      PuzzleBlock(id: 'A1', color: BlockColor.amber, row: 1, col: 3, cells: const [(0, 0), (1, 0)]),
      PuzzleBlock(id: 'G1', color: BlockColor.green, row: 3, col: 3, cells: const [(0, 0), (0, 1)]),
      PuzzleBlock(id: 'R1', color: BlockColor.red, row: 4, col: 2, cells: const [(0, 0), (0, 1)]),
      PuzzleBlock(id: 'P2', color: BlockColor.purple, row: 0, col: 1, cells: const [(0, 0), (0, 1)]),
      PuzzleBlock(id: 'A2', color: BlockColor.amber, row: 1, col: 4, cells: const [(0, 1), (1, 0), (1, 1)]),
      PuzzleBlock(id: 'G2', color: BlockColor.green, row: 5, col: 2, cells: const [(0, 0), (0, 1)]),
      PuzzleBlock(id: 'R2', color: BlockColor.red, row: 4, col: 0, cells: const [(0, 0), (1, 0)]),
    ],
  ),

  // Level 4 (6x6 Medium)
  LevelData(
    name: 'Sharp Mind',
    difficulty: 'Medium',
    gridSize: 6,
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

  // Level 5 (6x6 Hard)
  LevelData(
    name: 'Twin Locks',
    difficulty: 'Hard',
    gridSize: 6,
    parMoves: 14,
    gates: const [
      ExitGate(side: GateSide.top, start: 1, length: 2, color: BlockColor.blue),
      ExitGate(side: GateSide.top, start: 4, length: 2, color: BlockColor.purple),
      ExitGate(side: GateSide.bottom, start: 3, length: 2, color: BlockColor.red),
      ExitGate(side: GateSide.left, start: 1, length: 2, color: BlockColor.amber),
      ExitGate(side: GateSide.right, start: 3, length: 2, color: BlockColor.green),
    ],
    blocks: [
      PuzzleBlock(id: 'B1', color: BlockColor.blue, row: 3, col: 1, cells: const [(0, 0), (0, 1), (1, 0), (1, 1)]),
      PuzzleBlock(id: 'R1', color: BlockColor.red, row: 1, col: 3, cells: const [(0, 0), (0, 1), (1, 0), (1, 1)]),
      PuzzleBlock(id: 'A1', color: BlockColor.amber, row: 1, col: 1, cells: const [(0, 0), (0, 1)]),
      PuzzleBlock(id: 'G1', color: BlockColor.green, row: 3, col: 3, cells: const [(0, 0), (0, 1)]),
      PuzzleBlock(id: 'P1', color: BlockColor.purple, row: 4, col: 3, cells: const [(0, 0), (0, 1)]),
      PuzzleBlock(id: 'A2', color: BlockColor.amber, row: 1, col: 0, cells: const [(0, 0), (1, 0)]),
      PuzzleBlock(id: 'G2', color: BlockColor.green, row: 3, col: 5, cells: const [(0, 0), (1, 0)]),
      PuzzleBlock(id: 'B2', color: BlockColor.blue, row: 0, col: 0, cells: const [(0, 0), (0, 1)]),
      PuzzleBlock(id: 'P2', color: BlockColor.purple, row: 0, col: 3, cells: const [(0, 0), (0, 1)]),
      PuzzleBlock(id: 'R2', color: BlockColor.red, row: 5, col: 2, cells: const [(0, 0), (0, 1)]),
    ],
  ),

  // Level 6 (7x7 Hard - T-Shapes & L-Shapes)
  LevelData(
    name: 'Labyrinth',
    difficulty: 'Hard',
    gridSize: 7,
    parMoves: 15,
    gates: const [
      ExitGate(side: GateSide.top, start: 2, length: 3, color: BlockColor.red),
      ExitGate(side: GateSide.bottom, start: 2, length: 3, color: BlockColor.blue),
      ExitGate(side: GateSide.left, start: 2, length: 3, color: BlockColor.green),
      ExitGate(side: GateSide.right, start: 2, length: 3, color: BlockColor.amber),
    ],
    blocks: [
      PuzzleBlock(id: 'R1', color: BlockColor.red, row: 4, col: 2, cells: const [(0, 1), (1, 0), (1, 1), (1, 2)]),
      PuzzleBlock(id: 'B1', color: BlockColor.blue, row: 1, col: 2, cells: const [(0, 0), (0, 1), (0, 2), (1, 1)]),
      PuzzleBlock(id: 'G1', color: BlockColor.green, row: 2, col: 4, cells: const [(0, 0), (1, 0), (2, 0), (2, 1)]),
      PuzzleBlock(id: 'A1', color: BlockColor.amber, row: 2, col: 1, cells: const [(0, 0), (0, 1), (1, 0), (1, 1)]),
      PuzzleBlock(id: 'G2', color: BlockColor.green, row: 2, col: 0, cells: const [(0, 0), (1, 0), (2, 0)]),
      PuzzleBlock(id: 'A2', color: BlockColor.amber, row: 2, col: 6, cells: const [(0, 0), (1, 0)]),
      PuzzleBlock(id: 'R2', color: BlockColor.red, row: 0, col: 2, cells: const [(0, 0), (0, 1), (0, 2)]),
      PuzzleBlock(id: 'B2', color: BlockColor.blue, row: 6, col: 2, cells: const [(0, 0), (0, 1)]),
    ],
  ),

  // Level 7 (7x7 Expert - 6 Gates)
  LevelData(
    name: 'Crossfire',
    difficulty: 'Expert',
    gridSize: 7,
    parMoves: 16,
    gates: const [
      ExitGate(side: GateSide.top, start: 1, length: 2, color: BlockColor.purple),
      ExitGate(side: GateSide.top, start: 4, length: 2, color: BlockColor.green),
      ExitGate(side: GateSide.bottom, start: 1, length: 2, color: BlockColor.amber),
      ExitGate(side: GateSide.bottom, start: 4, length: 2, color: BlockColor.red),
      ExitGate(side: GateSide.left, start: 2, length: 3, color: BlockColor.blue),
      ExitGate(side: GateSide.right, start: 2, length: 3, color: BlockColor.purple),
    ],
    blocks: [
      PuzzleBlock(id: 'P1', color: BlockColor.purple, row: 2, col: 2, cells: const [(0, 0), (0, 1), (1, 0), (1, 1)]),
      PuzzleBlock(id: 'G1', color: BlockColor.green, row: 3, col: 4, cells: const [(0, 0), (1, 0), (1, 1)]),
      PuzzleBlock(id: 'A1', color: BlockColor.amber, row: 2, col: 0, cells: const [(0, 1), (1, 0), (1, 1)]),
      PuzzleBlock(id: 'R1', color: BlockColor.red, row: 1, col: 4, cells: const [(0, 0), (0, 1), (1, 0), (1, 1)]),
      PuzzleBlock(id: 'B1', color: BlockColor.blue, row: 4, col: 1, cells: const [(0, 0), (0, 1), (0, 2)]),
      PuzzleBlock(id: 'P2', color: BlockColor.purple, row: 0, col: 1, cells: const [(0, 0), (0, 1)]),
      PuzzleBlock(id: 'G2', color: BlockColor.green, row: 0, col: 4, cells: const [(0, 0), (0, 1)]),
      PuzzleBlock(id: 'A2', color: BlockColor.amber, row: 6, col: 1, cells: const [(0, 0), (0, 1)]),
      PuzzleBlock(id: 'R2', color: BlockColor.red, row: 6, col: 4, cells: const [(0, 0), (0, 1)]),
      PuzzleBlock(id: 'B2', color: BlockColor.blue, row: 2, col: 6, cells: const [(0, 0), (1, 0), (2, 0)]),
    ],
  ),

  // Level 8 (7x7 Master - 11 Interlocking Blocks)
  LevelData(
    name: 'Grandmaster',
    difficulty: 'Master',
    gridSize: 7,
    parMoves: 18,
    gates: const [
      ExitGate(side: GateSide.top, start: 2, length: 3, color: BlockColor.red),
      ExitGate(side: GateSide.bottom, start: 2, length: 3, color: BlockColor.green),
      ExitGate(side: GateSide.left, start: 1, length: 2, color: BlockColor.amber),
      ExitGate(side: GateSide.left, start: 4, length: 2, color: BlockColor.purple),
      ExitGate(side: GateSide.right, start: 2, length: 3, color: BlockColor.blue),
    ],
    blocks: [
      PuzzleBlock(id: 'R1', color: BlockColor.red, row: 3, col: 2, cells: const [(0, 0), (0, 1), (1, 0), (1, 1)]),
      PuzzleBlock(id: 'G1', color: BlockColor.green, row: 1, col: 3, cells: const [(0, 0), (0, 1), (1, 0), (1, 1)]),
      PuzzleBlock(id: 'B1', color: BlockColor.blue, row: 4, col: 4, cells: const [(0, 1), (1, 0), (1, 1), (1, 2)]),
      PuzzleBlock(id: 'A1', color: BlockColor.amber, row: 1, col: 1, cells: const [(0, 0), (1, 0), (1, 1)]),
      PuzzleBlock(id: 'P1', color: BlockColor.purple, row: 4, col: 0, cells: const [(0, 0), (0, 1)]),
      PuzzleBlock(id: 'P2', color: BlockColor.purple, row: 3, col: 4, cells: const [(0, 0), (1, 0)]),
      PuzzleBlock(id: 'A2', color: BlockColor.amber, row: 1, col: 0, cells: const [(0, 0), (1, 0)]),
      PuzzleBlock(id: 'B2', color: BlockColor.blue, row: 1, col: 6, cells: const [(0, 0), (1, 0), (2, 0)]),
      PuzzleBlock(id: 'R2', color: BlockColor.red, row: 0, col: 2, cells: const [(0, 0), (0, 1), (0, 2)]),
      PuzzleBlock(id: 'G2', color: BlockColor.green, row: 6, col: 2, cells: const [(0, 0), (0, 1), (0, 2)]),
      PuzzleBlock(id: 'B3', color: BlockColor.blue, row: 2, col: 5, cells: const [(0, 0), (1, 0)]),
    ],
  ),
];

// ============================================================================
// VIEW 1: HOME SCREEN
// ============================================================================
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  bool is3DEnabled = true;

  @override
  Widget build(BuildContext context) {
    final sound = SoundManager.instance;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const GameLogoIcon(size: 108),
                const SizedBox(height: 22),
                const Text(
                  'BLOCK OUT',
                  style: TextStyle(
                    color: Color(0xFFFFE0B2),
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'COLOR PUZZLE · MIND SHARPNESS',
                  style: TextStyle(
                    color: Color(0xFFEB5E28),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 36),
                SizedBox(
                  width: 240,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      sound.startMusicIfEnabled();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => GameScreen(
                            initialLevel: 0,
                            initial3DView: is3DEnabled,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.play_arrow_rounded, size: 28),
                    label: const Text(
                      'PLAY NOW',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEB5E28),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: 240,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      sound.startMusicIfEnabled();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LevelsView(is3DEnabled: is3DEnabled),
                        ),
                      );
                    },
                    icon: const Icon(Icons.grid_view_rounded),
                    label: Text(
                      'LEVELS (${kLevels.length})',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFFFE0B2),
                      side: const BorderSide(color: Color(0xFF8D6E63), width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Container(
                  width: 260,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3E2723),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF6D4C41)),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          '3D Perspective View',
                          style: TextStyle(color: Color(0xFFFFE0B2), fontSize: 14),
                        ),
                        secondary: const Icon(
                          Icons.view_in_ar_rounded,
                          color: Color(0xFFFFCC80),
                        ),
                        activeThumbColor: const Color(0xFFEB5E28),
                        value: is3DEnabled,
                        onChanged: (v) => setState(() => is3DEnabled = v),
                      ),
                      SwitchListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Background Music',
                          style: TextStyle(color: Color(0xFFFFE0B2), fontSize: 14),
                        ),
                        secondary: const Icon(
                          Icons.music_note_rounded,
                          color: Color(0xFFFFCC80),
                        ),
                        activeThumbColor: const Color(0xFFEB5E28),
                        value: sound.musicEnabled,
                        onChanged: (_) async {
                          await sound.toggleMusic();
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// VIEW 2: LEVELS MAP SCREEN
// ============================================================================
class LevelsView extends StatefulWidget {
  final bool is3DEnabled;
  const LevelsView({super.key, required this.is3DEnabled});

  @override
  State<LevelsView> createState() => _LevelsViewState();
}

class _LevelsViewState extends State<LevelsView> {
  Color _diffColor(String diff) {
    switch (diff) {
      case 'Easy':
        return const Color(0xFF66BB6A);
      case 'Medium':
        return const Color(0xFFFFA726);
      case 'Hard':
        return const Color(0xFFEF5350);
      case 'Expert':
        return const Color(0xFFAB47BC);
      default:
        return const Color(0xFFEB5E28);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E1D14),
        foregroundColor: const Color(0xFFFFE0B2),
        title: const Text(
          'Select Level',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.18,
        ),
        itemCount: kLevels.length,
        itemBuilder: (context, index) {
          final lv = kLevels[index];
          final stars = kBestStars[index] ?? 0;
          final best = kBestMoves[index];

          return InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GameScreen(
                    initialLevel: index,
                    initial3DView: widget.is3DEnabled,
                  ),
                ),
              );
              setState(() {});
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF4E342E), Color(0xFF3E2723)],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF8D6E63), width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'LV ${index + 1}',
                        style: const TextStyle(
                          color: Color(0xFFFFE0B2),
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _diffColor(lv.difficulty).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: _diffColor(lv.difficulty)),
                        ),
                        child: Text(
                          '${lv.gridSize}×${lv.gridSize} ${lv.difficulty}',
                          style: TextStyle(
                            color: _diffColor(lv.difficulty),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    lv.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFD7CCC8),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(
                          3,
                          (i) => Icon(
                            i < stars
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: const Color(0xFFFFCA28),
                            size: 18,
                          ),
                        ),
                      ),
                      Text(
                        best != null ? 'Best: $best' : 'Par: ${lv.parMoves}',
                        style: const TextStyle(
                          color: Color(0xFFBCAAA4),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ============================================================================
// VIEW 3: 3D TACTILE GAMEPLAY SCREEN
// ============================================================================
class GameScreen extends StatefulWidget {
  final int initialLevel;
  final bool initial3DView;

  const GameScreen({
    super.key,
    required this.initialLevel,
    required this.initial3DView,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late int currentLevelIndex;
  late bool is3DView;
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
    WidgetsBinding.instance.addObserver(this);
    currentLevelIndex = widget.initialLevel;
    is3DView = widget.initial3DView;
    _loadLevel(currentLevelIndex);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  int get gridSize => kLevels[currentLevelIndex].gridSize;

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

    final threshold = cellSize * 0.52;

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
    SoundManager.instance.playPop();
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
    SoundManager.instance.playWin();
    setState(() => levelWon = true);

    final level = kLevels[currentLevelIndex];
    final stars = moves <= level.parMoves
        ? 3
        : (moves <= level.parMoves + 4 ? 2 : 1);

    if ((kBestStars[currentLevelIndex] ?? 0) < stars) {
      kBestStars[currentLevelIndex] = stars;
    }
    if (kBestMoves[currentLevelIndex] == null ||
        moves < kBestMoves[currentLevelIndex]!) {
      kBestMoves[currentLevelIndex] = moves;
    }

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
              backgroundColor: const Color(0xFFEB5E28),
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
    final sound = SoundManager.instance;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top bar with Back, Title, 3D View Toggle, Music Toggle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Color(0xFFFFE0B2)),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const GameLogoIcon(size: 32),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LV ${currentLevelIndex + 1} · ${level.name}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFFFE0B2),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${level.gridSize}×${level.gridSize} · ${level.difficulty}',
                          style: const TextStyle(
                            color: Color(0xFFBCAAA4),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Toggle 3D View',
                    icon: Icon(
                      is3DView
                          ? Icons.view_in_ar_rounded
                          : Icons.crop_square_rounded,
                      color: is3DView
                          ? const Color(0xFFEB5E28)
                          : const Color(0xFFBCAAA4),
                    ),
                    onPressed: () => setState(() => is3DView = !is3DView),
                  ),
                  IconButton(
                    tooltip: 'Toggle Music',
                    icon: Icon(
                      sound.musicEnabled
                          ? Icons.music_note_rounded
                          : Icons.music_off_rounded,
                      color: sound.musicEnabled
                          ? const Color(0xFFFFCA28)
                          : const Color(0xFFBCAAA4),
                    ),
                    onPressed: () async {
                      await sound.toggleMusic();
                      setState(() {});
                    },
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _StatChip(label: 'BLOCKS', value: '${blocks.length}'),
                  _StatChip(label: 'MOVES', value: '$moves'),
                  _StatChip(label: 'TIME', value: _formatTime(secondsElapsed)),
                ],
              ),
            ),

            // 3D Tactile Board
            Expanded(
              child: Center(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final maxSide = min(
                      constraints.maxWidth - 46,
                      constraints.maxHeight - 40,
                    );
                    final boardSide = max(180.0, min(maxSide, 385.0));
                    final cellSize = boardSide / gridSize;
                    final boardSize = cellSize * gridSize;

                    final boardWidget = Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF6D4C41), Color(0xFF4E342E)],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border(
                          top: const BorderSide(color: Color(0xFFA1887F), width: 3),
                          left: const BorderSide(color: Color(0xFF8D6E63), width: 3),
                          right: const BorderSide(color: Color(0xFF5D4037), width: 4),
                          bottom: BorderSide(
                            color: const Color(0xFF3E2723),
                            width: is3DView ? 12 : 5,
                          ),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black54,
                            blurRadius: 22,
                            offset: Offset(0, 14),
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
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: gridSize,
                              ),
                              itemCount: gridSize * gridSize,
                              itemBuilder: (_, __) => Container(
                                margin: const EdgeInsets.all(1.5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF342019),
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: Colors.black26,
                                    width: 0.8,
                                  ),
                                ),
                              ),
                            ),
                            ...level.gates.map(
                              (gate) => _buildGateWidget(gate, cellSize, boardSize),
                            ),
                            ...blocks.map((block) {
                              return AnimatedPositioned(
                                key: ValueKey(block.id),
                                duration: const Duration(milliseconds: 75),
                                curve: Curves.easeOut,
                                left: block.col * cellSize,
                                top: block.row * cellSize,
                                child: GestureDetector(
                                  onPanStart: (_) => _onPanStart(block),
                                  onPanUpdate: (d) =>
                                      _onPanUpdate(block, d, cellSize),
                                  onPanEnd: (_) => _onPanEnd(block),
                                  child: _Polyomino3DBlockWidget(
                                    block: block,
                                    cellSize: cellSize,
                                    depth3D: is3DView,
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    );

                    if (!is3DView) return boardWidget;

                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0011)
                        ..rotateX(-0.20),
                      child: boardWidget,
                    );
                  },
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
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
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _loadLevel(currentLevelIndex),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Restart'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5D4037),
                      foregroundColor: const Color(0xFFFFE0B2),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () =>
                        _loadLevel((currentLevelIndex + 1) % kLevels.length),
                    icon: const Icon(Icons.skip_next_rounded),
                    label: const Text('Next'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEB5E28),
                      foregroundColor: Colors.white,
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
              color: gate.color.primary.withValues(alpha: 0.75),
              blurRadius: 10,
            ),
          ],
        ),
      ),
    );
  }
}

class _Polyomino3DBlockWidget extends StatelessWidget {
  final PuzzleBlock block;
  final double cellSize;
  final bool depth3D;

  const _Polyomino3DBlockWidget({
    required this.block,
    required this.cellSize,
    required this.depth3D,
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
                border: Border(
                  top: BorderSide(color: block.color.light, width: 1.8),
                  left: BorderSide(color: block.color.light, width: 1.5),
                  right: BorderSide(color: block.color.dark, width: 2.0),
                  bottom: BorderSide(
                    color: block.color.dark,
                    width: depth3D ? 5.5 : 2.2,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black54,
                    blurRadius: depth3D ? 6 : 3,
                    offset: Offset(1, depth3D ? 4 : 2),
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
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
