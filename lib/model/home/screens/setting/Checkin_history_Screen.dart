import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:testdemo/app/ads/FooterAdManager.dart';
import 'package:testdemo/model/auth/state/Sound_Provider.dart';
import 'package:testdemo/model/auth/state/User_Provider.dart';
import 'package:testdemo/share/type/data/DBHelper.dart';
import 'package:provider/provider.dart';

class CheckinHistoryScreen extends StatefulWidget {
  const CheckinHistoryScreen({super.key});

  @override
  State<CheckinHistoryScreen> createState() => _CheckinHistoryScreenState();
}

class _CheckinHistoryScreenState extends State<CheckinHistoryScreen> {
  late Future<List<Map<String, dynamic>>> _checkinFuture;
  late Future<int> _totalDaysFuture;
  late Future<int> _totalStreakFuture;
  double _leadingScale = 1.0;
  double _actionScale = 1.0;

  @override
  void initState() {
    super.initState();
    final user = context.read<UserProvider>().user;
    _checkinFuture = DBHelper().getAllAttendance(user!.id);
    _totalDaysFuture = DBHelper().getAttendanceDays(user.id);
    _totalStreakFuture = DBHelper().getAttendanceStreak(user.id);
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    double bgWidth = screenWidth * 0.98;
    if (bgWidth > 550) {
      bgWidth = 550;
    }
    double bgHeight = screenHeight * 0.67;
    if (bgHeight > 1400) {
      bgHeight = 1400;
    }
    double colHeight = screenHeight * 0.5;
    if (colHeight > 800) {
      colHeight = 800;
    }
    double sumHeight = screenHeight * 0.05;
    if (sumHeight > 100) {
      sumHeight = 100;
    }
    double sumWidth = screenWidth * 0.4;
    if (sumWidth > 550) {
      sumWidth = 550;
    }
    double logoWidth = screenWidth * 0.4;
    if (logoWidth > 350) {
      logoWidth = 350;
    }
    double logoHeight = screenHeight * 0.06;
    if (logoHeight > 300) {
      logoHeight = 300;
    }
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Image.asset(
          "assets/png/checkin.png",
          width: logoWidth,
          height: logoHeight,
          fit: BoxFit.fill,
        ),
        backgroundColor: Colors.transparent,
        leading: InkWell(
          borderRadius: BorderRadius.circular(8),
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          onTap: () => Navigator.pop(context),
          onHighlightChanged: (isPressed) {
            setState(() => _leadingScale = isPressed ? 0.8 : 1.0);
          },
          child: AnimatedScale(
            scale: _leadingScale,
            duration: const Duration(milliseconds: 50),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Image.asset('assets/png/back.png', fit: BoxFit.contain),
            ),
          ),
        ),
        actions: [
          Consumer<SoundProvider>(
            builder: (context, soundProvider, _) {
              return InkWell(
                borderRadius: BorderRadius.circular(8),
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTap: () {
                  soundProvider.toggleMute(); // chỉ gọi Provider
                },
                onHighlightChanged: (isPressed) {
                  setState(() => _actionScale = isPressed ? 0.8 : 1.0);
                },
                child: AnimatedScale(
                  scale: _actionScale,
                  duration: const Duration(milliseconds: 50),
                  child: Image.asset(
                    soundProvider.isMuted
                        ? 'assets/png/novolum.png' // khi mute
                        : 'assets/png/volum.png', // khi có âm
                    fit: BoxFit.contain,
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset("assets/png/banner.png", fit: BoxFit.cover),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: double.infinity,
              maxHeight: double.infinity,
            ),
            child: Center(
              child: Container(
                width: bgWidth,
                height: bgHeight,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage("assets/png/drawer.png"),
                    fit: BoxFit.fill,
                  ),
                ),
                padding: const EdgeInsets.only(top: 26, bottom: 26),
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: sumHeight,
                          width: sumWidth,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage("assets/png/text.png"),
                              fit: BoxFit.fill,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: FutureBuilder<int>(
                            future: _totalDaysFuture,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const CircularProgressIndicator();
                              }
                              final total = snapshot.data ?? 0;
                              return Text(
                                "Date: $total",
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 15),
                        Container(
                          height: sumHeight,
                          width: sumWidth,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage("assets/png/text.png"),
                              fit: BoxFit.fill,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: FutureBuilder<int>(
                            future: _totalStreakFuture,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const CircularProgressIndicator();
                              }
                              final total = snapshot.data ?? 0;
                              return Text(
                                "Streak: $total",
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    Container(
                      height: colHeight,
                      // color: Colors.white70,
                      child: FutureBuilder<List<Map<String, dynamic>>>(
                        future: _checkinFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          if (snapshot.hasError) {
                            return Center(
                              child: Text("Lỗi: ${snapshot.error}"),
                            );
                          }
                          final data = snapshot.data ?? [];
                          if (data.isEmpty) {
                            return const Center(
                              child: Text("Chưa có lịch sử điểm danh"),
                            );
                          }

                          return ListView.separated(
                            padding: const EdgeInsets.only(left: 26, right: 26),
                            itemCount: data.length,
                            separatorBuilder:
                                (_, __) => const Divider(
                                  height: 0.5,
                                  color: Colors.black54,
                                ),
                            itemBuilder: (context, index) {
                              final item = data[index];
                              final checkInDate = item['checkInDate'] as String;
                              final rawTime = item['checkInTime'] as String;
                              DateTime parsedTime =
                                  DateTime.tryParse(rawTime) ?? DateTime.now();
                              String formattedTime = DateFormat(
                                "dd/MM/yyyy - HH:mm",
                              ).format(parsedTime);

                              return ListTile(
                                title: Text(
                                  "Date: $checkInDate",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.black,
                                  ),
                                ),
                                subtitle: Text(
                                  "Check-in time: $formattedTime",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black54,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: const FooterAdManager(),
          ),
        ],
      ),
    );
  }
}
