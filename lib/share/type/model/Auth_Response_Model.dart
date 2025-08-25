import 'package:testdemo/share/type/model/User_Model.dart';

class AuthResponseModel {
  final String accessToken;
  final String refreshToken;
  final UserModel profile;

  AuthResponseModel({
    required this.accessToken,
    required this.refreshToken,
    required this.profile,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      accessToken: json['accessToken'],
      refreshToken: json['refreshToken'],
      profile: UserModel.fromJson(json['profile']),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'profile': profile.toJson(), // UserModel cũng cần có toJson()
    };
  }
}
