import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game_logic.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const Game2048App());
}

class Game2048App extends StatelessWidget {
  const Game2048App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '2048',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFEDC22E)),
        useMaterial3: true,
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late GameLogic game;
  final FocusNode _focusNode = FocusNode();
  late AnimationController _moveController;
  late AnimationController _scaleController;

  @override
  void initState() {
    super.initState();
    game = GameLogic();
    _moveController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _moveController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  void _handleSwipe(String direction) {
    if (game.gameOver) return;
    
    bool moved = game.move(direction);
    if (moved) {
      _moveController.forward(from: 0);
      _scaleController.forward(from: 0);
    }
    setState(() {});
  }

  void _newGame() {
    setState(() {
      game.initGame();
    });
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      String? direction;
      if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
        direction = 'up';
      } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
        direction = 'down';
      } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
        direction = 'left';
      } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
        direction = 'right';
      }
      if (direction != null) {
        _handleSwipe(direction);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF8EF),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 16),
                    _buildScoreBoard(),
                    const SizedBox(height: 8),
                    _buildInstructions(),
                    const SizedBox(height: 16),
                    _buildGameBoard(),
                    const SizedBox(height: 16),
                    if (game.gameOver || game.won) _buildGameOverBanner(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFEDC22E),
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Text(
            '2048',
            style: TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        ElevatedButton.icon(
          onPressed: _newGame,
          icon: const Icon(Icons.refresh, size: 20),
          label: const Text('New Game'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF8F7A66),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScoreBoard() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(child: _buildScoreBox('SCORE', game.score, isMain: true)),
        const SizedBox(width: 12),
        Expanded(child: _buildScoreBox('BEST', game.bestScore, isMain: false)),
      ],
    );
  }

  Widget _buildScoreBox(String label, int value, {bool isMain = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isMain ? const Color(0xFFBBADA0) : const Color(0xFFCDC1B4),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: const Color(0xFFEEE4DA),
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$value',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructions() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        'Use arrow keys or swipe to move tiles',
        style: TextStyle(
          color: const Color(0xFF776E65).withOpacity(0.7),
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildGameBoard() {
    return GestureDetector(
      onVerticalDragEnd: (details) {
        if (details.primaryVelocity! < -50) {
          _handleSwipe('up');
        } else if (details.primaryVelocity! > 50) {
          _handleSwipe('down');
        }
      },
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity! < -50) {
          _handleSwipe('left');
        } else if (details.primaryVelocity! > 50) {
          _handleSwipe('right');
        }
      },
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFBBADA0),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final boardSize = constraints.maxWidth;
              final padding = 10.0;
              final spacing = 10.0;
              final tileSize = (boardSize - padding * 2 - spacing * 3) / 4;

              return Padding(
                padding: EdgeInsets.all(padding),
                child: Stack(
                  children: [
                    // Background grid
                    _buildBackgroundGrid(tileSize, spacing),
                    // Animated tiles
                    ..._buildAnimatedTiles(tileSize, spacing),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBackgroundGrid(double tileSize, double spacing) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: spacing,
        crossAxisSpacing: spacing,
      ),
      itemCount: 16,
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFFCDC1B4),
            borderRadius: BorderRadius.circular(8),
          ),
        );
      },
    );
  }

  List<Widget> _buildAnimatedTiles(double tileSize, double spacing) {
    return game.tiles.map((tile) {
      final targetX = tile.col * (tileSize + spacing);
      final targetY = tile.row * (tileSize + spacing);

      return AnimatedPositioned(
        key: ValueKey(tile.id),
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        left: targetX,
        top: targetY,
        width: tileSize,
        height: tileSize,
        child: _buildAnimatedTile(tile, tileSize),
      );
    }).toList();
  }

  Widget _buildAnimatedTile(Tile tile, double tileSize) {
    Widget tileWidget = Container(
      decoration: BoxDecoration(
        color: _getTileColor(tile.value),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              '${tile.value}',
              style: TextStyle(
                fontSize: tile.value > 512 ? 32 : (tile.value > 64 ? 38 : 44),
                fontWeight: FontWeight.bold,
                color: tile.value <= 4 ? const Color(0xFF776E65) : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );

    // Add pop animation for new or merged tiles
    if (tile.isNew || tile.isMerged) {
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutBack,
        builder: (context, value, child) {
          return Transform.scale(
            scale: value,
            child: child,
          );
        },
        child: tileWidget,
      );
    }

    return tileWidget;
  }

  Color _getTileColor(int value) {
    switch (value) {
      case 2:
        return const Color(0xFFEEE4DA);
      case 4:
        return const Color(0xFFEDE0C8);
      case 8:
        return const Color(0xFFF2B179);
      case 16:
        return const Color(0xFFF59563);
      case 32:
        return const Color(0xFFF67C5F);
      case 64:
        return const Color(0xFFF65E3B);
      case 128:
        return const Color(0xFFEDCF72);
      case 256:
        return const Color(0xFFEDCC61);
      case 512:
        return const Color(0xFFEDC850);
      case 1024:
        return const Color(0xFFEDC53F);
      case 2048:
        return const Color(0xFFEDC22E);
      default:
        return const Color(0xFF3C3A32);
    }
  }

  Widget _buildGameOverBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: game.won ? const Color(0xFFEDC22E) : const Color(0xFF776E65),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            game.won ? '🎉 You Won!' : 'Game Over!',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Final Score: ${game.score}',
            style: const TextStyle(
              fontSize: 18,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _newGame,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF776E65),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Play Again',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
