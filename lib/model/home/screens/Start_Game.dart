// import 'dart:async';
// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:flutter_animate/flutter_animate.dart';

// class StartGame extends StatefulWidget {
//   const StartGame({super.key});

//   @override
//   State<StartGame> createState() => _StartGameState();
// }

// class _StartGameState extends State<StartGame> {
//   static const int rows = 10;
//   static const int columns = 6;
//   static const int totalCells = rows * columns;

//   bool isRunning = false;
//   bool showCountdown = false;
//   int countdown = 3;

//   Timer? gameTimer;
//   Timer? countdownTimer;
//   bool showPlayerList = true;
//   bool showStartText = false;

//   late List<int> activePositions;

//   @override
//   void initState() {
//     super.initState();
//     activePositions = [];
//   }

//   void _generateRandomPositions() {
//     final random = Random();
//     int numberOfImages = random.nextInt(totalCells) + 1;
//     final positions = <int>{};
//     while (positions.length < numberOfImages) {
//       positions.add(random.nextInt(totalCells));
//     }
//     activePositions = positions.toList();
//   }

//   void _startCountdown() {
//     setState(() {
//       showCountdown = true;
//       countdown = 3;
//       showStartText = false;
//     });

//     countdownTimer?.cancel();
//     countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       setState(() {
//         countdown--;
//         if (countdown == 0) {
//           showStartText = true;

//           _generateRandomPositions();
//           _startGame();

//           Future.delayed(const Duration(milliseconds: 500), () {
//             setState(() {
//               showCountdown = false;
//               showStartText = false;
//             });
//           });

//           timer.cancel();
//         }
//       });
//     });
//   }

//   void _startGame() {
//     if (isRunning) return;
//     setState(() {
//       isRunning = true;
//     });

//     gameTimer = Timer.periodic(const Duration(seconds: 3), (t) {
//       setState(() {
//         _generateRandomPositions();
//       });
//     });
//   }

//   void _endGame() {
//     gameTimer?.cancel();
//     countdownTimer?.cancel();
//     setState(() {
//       isRunning = false;
//       showCountdown = false;
//       activePositions.clear();
//     });
//   }

//   Widget _buildCell(int index) {
//     if (activePositions.contains(index)) {
//       return ClipRRect(
//         borderRadius: BorderRadius.circular(0),
//         child: Image.asset("assets/image1.jpg", fit: BoxFit.cover)
//             .animate(onPlay: (controller) => controller.repeat())
//             .scale(
//               begin: const Offset(1, 1),
//               end: const Offset(1.1, 1.1),
//               duration: 600.ms,
//               curve: Curves.easeInOut,
//             )
//             .then()
//             .scale(
//               begin: const Offset(1.1, 1.1),
//               end: const Offset(1, 1),
//               duration: 600.ms,
//               curve: Curves.easeInOut,
//             ),
//       );
//     } else {
//       return Container(color: Colors.black);
//     }
//   }

//   @override
//   void dispose() {
//     gameTimer?.cancel();
//     countdownTimer?.cancel();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     const double questionHeight = 60;
//     const double buttonAreaHeight = 100;
//     const double bannerHeight = 50;

//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         backgroundColor: Colors.grey[900],
//         title: const Text(
//           "Tay nhanh hơn não",
//           style: TextStyle(color: Colors.white),
//         ),
//         actions: [
//           PopupMenuButton<String>(
//             icon: const Icon(Icons.settings, color: Colors.white),
//             onSelected: (value) {
//               if (value == 'audio') {
//                 // TODO: xử lý mở/tắt âm thanh
//                 debugPrint("Chọn Audio");
//               } else if (value == 'meme') {
//                 // TODO: xử lý chọn ảnh meme
//                 debugPrint("Chọn Ảnh meme");
//               }
//             },
//             itemBuilder:
//                 (context) => [
//                   const PopupMenuItem(value: 'audio', child: Text("Audio")),
//                   const PopupMenuItem(value: 'meme', child: Text("Ảnh meme")),
//                 ],
//           ),
//           const SizedBox(width: 12),
//         ],
//       ),
//       body: Column(
//         children: [
//           // Phần câu hỏi
//           Container(
//             height: questionHeight,
//             alignment: Alignment.center,
//             child: const Text(
//               "Có bao nhiêu ảnh trong màn hình ?",
//               style: TextStyle(fontSize: 16),
//             ),
//           ),

//           // GridView
//           Expanded(
//             child: Stack(
//               children: [
//                 GridView.builder(
//                   physics: const NeverScrollableScrollPhysics(),
//                   padding: const EdgeInsets.symmetric(horizontal: 16),
//                   itemCount: totalCells,
//                   gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                     crossAxisCount: columns,
//                     mainAxisSpacing: 1,
//                     crossAxisSpacing: 1,
//                     childAspectRatio: 1.1,
//                   ),
//                   itemBuilder: (context, index) => _buildCell(index),
//                 ),

//                 if (showCountdown || showStartText)
//                   Container(
//                     alignment: Alignment.center,
//                     child: Text(
//                       showStartText ? "Bắt đầu" : "$countdown",
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 56,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ),

//           Container(
//             height: buttonAreaHeight,
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 IconButton(
//                   icon: const Icon(Icons.shopping_bag, color: Colors.brown),
//                   iconSize: 28,
//                   onPressed: () {
//                     // TODO: Mở túi đồ
//                   },
//                 ),

//                 Container(
//                   width: 130,
//                   height: 45,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(12),
//                     gradient: LinearGradient(
//                       colors:
//                           isRunning
//                               ? [Colors.redAccent, Colors.deepOrange]
//                               : [Colors.blueAccent, Colors.cyan],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black26,
//                         offset: Offset(0, 4),
//                         blurRadius: 6,
//                       ),
//                     ],
//                   ),
//                   child: ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       elevation: 0,
//                       backgroundColor: Colors.transparent,
//                       shadowColor: Colors.transparent,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     onPressed: isRunning ? _endGame : _startCountdown,
//                     child: Text(
//                       isRunning ? "⏹ Dừng" : "▶ Bắt đầu",
//                       style: const TextStyle(
//                         fontSize: 15,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ),
//                 ),

//                 Container(
//                   child: PopupMenuButton<String>(
//                     icon: const Icon(Icons.more_vert, color: Colors.black87),
//                     onSelected: (value) {
//                       if (value == 'players') {
//                         setState(() {
//                           showPlayerList = !showPlayerList;
//                         });
//                       }
//                     },
//                     itemBuilder:
//                         (context) => [
//                           PopupMenuItem(
//                             value: 'players',
//                             child: Text(
//                               showPlayerList ? "Danh sách" : "Danh sách",
//                             ),
//                           ),
//                         ],
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Banner ads
//           Container(
//             height: bannerHeight,
//             width: double.infinity,
//             color: Colors.orangeAccent,
//             alignment: Alignment.center,
//             child: const Text("Banner Ads", style: TextStyle(fontSize: 18)),
//           ),
//         ],
//       ),
//     );
//   }
// }
