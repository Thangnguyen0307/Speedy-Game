// import 'package:flutter/material.dart';
// import 'package:flame/game.dart';
// import 'package:testdemo/model/home/widget/MapGame.dart';

// class GameRoundWidget extends StatefulWidget {
//   final Map<String, dynamic>? questionData;
//   final int rows;
//   final int cols;
//   final int totalRounds;

//   const GameRoundWidget({
//     super.key,
//     required this.questionData,
//     required this.rows,
//     required this.cols,
//     required this.totalRounds,
//   });

//   @override
//   State<GameRoundWidget> createState() => _GameRoundWidgetState();
// }

// class _GameRoundWidgetState extends State<GameRoundWidget> {
//   int _remainingSeconds = 0;
//   int _currentRound = 0;

//   @override
//   void initState() {
//     super.initState();
//     _startCountdown();
//   }

//   void _startCountdown() {
//     // Giả lập countdown nếu cần
//     final countdown = widget.questionData?['countdown'] ?? 0;
//     if (countdown > 0) {
//       _remainingSeconds = countdown;
//       Future.doWhile(() async {
//         if (_remainingSeconds > 0) {
//           await Future.delayed(const Duration(seconds: 1));
//           setState(() {
//             _remainingSeconds--;
//           });
//           return true;
//         }
//         return false;
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final questionData = widget.questionData;

//     if (questionData == null) {
//       return const Center(child: Text('Waiting question...'));
//     }

//     final gameObjects = questionData['gameObjects'] as List<dynamic>? ?? [];
//     final settings = questionData['settings'] ?? {};
//     final shapeTypes =
//         (settings['shapeTypes'] as List<dynamic>?)
//             ?.map((e) => e.toString())
//             .toList() ??
//         ['square', 'triangle', 'circle', 'hexagon'];
//     final colors =
//         (settings['colors'] as List<dynamic>?)
//             ?.map((e) => e.toString())
//             .toList() ??
//         ['red', 'blue', 'green', 'yellow'];

//     return Column(
//       children: [
//         // Countdown hiển thị trên top
//         if (_remainingSeconds > 0)
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: Text(
//               '⏳ $_remainingSeconds giây',
//               style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//             ),
//           ),

//         // Round hiện tại / tổng rounds
//         Padding(
//           padding: const EdgeInsets.symmetric(vertical: 4),
//           child: Text(
//             'Round ${_currentRound + 1}/${widget.totalRounds}',
//             style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
//           ),
//         ),

//         // Game widget
//         Expanded(
//           child: GameWidget(
//             game: MapGame(
//               rows: widget.rows,
//               cols: widget.cols,
//               gameObjects: gameObjects,
//               shapeTypes: shapeTypes,
//               colors: colors,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
