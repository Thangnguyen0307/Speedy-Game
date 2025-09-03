import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:testdemo/app/ads/FooterAdManager.dart';
import 'package:testdemo/model/auth/service/Auth_Service.dart';
import 'package:testdemo/model/auth/state/Sound_Provider.dart';
import 'package:testdemo/model/auth/state/User_Provider.dart';
import 'package:testdemo/share/type/data/DBHelper.dart';
import 'package:testdemo/share/type/model/User_Model.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  UserModel? _user;
  bool _loading = true;
  double _leadingScale = 1.0;
  double _actionScale = 1.0;
  double _buttonScale = 1.0;

  File? _avatarFile;
  final TextEditingController _bioController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Chụp ảnh"),
                onTap: () async {
                  Navigator.pop(context);
                  final picked = await ImagePicker().pickImage(
                    source: ImageSource.camera,
                    imageQuality: 80,
                  );
                  if (picked != null) {
                    setState(() {
                      _avatarFile = File(picked.path);
                    });
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo),
                title: const Text("Chọn từ thư viện"),
                onTap: () async {
                  Navigator.pop(context);
                  final picked = await ImagePicker().pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 80,
                  );
                  if (picked != null) {
                    setState(() {
                      _avatarFile = File(picked.path);
                    });
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _loadUser() async {
    final dbHelper = DBHelper();
    final users = await dbHelper.getAllUsers();
    if (users.isNotEmpty) {
      setState(() {
        _user = users.first;
        _bioController.text = _user!.bio;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  Future<void> _updateProfile() async {
    if (_user == null) return;

    setState(() => _loading = true);

    try {
      final token =
          Provider.of<UserProvider>(context, listen: false).accessToken;

      final result = await AuthService.updateProfile(
        token: token!,
        avatar: _avatarFile,
        bio: _bioController.text,
      );
      print("Update profile result: $result");
      if (result["ok"] == true) {
        final firstData = result["data"];
        if (firstData is Map<String, dynamic>) {
          final serverData = firstData["data"];
          if (serverData is Map<String, dynamic>) {
            final serverAvatar = serverData["avatar"] as String? ?? '';
            final serverBio = serverData["bio"] as String? ?? '';

            final updatedUser = _user!.copyWith(
              avatar: serverAvatar,
              bio: serverBio,
            );

            await DBHelper().insertOrUpdateUser(updatedUser);
            final userProvider = context.read<UserProvider>();
            userProvider.setUser(updatedUser);

            setState(() {
              _user = updatedUser;
              _bioController.text = updatedUser.bio;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Cập nhật thành công")),
            );

            print("Local user updated: $_user");
          }
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Có lỗi xảy ra: $e")));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    double nightWidth = screenWidth * 0.95;
    if (nightWidth > 500) {
      nightWidth = 500;
    }
    double fourWidth = screenWidth * 0.35;
    if (fourWidth > 300) {
      fourWidth = 300;
    }
    double sixWidth = screenWidth * 0.6;
    if (sixWidth > 400) {
      sixWidth = 400;
    }
    double textWidth = screenWidth * 0.85;
    if (textWidth > 400) {
      textWidth = 400;
    }
    double headerHeight = screenHeight * 0.06;
    if (headerHeight > 200) {
      headerHeight = 200;
    }
    double textHeight = screenHeight * 0.45;
    if (textHeight > 200) {
      textHeight = 200;
    }
    double sevenHeight = screenHeight * 0.65;
    if (sevenHeight > 1000) {
      sevenHeight = 1000;
    }
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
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
        title: Container(
          width: sixWidth,
          height: headerHeight,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage("assets/png/edit.png"),
              fit: BoxFit.fill,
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
                  soundProvider.toggleMute();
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

          /// nội dung chính
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _user == null
              ? const Center(child: Text("Chưa có thông tin user"))
              : SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height,
                  ),

                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 40),
                        Container(
                          width: nightWidth,
                          height: sevenHeight,
                          decoration: BoxDecoration(
                            image: const DecorationImage(
                              image: AssetImage(
                                'assets/png/container-profile.png',
                              ),
                              fit: BoxFit.fill,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Column(
                            children: [
                              const SizedBox(height: 60),
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  Image.asset(
                                    "assets/png/border-profile.png",
                                    height: fourWidth,
                                    width: fourWidth,
                                    fit: BoxFit.fill,
                                  ),
                                  InkWell(
                                    onTap: _showImagePicker,
                                    child: ClipOval(
                                      child:
                                          _avatarFile != null
                                              ? Image.file(
                                                _avatarFile!,
                                                width: fourWidth - 38,
                                                height: fourWidth - 38,
                                                fit: BoxFit.cover,
                                              )
                                              : Image.network(
                                                AuthService().getFullAvatarUrl(
                                                  _user?.avatar ?? '',
                                                ),
                                                width: fourWidth - 38,
                                                height: fourWidth - 38,
                                                fit: BoxFit.cover,
                                                errorBuilder: (
                                                  context,
                                                  error,
                                                  stackTrace,
                                                ) {
                                                  return Image.asset(
                                                    "assets/image/LogoApp.jpg",
                                                    width: fourWidth - 45,
                                                    height: fourWidth - 45,
                                                    fit: BoxFit.cover,
                                                  );
                                                },
                                              ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _user!.username,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                _user!.email,
                                style: const TextStyle(color: Colors.black),
                              ),
                              const SizedBox(height: 20),

                              // Bio
                              Container(
                                width: textWidth,
                                height: textHeight,
                                margin: const EdgeInsets.only(bottom: 15),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 30,
                                  vertical: 10,
                                ),
                                decoration: const BoxDecoration(
                                  image: DecorationImage(
                                    image: AssetImage(
                                      'assets/png/container.png',
                                    ),
                                    fit: BoxFit.fill,
                                  ),
                                ),
                                child: TextField(
                                  controller: _bioController,
                                  minLines: 1,
                                  maxLines: 4,
                                  inputFormatters: [
                                    LengthLimitingTextInputFormatter(120),
                                  ],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    hintText: "Nhập Bio của bạn...",
                                    hintStyle: TextStyle(color: Colors.black38),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        InkWell(
                          onTap: _updateProfile,
                          onHighlightChanged: (isPressed) {
                            setState(() {
                              _buttonScale = isPressed ? 0.9 : 1.0;
                            });
                          },
                          child: AnimatedScale(
                            scale: _buttonScale,
                            duration: const Duration(milliseconds: 100),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Image.asset(
                                  "assets/png/button.png",
                                  width: fourWidth,
                                  fit: BoxFit.fill,
                                ),
                                const Text(
                                  "Confirm",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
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
