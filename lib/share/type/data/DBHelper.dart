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
      version: 2,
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
        await db.execute('''
          CREATE TABLE app_stats(
            key TEXT PRIMARY KEY,
            value INTEGER
          )
        ''');
        await db.execute('''
          CREATE TABLE game_stats(
            key TEXT PRIMARY KEY,
            value INTEGER
          )
        ''');
        await db.execute('''
        CREATE TABLE attendance(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          userId TEXT,
          checkInDate TEXT,
          checkInTime TEXT
        )
        ''');
        await db.execute('''
          CREATE TABLE games(
            id INTEGER PRIMARY KEY AUTOINCREMENT, 
            userId TEXT, 
            sessionId TEXT,                       
            name TEXT,
            status TEXT,
            startTime TEXT,
            endTime TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE rounds(
            id INTEGER PRIMARY KEY AUTOINCREMENT,  
            userId TEXT,
            gameId INTEGER,                       
            roundNumber INTEGER,
            startTime TEXT,
            endTime TEXT,
            FOREIGN KEY (gameId) REFERENCES games(id) ON DELETE CASCADE
          )
        ''');
      },
      onUpgrade: (Database db, int oldVersion, int newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE attendance(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              userId TEXT,
              checkInDate TEXT,
              checkInTime TEXT
            )
          ''');
          await db.execute('''
          CREATE TABLE games(
            id INTEGER PRIMARY KEY AUTOINCREMENT,  
            userId TEXT,
            sessionId TEXT,                       
            name TEXT,
            status TEXT,
            startTime TEXT,
            endTime TEXT
          )
        ''');
          await db.execute('''
          CREATE TABLE rounds(
            id INTEGER PRIMARY KEY AUTOINCREMENT,  
            userId TEXT,
            gameId INTEGER,                       
            roundNumber INTEGER,
            startTime TEXT,
            endTime TEXT,
            FOREIGN KEY (gameId) REFERENCES games(id) ON DELETE CASCADE
          )
        ''');
        }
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

  //======================Quan li open app
  Future<int> increaseLaunchCount() async {
    final dbClient = await db;

    // đọc launch_count
    final res = await dbClient.query(
      'app_stats',
      where: 'key = ?',
      whereArgs: ['launch_count'],
      limit: 1,
    );

    int currentCount = 0;
    if (res.isNotEmpty) {
      currentCount = res.first['value'] as int;
    }

    final newCount = currentCount + 1;

    // update hoặc insert
    await dbClient.insert('app_stats', {
      'key': 'launch_count',
      'value': newCount,
    }, conflictAlgorithm: ConflictAlgorithm.replace);

    return newCount;
  }

  Future<int> getLaunchCount() async {
    final dbClient = await db;
    final res = await dbClient.query(
      'app_stats',
      where: 'key = ?',
      whereArgs: ['launch_count'],
      limit: 1,
    );
    if (res.isNotEmpty) {
      return res.first['value'] as int;
    }
    return 0;
  }

  //================= quan li số lần chơi ================
  Future<int> increaseRoundCount() async {
    final dbClient = await db;

    final res = await dbClient.query(
      'game_stats',
      where: 'key = ?',
      whereArgs: ['round_count'],
      limit: 1,
    );

    int currentCount = 0;
    if (res.isNotEmpty) {
      currentCount = res.first['value'] as int;
    }

    final newCount = currentCount + 1;

    await dbClient.insert('game_stats', {
      'key': 'round_count',
      'value': newCount,
    }, conflictAlgorithm: ConflictAlgorithm.replace);

    return newCount;
  }

  Future<int> getRoundCount() async {
    final dbClient = await db;
    final res = await dbClient.query(
      'game_stats',
      where: 'key = ?',
      whereArgs: ['round_count'],
      limit: 1,
    );

    if (res.isNotEmpty) {
      return res.first['value'] as int;
    }
    return 0;
  }

  //================= quan li login ================
  /// Điểm danh realtime (1 ngày chỉ tính 1 lần / user)
  Future<void> markAttendance(String userId) async {
    final dbClient = await db;
    final today = DateTime.now();
    final todayStr = "${today.year}-${today.month}-${today.day}";

    // check xem hôm nay đã điểm danh chưa
    final res = await dbClient.query(
      'attendance',
      where: 'userId = ? AND checkInDate = ?',
      whereArgs: [userId, todayStr],
      limit: 1,
    );

    if (res.isEmpty) {
      await dbClient.insert('attendance', {
        'userId': userId,
        'checkInDate': todayStr,
        'checkInTime': today.toIso8601String(),
      });
    }
  }

  /// Lấy tổng số ngày đã điểm danh
  Future<int> getAttendanceDays(String userId) async {
    final dbClient = await db;
    final res = await dbClient.rawQuery(
      'SELECT COUNT(DISTINCT checkInDate) as totalDays FROM attendance WHERE userId = ?',
      [userId],
    );
    return Sqflite.firstIntValue(res) ?? 0;
  }

  /// Lấy lần điểm danh gần nhất
  Future<Map<String, dynamic>?> getLastAttendance(String userId) async {
    final dbClient = await db;
    final res = await dbClient.query(
      'attendance',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'checkInTime DESC',
      limit: 1,
    );
    return res.isNotEmpty ? res.first : null;
  }

  /// Tính chuỗi ngày điểm danh liên tiếp (streak)
  Future<int> getAttendanceStreak(String userId) async {
    final dbClient = await db;

    final res = await dbClient.query(
      'attendance',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'checkInDate DESC',
    );

    if (res.isEmpty) return 0;

    int streak = 0;
    DateTime? prevDate;

    for (var row in res) {
      final dateStr = row['checkInDate'] as String;
      final parts = dateStr.split('-'); // yyyy-MM-dd
      final date = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );

      if (prevDate == null) {
        // lần đầu tiên check
        streak = 1;
        prevDate = date;
      } else {
        final diff = prevDate.difference(date).inDays;
        if (diff == 1) {
          streak++;
          prevDate = date;
        } else if (diff == 0) {
          // cùng ngày -> bỏ qua
          continue;
        } else {
          break; // ngắt chuỗi
        }
      }
    }
    return streak;
  }

  Future<List<Map<String, dynamic>>> getAllAttendance(String userId) async {
    final dbClient = await db;
    final res = await dbClient.query(
      'attendance',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'checkInDate DESC', // mới nhất -> cũ nhất
    );
    return res;
  }

  //================quan li game==============
  /// Thêm game mới
  Future<int> insertGame(Map<String, dynamic> game) async {
    final dbClient = await db;
    return await dbClient.insert(
      'games',
      game,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Thêm 1 round vào game
  Future<int> insertRound(Map<String, dynamic> round) async {
    final dbClient = await db;
    return await dbClient.insert(
      'rounds',
      round,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Lấy toàn bộ round của 1 game
  Future<List<Map<String, dynamic>>> getRoundsByGame(
    int gameId,
    String userId,
  ) async {
    final dbClient = await db;
    return await dbClient.query(
      'rounds',
      where: 'gameId = ? AND userId = ?',
      whereArgs: [gameId, userId],
      orderBy: 'roundNumber ASC',
    );
  }

  /// Lấy toàn bộ game
  Future<List<Map<String, dynamic>>> getAllGamesByUser(String userId) async {
    final dbClient = await db;
    return await dbClient.query(
      'games',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'startTime DESC',
    );
  }

  //================xoa db======
  Future<void> deleteDatabaseFile() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'app.db');

    // đóng DB nếu đang mở
    if (_db != null) {
      await _db!.close();
      _db = null;
    }

    await databaseFactory.deleteDatabase(path);
  }
}
