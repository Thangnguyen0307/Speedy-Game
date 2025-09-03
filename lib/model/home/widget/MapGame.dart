import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/services.dart';

class MapGame extends FlameGame {
  final int rows;
  final int cols;
  List<dynamic> gameObjects;

  final Map<String, Sprite> _spriteCache = {};

  _MapRenderer? _renderer; // dùng nullable thay vì late

  MapGame({required this.rows, required this.cols, List<dynamic>? gameObjects})
    : gameObjects = gameObjects ?? [];
  @override
  Color backgroundColor() => const Color(0x00000000);

  @override
  Future<void> onLoad() async {
    await _preloadSprites();

    _renderer = _MapRenderer(
      rows: rows,
      cols: cols,
      gameObjects: gameObjects,
      spriteCache: _spriteCache,
    )..size = size;

    add(_renderer!);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (_renderer != null) {
      _renderer!.size = size;
    }
  }

  Future<void> _preloadSprites() async {
    final image = await images.load('sprites/shapes.png');
    final jsonString = await rootBundle.loadString(
      'assets/images/sprites/shapes.json',
    );
    final Map<String, dynamic> atlasData = json.decode(jsonString);
    final frames = atlasData['frames'] as Map<String, dynamic>;

    for (final entry in frames.entries) {
      final key = entry.key;
      final frame = entry.value['frame'];
      final x = (frame['x'] as num).toDouble();
      final y = (frame['y'] as num).toDouble();
      final w = (frame['w'] as num).toDouble();
      final h = (frame['h'] as num).toDouble();

      _spriteCache[key] = Sprite(
        image,
        srcPosition: Vector2(x, y),
        srcSize: Vector2(w, h),
      );
    }
  }

  /// Cập nhật danh sách gameObjects realtime
  void updateObjects(List<dynamic> newObjects) {
    gameObjects = newObjects;
    _renderer?.updateObjects(newObjects);
  }
}

class _MapRenderer extends PositionComponent {
  final int rows;
  final int cols;
  List<dynamic> gameObjects;
  final Map<String, Sprite> spriteCache;

  _MapRenderer({
    required this.rows,
    required this.cols,
    required this.gameObjects,
    required this.spriteCache,
  });

  // Grid trong suốt (ẩn)
  final Paint _gridPaint = Paint()..color = const Color(0x00000000);

  // Thời gian tích luỹ để animate
  double _time = 0;

  // Tham số nhún: tần số & biên độ
  // freq: số chu kỳ/giây; amp: biên độ nhún (0 → 0.1 = 10%)
  final double freq = 1.6;
  final double amp = 0.10; // 10% nhưng ta sẽ clamp để không vượt cell

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final w = size.x;
    final h = size.y;
    if (w == 0 || h == 0) return;

    // Chú ý: rows là số cột theo trục X, cols là số hàng theo trục Y
    final cellWidth = w / rows;
    final cellHeight = h / cols;

    // (Tuỳ chọn) Vẽ grid nếu muốn thấy ô (hiện đang 100% trong suốt)
    for (int y = 0; y < cols; y++) {
      for (int x = 0; x < rows; x++) {
        final rect = Rect.fromLTWH(
          x * cellWidth,
          y * cellHeight,
          cellWidth - 2,
          cellHeight - 2,
        );
        canvas.drawRect(rect, _gridPaint);
      }
    }

    // Padding để sprite không chạm viền khi nhún
    const double pad = 6.0;
    final usableW = math.max(0.0, cellWidth - pad);
    final usableH = math.max(0.0, cellHeight - pad);
    final baseSize = math.min(usableW, usableH); // luôn là hình vuông đẹp

    for (final obj in gameObjects) {
      final pos = obj['position'] ?? {};
      final int gx = (pos['x'] ?? 0) as int; // grid x
      final int gy = (pos['y'] ?? 0) as int; // grid y

      final shape = (obj['shape']?.toString().toLowerCase() ?? 'square');
      final color = (obj['color']?.toString().toLowerCase() ?? 'red');
      final key = '${shape}_$color';

      final sprite = spriteCache[key];
      if (sprite == null) continue;

      // Tâm của cell
      final cx = gx * cellWidth + cellWidth / 2;
      final cy = gy * cellHeight + cellHeight / 2;

      // Pha riêng cho mỗi ô để nhún lệch nhau (đỡ “đồng ca”)
      final phase = ((gx * 13 + gy * 7) % 360) * math.pi / 180.0;

      // scale s ∈ [0.9, 1.0] ⇒ không tràn ô
      final sin01 = (math.sin(2 * math.pi * freq * _time + phase) + 1) * 0.5;
      final double s = 1.0 - amp + amp * sin01; // 1-amp .. 1.0

      final drawSize = baseSize * s;
      final left = cx - drawSize / 2;
      final top = cy - drawSize / 2;

      final shadowPaint =
          Paint()
            ..color = const Color(0x55000000) // màu đen mờ
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      final shadowRect = Rect.fromLTWH(
        left + 3, // lệch nhẹ sang phải
        top + 3, // lệch nhẹ xuống dưới
        drawSize,
        drawSize,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(shadowRect, Radius.circular(drawSize * 0.2)),
        shadowPaint,
      );

      sprite.renderRect(canvas, Rect.fromLTWH(left, top, drawSize, drawSize));
    }
  }

  /// Cập nhật object mà không remove/add component
  void updateObjects(List<dynamic> newObjects) {
    gameObjects = newObjects;
  }
}
