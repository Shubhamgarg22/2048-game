import 'dart:math';

class Tile {
  int value;
  int row;
  int col;
  int? prevRow;
  int? prevCol;
  bool isNew;
  bool isMerged;
  final int id;
  static int _nextId = 0;

  Tile({
    required this.value,
    required this.row,
    required this.col,
    this.isNew = false,
    this.isMerged = false,
  }) : id = _nextId++;

  Tile copyWith({
    int? value,
    int? row,
    int? col,
    int? prevRow,
    int? prevCol,
    bool? isNew,
    bool? isMerged,
  }) {
    final tile = Tile(
      value: value ?? this.value,
      row: row ?? this.row,
      col: col ?? this.col,
      isNew: isNew ?? false,
      isMerged: isMerged ?? false,
    );
    tile.prevRow = prevRow ?? this.prevRow;
    tile.prevCol = prevCol ?? this.prevCol;
    return tile;
  }
}

class GameLogic {
  static const int gridSize = 4;
  List<Tile> tiles = [];
  int score = 0;
  int bestScore = 0;
  bool gameOver = false;
  bool won = false;
  final Random _random = Random();

  GameLogic() {
    initGame();
  }

  void initGame() {
    tiles = [];
    score = 0;
    gameOver = false;
    won = false;
    _addNewTile();
    _addNewTile();
  }

  List<List<int>> get board {
    List<List<int>> grid = List.generate(gridSize, (_) => List.filled(gridSize, 0));
    for (var tile in tiles) {
      grid[tile.row][tile.col] = tile.value;
    }
    return grid;
  }

  void _addNewTile() {
    List<List<int>> grid = board;
    List<List<int>> emptyTiles = [];
    for (int i = 0; i < gridSize; i++) {
      for (int j = 0; j < gridSize; j++) {
        if (grid[i][j] == 0) {
          emptyTiles.add([i, j]);
        }
      }
    }
    if (emptyTiles.isNotEmpty) {
      var randomTile = emptyTiles[_random.nextInt(emptyTiles.length)];
      tiles.add(Tile(
        value: _random.nextInt(10) < 9 ? 2 : 4,
        row: randomTile[0],
        col: randomTile[1],
        isNew: true,
      ));
    }
  }

  bool move(String direction) {
    // Reset animation states
    for (var tile in tiles) {
      tile.prevRow = tile.row;
      tile.prevCol = tile.col;
      tile.isNew = false;
      tile.isMerged = false;
    }

    bool changed = false;

    switch (direction) {
      case 'left':
        changed = _moveLeft();
        break;
      case 'right':
        changed = _moveRight();
        break;
      case 'up':
        changed = _moveUp();
        break;
      case 'down':
        changed = _moveDown();
        break;
    }

    if (changed) {
      _addNewTile();
      if (score > bestScore) bestScore = score;
      _checkGameOver();
    }
    return changed;
  }

  bool _moveLeft() {
    bool changed = false;
    for (int row = 0; row < gridSize; row++) {
      List<Tile> rowTiles = tiles.where((t) => t.row == row).toList();
      rowTiles.sort((a, b) => a.col.compareTo(b.col));
      
      int targetCol = 0;
      Tile? lastMerged;
      
      for (var tile in rowTiles) {
        if (lastMerged != null && lastMerged.value == tile.value && lastMerged.col == targetCol - 1) {
          // Merge
          lastMerged.value *= 2;
          lastMerged.isMerged = true;
          score += lastMerged.value;
          if (lastMerged.value == 2048) won = true;
          tiles.remove(tile);
          changed = true;
          lastMerged = null;
        } else {
          if (tile.col != targetCol) {
            changed = true;
          }
          tile.col = targetCol;
          lastMerged = tile;
          targetCol++;
        }
      }
    }
    return changed;
  }

  bool _moveRight() {
    bool changed = false;
    for (int row = 0; row < gridSize; row++) {
      List<Tile> rowTiles = tiles.where((t) => t.row == row).toList();
      rowTiles.sort((a, b) => b.col.compareTo(a.col));
      
      int targetCol = gridSize - 1;
      Tile? lastMerged;
      
      for (var tile in rowTiles) {
        if (lastMerged != null && lastMerged.value == tile.value && lastMerged.col == targetCol + 1) {
          lastMerged.value *= 2;
          lastMerged.isMerged = true;
          score += lastMerged.value;
          if (lastMerged.value == 2048) won = true;
          tiles.remove(tile);
          changed = true;
          lastMerged = null;
        } else {
          if (tile.col != targetCol) {
            changed = true;
          }
          tile.col = targetCol;
          lastMerged = tile;
          targetCol--;
        }
      }
    }
    return changed;
  }

  bool _moveUp() {
    bool changed = false;
    for (int col = 0; col < gridSize; col++) {
      List<Tile> colTiles = tiles.where((t) => t.col == col).toList();
      colTiles.sort((a, b) => a.row.compareTo(b.row));
      
      int targetRow = 0;
      Tile? lastMerged;
      
      for (var tile in colTiles) {
        if (lastMerged != null && lastMerged.value == tile.value && lastMerged.row == targetRow - 1) {
          lastMerged.value *= 2;
          lastMerged.isMerged = true;
          score += lastMerged.value;
          if (lastMerged.value == 2048) won = true;
          tiles.remove(tile);
          changed = true;
          lastMerged = null;
        } else {
          if (tile.row != targetRow) {
            changed = true;
          }
          tile.row = targetRow;
          lastMerged = tile;
          targetRow++;
        }
      }
    }
    return changed;
  }

  bool _moveDown() {
    bool changed = false;
    for (int col = 0; col < gridSize; col++) {
      List<Tile> colTiles = tiles.where((t) => t.col == col).toList();
      colTiles.sort((a, b) => b.row.compareTo(a.row));
      
      int targetRow = gridSize - 1;
      Tile? lastMerged;
      
      for (var tile in colTiles) {
        if (lastMerged != null && lastMerged.value == tile.value && lastMerged.row == targetRow + 1) {
          lastMerged.value *= 2;
          lastMerged.isMerged = true;
          score += lastMerged.value;
          if (lastMerged.value == 2048) won = true;
          tiles.remove(tile);
          changed = true;
          lastMerged = null;
        } else {
          if (tile.row != targetRow) {
            changed = true;
          }
          tile.row = targetRow;
          lastMerged = tile;
          targetRow--;
        }
      }
    }
    return changed;
  }

  void _checkGameOver() {
    List<List<int>> grid = board;
    
    // Check for empty cells
    for (int i = 0; i < gridSize; i++) {
      for (int j = 0; j < gridSize; j++) {
        if (grid[i][j] == 0) return;
      }
    }

    // Check for possible merges
    for (int i = 0; i < gridSize; i++) {
      for (int j = 0; j < gridSize - 1; j++) {
        if (grid[i][j] == grid[i][j + 1]) return;
      }
    }
    for (int i = 0; i < gridSize - 1; i++) {
      for (int j = 0; j < gridSize; j++) {
        if (grid[i][j] == grid[i + 1][j]) return;
      }
    }

    gameOver = true;
  }
}
