import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:testdemo/app/env/env.dart';
import 'package:testdemo/share/type/model/Auth_Response_Model.dart';
import 'package:http_parser/http_parser.dart';
import 'package:testdemo/share/type/model/User_Model.dart';

class AuthService {
  static final String _baseUrl = Environment.config.baseUrl;

  //login
  Future<AuthResponseModel> login(String email, String password) async {
    final url = Uri.parse('$_baseUrl/auth/login');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'accept': 'application/json',
      },
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return AuthResponseModel.fromJson(data);
    } else {
      throw Exception('Login failed: ${response.body}');
    }
  }

  //refresh token
  Future<String?> refreshToken(String refreshToken) async {
    final url = Uri.parse('$_baseUrl/auth/refresh');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'accept': 'application/json',
      },
      body: jsonEncode({'refreshToken': refreshToken}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['accessToken'];
    } else {
      return null;
    }
  }

  Future<bool> logout({
    required String refreshToken,
    required String accessToken,
  }) async {
    final url = Uri.parse('$_baseUrl/auth/logout');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'accept': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode({'refreshToken': refreshToken}),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      print('Logout failed: ${response.body}');
      return false;
    }
  }

  //register
  Future<void> register(String username, String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 201) {
      return;
    } else {
      throw Exception(
        jsonDecode(response.body)['message'] ?? 'Đăng ký thất bại',
      );
    }
  }

  //verify otp
  Future<bool> verifyEmailOtp(String email, String otp) async {
    final url = Uri.parse('$_baseUrl/auth/verify-email');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'accept': 'application/json',
      },
      body: jsonEncode({'email': email, 'otp': otp}),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      print('Verify OTP failed: ${response.body}');
      return false;
    }
  }

  //resend otp
  Future<bool> resendOtp(String email) async {
    final url = Uri.parse('$_baseUrl/auth/resend-verify-email');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'accept': 'application/json',
      },
      body: jsonEncode({'email': email}),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      print('Resend OTP failed: ${response.body}');
      return false;
    }
  }

  //forgotpassword
  Future<bool> forgotPassword(String email) async {
    final url = Uri.parse('$_baseUrl/auth/forgot-password');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'accept': 'application/json',
      },
      body: jsonEncode({'email': email}),
    );
    return response.statusCode == 200;
  }

  //verify otp password
  Future<bool> resetPassword(
    String email,
    String otp,
    String newPassword,
  ) async {
    final url = Uri.parse('$_baseUrl/auth/reset-password');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'accept': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'otp': otp,
        'newPassword': newPassword,
      }),
    );
    return response.statusCode == 200;
  }

  static Future<Map<String, dynamic>> updateProfile({
    required String token,
    File? avatar,
    String? bio,
  }) async {
    final url = Uri.parse("$_baseUrl/user/profile");

    var request = http.MultipartRequest("PATCH", url);
    request.headers["Authorization"] = "Bearer $token";

    if (bio != null && bio.isNotEmpty) {
      request.fields["bio"] = bio;
    }
    if (avatar != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          "avatar",
          avatar.path,
          contentType: MediaType("image", "jpeg"),
        ),
      );
    }

    final response = await request.send();
    final body = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      return {"ok": true, "data": jsonDecode(body)};
    } else {
      return {"ok": false, "error": body};
    }
  }

  //delete tai khoản
  static Future<bool> deleteAccount({
    required String token,
    required String password,
  }) async {
    final url = Uri.parse("$_baseUrl/auth/delete");

    try {
      final request = http.Request("DELETE", url);
      request.headers.addAll({
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      });
      request.body = jsonEncode({"password": password});

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return true;
      } else {
        final data = jsonDecode(response.body);
        print("Delete account failed: ${data['message']}");
        return false;
      }
    } catch (e) {
      print("Error deleting account: $e");
      return false;
    }
  }

  //change pass
  static Future<bool> changePassword({
    required String token,
    required String currentPassword,
    required String newPassword,
  }) async {
    final url = Uri.parse("$_baseUrl/auth/change-password");

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "currentPassword": currentPassword,
          "newPassword": newPassword,
        }),
      );

      if (response.statusCode == 200) {
        // Đổi mật khẩu thành công
        return true;
      } else {
        final data = jsonDecode(response.body);
        print("Change password failed: ${data['message']}");
        return false;
      }
    } catch (e) {
      print("Error changing password: $e");
      return false;
    }
  }

  //lay thong tin cua toi
  Future<UserModel?> getMe(BuildContext context, String token) async {
    final url = Uri.parse("$_baseUrl/user/me");
    print("GetMe token: $token");
    try {
      final response = await http.get(
        url,
        headers: {
          "accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );
      print("GetMe response status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);

        if (body['ok'] == true && body['data'] != null) {
          return UserModel.fromJson(body['data']);
        }
      } else {
        throw Exception("Failed to load profile: ${response.statusCode}");
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }

  //get avatar
  String getFullAvatarUrl(String? avatarPath) {
    // const String domain = "https://speedycount-staging.amazingtech.cc";
    const String domain = "https://speedycount-prod.amazingtech.cc";
    if (avatarPath == null || avatarPath.isEmpty) return "";

    if (avatarPath.startsWith("http")) return avatarPath;
    if (avatarPath.startsWith("file://")) return avatarPath;

    return "$domain${avatarPath.startsWith("/") ? avatarPath : "/$avatarPath"}";
  }
}
