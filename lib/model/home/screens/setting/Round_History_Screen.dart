import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:testdemo/app/ads/FooterAdManager.dart';
import 'package:testdemo/model/auth/state/Sound_Provider.dart';
import 'package:testdemo/share/type/data/DBHelper.dart';

class RoundHistoryScreen extends StatefulWidget {
  final int gameId;
  final String userId;

  const RoundHistoryScreen({
    super.key,
    required this.gameId,
    required this.userId,
  });

  @override
  State<RoundHistoryScreen> createState() => _RoundHistoryScreenState();
}

class _RoundHistoryScreenState extends State<RoundHistoryScreen> {
  late Future<List<Map<String, dynamic>>> _roundsFuture;
  double _leadingScale = 1.0;
  double _actionScale = 1.0;

  @override
  void initState() {
    super.initState();
    _roundsFuture = DBHelper().getRoundsByGame(widget.gameId, widget.userId);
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
          "assets/png/round.png",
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
                    Container(
                      height: colHeight,
                      // color: Colors.white70,
                      padding: const EdgeInsets.only(
                        left: 20,
                        right: 16,
                        top: 20,
                        bottom: 16,
                      ),
                      child: FutureBuilder<List<Map<String, dynamic>>>(
                        future: _roundsFuture,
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
                          final rounds = snapshot.data ?? [];
                          if (rounds.isEmpty) {
                            return const Center(
                              child: Text("Game chưa có round nào"),
                            );
                          }

                          return ListView.separated(
                            padding: EdgeInsets.zero,
                            itemCount: rounds.length,
                            separatorBuilder:
                                (_, __) => const Divider(
                                  height: 0.05,
                                  color: Colors.black38,
                                ),
                            itemBuilder: (context, index) {
                              final round = rounds[index];
                              final rawTime = round['startTime'] as String;
                              DateTime parsedTime =
                                  DateTime.tryParse(rawTime) ?? DateTime.now();
                              String formattedTime = DateFormat(
                                "dd/MM/yyyy - HH:mm:ss",
                              ).format(parsedTime);

                              final endTime = round['endTime'] as String;
                              DateTime parsedEndTime =
                                  DateTime.tryParse(endTime) ?? DateTime.now();
                              String formattedEndTime = DateFormat(
                                "dd/MM/yyyy - HH:mm:ss",
                              ).format(parsedEndTime);
                              return ListTile(
                                // leading: CircleAvatar(
                                //   child: Text("${round['roundNumber']}"),
                                // ),
                                title: Text(
                                  "Round #${round['roundNumber']}",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.black,
                                  ),
                                ),
                                subtitle: Text(
                                  "Start: $formattedTime\nEnd: $formattedEndTime",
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
