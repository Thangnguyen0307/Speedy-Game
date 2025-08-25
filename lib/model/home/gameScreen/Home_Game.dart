// import 'dart:ui';
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:provider/provider.dart';
// import 'package:testdemo/model/auth/state/User_Provider.dart';
// import 'package:testdemo/model/home/widget/App_Drawer.dart';

// class HomeScreen extends StatelessWidget {
//   const HomeScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final user = context.watch<UserProvider>().user;

//     return Scaffold(
//       extendBodyBehindAppBar: true,
//       appBar: AppBar(
//         foregroundColor: Colors.white,
//         title: Text('Người chơi ${user!.username}'),
//         backgroundColor: Colors.black.withOpacity(0.25),
//         elevation: 0,
//         centerTitle: true,
//       ),
//       drawer: const AppDrawer(),
//       body: Stack(
//         children: [
//           // Gradient nền + điểm nhấn
//           Positioned.fill(
//             child: DecoratedBox(
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                   colors: [
//                     Color(0xFF0B1020),
//                     Color(0xFF0A0F1A),
//                     Color(0xFF0B1424),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//           // Radial glow nhẹ cho chiều sâu
//           Positioned(
//             top: -120,
//             right: -80,
//             child: _GlowCircle(color: Color(0x3300E5FF), size: 320),
//           ),
//           Positioned(
//             bottom: -140,
//             left: -100,
//             child: _GlowCircle(color: Color(0x33FF3D6E), size: 360),
//           ),

//           // Nội dung
//           Center(
//             child: SingleChildScrollView(
//               padding: const EdgeInsets.fromLTRB(16, 100, 16, 24),
//               child: ConstrainedBox(
//                 constraints: const BoxConstraints(maxWidth: 420),
//                 child: _GlassCard(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.stretch,
//                     children: [
//                       // Tiêu đề
//                       Text(
//                         'Chào mừng',
//                         style: TextStyle(
//                           color: Colors.white.withOpacity(0.92),
//                           fontSize: 22,
//                           fontWeight: FontWeight.w700,
//                           letterSpacing: 0.2,
//                         ),
//                         textAlign: TextAlign.center,
//                       ),
//                       const SizedBox(height: 6),
//                       Text(
//                         'Hãy chọn chế độ bạn muốn',
//                         style: TextStyle(
//                           color: Colors.white.withOpacity(0.64),
//                           fontSize: 14,
//                           fontWeight: FontWeight.w400,
//                         ),
//                         textAlign: TextAlign.center,
//                       ),
//                       const SizedBox(height: 20),
//                       GameButton(
//                         label: 'Tạo sân chơi mới',
//                         icon: Icons.fitness_center_rounded,
//                         gradient: const [Color(0xFF00E5FF), Color(0xFF0099FF)],
//                         onTap: () => context.push('/select-room'),
//                       ),
//                       const SizedBox(height: 14),
//                       GameButton(
//                         label: 'Tìm các sân chơi có sẵn',
//                         icon: Icons.groups_rounded,
//                         gradient: const [Color(0xFFFF6A00), Color(0xFFFF3D6E)],
//                         onTap: () => context.push('/select-room-lobby'),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class GameButton extends StatefulWidget {
//   final String label;
//   final IconData icon;
//   final List<Color> gradient;
//   final VoidCallback onTap;

//   const GameButton({
//     super.key,
//     required this.label,
//     required this.icon,
//     required this.gradient,
//     required this.onTap,
//   });

//   @override
//   State<GameButton> createState() => _GameButtonState();
// }

// class _GameButtonState extends State<GameButton> {
//   bool _pressed = false;

//   @override
//   Widget build(BuildContext context) {
//     return AnimatedScale(
//       duration: const Duration(milliseconds: 90),
//       scale: _pressed ? 0.98 : 1.0,
//       child: Material(
//         color: Colors.transparent,
//         borderRadius: BorderRadius.circular(16),
//         child: InkWell(
//           onTap: widget.onTap,
//           onHighlightChanged: (v) => setState(() => _pressed = v),
//           borderRadius: BorderRadius.circular(16),
//           splashColor: Colors.white.withOpacity(0.12),
//           highlightColor: Colors.white.withOpacity(0.06),
//           child: Ink(
//             height: 56,
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//                 colors: widget.gradient,
//               ),
//               borderRadius: BorderRadius.circular(16),
//               boxShadow: [
//                 BoxShadow(
//                   color: widget.gradient.last.withOpacity(0.35),
//                   blurRadius: 24,
//                   offset: const Offset(0, 10),
//                 ),
//               ],
//             ),
//             child: Row(
//               children: [
//                 const SizedBox(width: 14),
//                 Container(
//                   width: 36,
//                   height: 36,
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.18),
//                     borderRadius: BorderRadius.circular(10),
//                     border: Border.all(
//                       color: Colors.white.withOpacity(0.28),
//                       width: 1,
//                     ),
//                   ),
//                   alignment: Alignment.center,
//                   child: Icon(widget.icon, color: Colors.white, size: 20),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Text(
//                     widget.label,
//                     textAlign: TextAlign.center,
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 16.5,
//                       fontWeight: FontWeight.w700,
//                       letterSpacing: 0.2,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 14),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _GlassCard extends StatelessWidget {
//   final Widget child;
//   const _GlassCard({required this.child});

//   @override
//   Widget build(BuildContext context) {
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(20),
//       child: BackdropFilter(
//         filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
//         child: Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: Colors.white.withOpacity(0.06),
//             borderRadius: BorderRadius.circular(20),
//             border: Border.all(color: Colors.white.withOpacity(0.18), width: 1),
//           ),
//           child: child,
//         ),
//       ),
//     );
//   }
// }

// class _GlowCircle extends StatelessWidget {
//   final Color color;
//   final double size;
//   const _GlowCircle({required this.color, required this.size});

//   @override
//   Widget build(BuildContext context) {
//     return IgnorePointer(
//       child: Container(
//         width: size,
//         height: size,
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           gradient: RadialGradient(
//             colors: [color, Colors.transparent],
//             radius: 0.7,
//           ),
//         ),
//       ),
//     );
//   }
// }
