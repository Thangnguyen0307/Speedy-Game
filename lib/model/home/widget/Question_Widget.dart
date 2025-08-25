import 'dart:convert';
import 'package:flame/cache.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class QuestionWidget extends StatefulWidget {
  final String shape;
  final String color;

  const QuestionWidget({super.key, required this.shape, required this.color});

  @override
  State<QuestionWidget> createState() => _QuestionWidgetState();
}

class _QuestionWidgetState extends State<QuestionWidget> {
  final Map<String, Sprite> _spriteCache = {};
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadSprites();
  }

  Future<void> _loadSprites() async {
    final image = await Images().load('sprites/shapes.png');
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

    setState(() {
      _loaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const SizedBox(width: 40, height: 40);
    }

    final key = '${widget.shape.toLowerCase()}_${widget.color.toLowerCase()}';
    final sprite = _spriteCache[key];

    if (sprite == null) {
      return const Text('🚫 Không tìm thấy hình');
    }

    return CustomPaint(
      size: const Size(40, 40),
      painter: _SpritePainter(sprite),
    );
  }
}

class _SpritePainter extends CustomPainter {
  final Sprite sprite;
  _SpritePainter(this.sprite);

  @override
  void paint(Canvas canvas, Size size) {
    sprite.renderRect(canvas, Rect.fromLTWH(0, 0, size.width, size.height));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
