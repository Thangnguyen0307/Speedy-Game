import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:testdemo/app/env/env.dart';
import 'package:testdemo/model/auth/state/User_Provider.dart';
import 'package:testdemo/share/type/model/Game_Room.dart';
import 'package:testdemo/share/type/model/LeaderBoard_Model.dart';

class GameRoomService {
  static final String _baseUrl = Environment.config.baseUrl;

  Future<List<GameRoom>> fetchPublicRooms({
    required String token,
    int page = 1,
    int limit = 20,
    String? difficulty,
    int? maxPlayers,
  }) async {
    final queryParameters = {
      'page': page.toString(),
      'limit': limit.toString(),
      if (difficulty != null && difficulty.isNotEmpty) 'difficulty': difficulty,
      if (maxPlayers != null) 'maxPlayers': maxPlayers.toString(),
    };

    final uri = Uri.parse(
      '$_baseUrl/gameroom/rooms/public',
    ).replace(queryParameters: queryParameters);

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load rooms: ${response.statusCode}');
    }

    final data = jsonDecode(response.body);
    final List roomsJson = data['data'] ?? [];

    return roomsJson.map((e) => GameRoom.fromJson(e)).toList();
  }

  //top player theo totalscore
  static Future<List<LeaderboardItem>> getLeaderboardTop({
    required BuildContext context,
    int limit = 20,
  }) async {
    final token = await context.read<UserProvider>().accessToken!;

    final url = Uri.parse("$_baseUrl/leaderboard/top?limit=$limit");

    final response = await http.get(
      url,
      headers: {"accept": "application/json", "Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List items = data["items"];
      return items.map((e) => LeaderboardItem.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load leaderboard: ${response.body}");
    }
  }

  //bonus nhân 2 điểm
  static Future<Map<String, dynamic>?> claimEndBonus(
    BuildContext context,
    String sessionId,
  ) async {
    final url = Uri.parse(
      "$_baseUrl/player-sessions/$sessionId/claim-end-bonus",
    );

    final body = jsonEncode({"boostType": "AD_X2"});
    final token = await context.read<UserProvider>().accessToken!;

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: body,
      );

      if (response.statusCode == 200) {
        print("Claimed end bonus successfully: ${response.body}");
        return jsonDecode(response.body);
      } else {
        print("Failed to claim bonus: ${response.body}");
      }
    } catch (e) {
      print("Error claim bonus: $e");
    }
    return null;
  }
}
