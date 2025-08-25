import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:testdemo/share/type/model/User_Model.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'app.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE users(
            id TEXT PRIMARY KEY,
            email TEXT,
            username TEXT,
            roles TEXT,             
            isEmailVerified INTEGER,
            totalScore INTEGER,
            level TEXT,
            avatar TEXT,
            bio TEXT,
            status TEXT,
            lastLoginAt TEXT,
            lastLoginIp TEXT,
            lastLoginDevice TEXT,
            createdAt TEXT
          )
        ''');
      },
    );
  }

  Future<void> saveLoginUser(UserModel user) async {
    final dbClient = await db;

    // Lấy user hiện tại trong local (nếu có)
    final res = await dbClient.query('users', limit: 1);

    if (res.isNotEmpty) {
      final localUserId = res.first['id'] as String;

      if (localUserId == user.id) {
        // cùng id thì chỉ update thông tin
        await dbClient.update(
          'users',
          _userToMap(user),
          where: 'id = ?',
          whereArgs: [user.id],
        );
        return;
      } else {
        // khác id thì clear user cũ rồi insert user mới
        await dbClient.delete('users');
      }
    }

    // insert user mới
    await dbClient.insert('users', _userToMap(user));
  }

  /// Insert or Update user
  Future<void> insertOrUpdateUser(UserModel user) async {
    final dbClient = await db;
    await dbClient.insert(
      'users',
      _userToMap(user),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Get user by id
  Future<UserModel?> getUserById(String id) async {
    final dbClient = await db;
    final res = await dbClient.query('users', where: 'id = ?', whereArgs: [id]);
    if (res.isNotEmpty) {
      return _mapToUser(res.first);
    }
    return null;
  }

  /// Get all users
  Future<List<UserModel>> getAllUsers() async {
    final dbClient = await db;
    final res = await dbClient.query('users');
    return res.map((e) => _mapToUser(e)).toList();
  }

  /// Delete user
  Future<int> deleteUser(String id) async {
    final dbClient = await db;
    return await dbClient.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  /// Clear table
  Future<void> clearUsers() async {
    final dbClient = await db;
    await dbClient.delete('users');
  }

  // Helpers
  Map<String, dynamic> _userToMap(UserModel user) {
    return {
      'id': user.id,
      'email': user.email,
      'username': user.username,
      'roles': user.roles.join(','), // chuyển list sang string
      'isEmailVerified': user.isEmailVerified ? 1 : 0,
      'totalScore': user.totalScore,
      'level': user.level,
      'avatar': user.avatar,
      'bio': user.bio,
      'status': user.status,
      'lastLoginAt': user.lastLoginAt?.toIso8601String(),
      'lastLoginIp': user.lastLoginIp,
      'lastLoginDevice': user.lastLoginDevice,
      'createdAt': user.createdAt.toIso8601String(),
    };
  }

  UserModel _mapToUser(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      email: map['email'],
      username: map['username'],
      roles:
          (map['roles'] as String).isNotEmpty
              ? (map['roles'] as String).split(',')
              : [],
      isEmailVerified: map['isEmailVerified'] == 1,
      totalScore: map['totalScore'] ?? 0,
      level: map['level'] ?? '',
      avatar: map['avatar'] ?? '',
      bio: map['bio'] ?? '',
      status: map['status'] ?? '',
      lastLoginAt:
          map['lastLoginAt'] != null
              ? DateTime.tryParse(map['lastLoginAt'])
              : null,
      lastLoginIp: map['lastLoginIp'],
      lastLoginDevice: map['lastLoginDevice'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
