import 'package:path/path.dart';

import '../../../index.dart';

class DatabaseHelper {
  // Singleton pattern để đảm bảo chỉ có một instance của DatabaseHelper trong toàn bộ ứng dụng
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // Lấy instance của local, nếu chưa có thì khởi tạo
  Future<Database> get database async {
    try {
      WidgetsFlutterBinding.ensureInitialized(); // Đảm bảo Flutter đã khởi tạo trước khi truy cập local
      if (_database != null) {
        return _database!;
      }
      _database = await _initDB('todo.db'); // Khởi tạo local với tên 'todo.db'
      return _database!;
    } catch (e) {
      print('Lỗi khi lấy local: $e');
      throw Exception('Lỗi khi lấy local: $e');
    }
  }

  // Khởi tạo local và thiết lập đường dẫn
  Future<Database> _initDB(String filepath) async {
    try {
      final dbPath =
          await getDatabasesPath(); // Lấy đường dẫn local của hệ thống
      final path = join(dbPath, filepath); // Nối đường dẫn với tên file local

      return await openDatabase(
        path,
        version:
            1, // Định nghĩa phiên bản local, có thể dùng để migrate sau này
        onCreate: _createDB,
        onConfigure: _onConfigure, // Gọi _onConfigure trước khi khởi tạo
      );
    } catch (e) {
      print('Lỗi khi khởi tạo local: $e');
      throw Exception('Lỗi khi khởi tạo local: $e');
    }
  }

  // Cấu hình local, bật tính năng ràng buộc khóa ngoại (foreign keys)
  Future _onConfigure(Database db) async {
    try {
      await db.execute('PRAGMA foreign_keys = ON');
    } catch (e) {
      print('Lỗi khi cấu hình local: $e');
      throw Exception('Lỗi khi cấu hình local: $e');
    }
  }

  // Tạo các bảng trong local
  Future _createDB(Database db, int version) async {
    try {
      await db.execute('''
          CREATE TABLE tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            created_at INTEGER,
            due_date INTEGER,
            image_url TEXT,
            status TEXT DEFAULT 'Đang hoàn thành',
            is_pinned INTEGER DEFAULT 0
          )
        ''');
      await db.execute('''
          CREATE TABLE task_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            task_id INTEGER NOT NULL,
            type INTEGER NOT NULL,
            content TEXT,
            created_at INTEGER,
            FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE
          )
        ''');
      await db.execute('''
          CREATE TABLE recurring_reminders  (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            task_id INTEGER NOT NULL UNIQUE,
            repeat_type TEXT ,
            reminder_day INTEGER,
            reminder_days TEXT,
            reminder_time TEXT,
            FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE
          )
        ''');
      await db.execute('''
        CREATE TABLE group_tasks (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id TEXT NOT NULL,
          group_name TEXT NOT NULL,
          created_at INTEGER
        )
      ''');
      await db.execute('''
    CREATE TABLE group_members (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      group_id INTEGER NOT NULL,
      user_id TEXT NOT NULL,
      role TEXT DEFAULT 'member',
      FOREIGN KEY (group_id) REFERENCES group_tasks(id) ON DELETE CASCADE
    )
  ''');
      await db.execute('''
      CREATE TABLE member_tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        group_member_id INTEGER NOT NULL,
        task_id INTEGER NOT NULL,
        assigned_at INTEGER,
        FOREIGN KEY (group_member_id) REFERENCES group_members(id) ON DELETE CASCADE,
        FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE
      )
    ''');
    } catch (e) {
      print('Lỗi khi tạo local: $e');
      throw Exception('Lỗi khi tạo local: $e');
    }
  }

  // Xóa một task theo ID
  Future<int> deleteTask(int id) async {
    try {
      final db = await instance.database;
      return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      print('Lỗi khi xóa task: $e');
      throw Exception('Lỗi trong local deleteTask: $e');
    }
  }

  // Cập nhật một task
  Future<int> updateTask(Tasks task) async {
    final db = await instance.database;
    print('Cập nhật task với ID: ${task.id}');
    return await db.transaction((txn) async {
      // Cập nhật task chính
      final updateCount = await txn.update(
        'tasks',
        {
          'title': task.title,
          'status': task.status,
          'is_pinned': task.is_pinned,
          'created_at': task.created_at?.millisecondsSinceEpoch,
          'image_url': task.image_url,
          'due_date': task.due_date?.millisecondsSinceEpoch,
        },
        where: 'id = ?',
        whereArgs: [task.id],
      );

      // Xóa các media cũ
      await txn.delete(
        'task_items',
        where: 'task_id = ?',
        whereArgs: [task.id],
      );

      // Chèn lại media mới
      for (var media in task.taskItem) {
        await txn.insert('task_items', {
          'task_id': task.id,
          'type': media.type.value,
          'content': media.content,
          'created_at': media.createdAt?.millisecondsSinceEpoch,
        });
      }
      print(task.taskItem.toString());
      return updateCount;
    });
  }

  // Lấy danh sách các task từ local
  Future<List<Tasks>> getTasks() async {
    try {
      final db = await instance.database;
      final List<Map<String, dynamic>> taskMaps = await db.query('tasks');
      List<Tasks> tasks = [];
      for (var taskMap in taskMaps) {
        final taskItems = await db.query(
          'task_items',
          where: 'task_id = ?',
          whereArgs: [taskMap['id']],
        );
        final task = Tasks.fromMap(taskMap);
        task.taskItem.addAll(taskItems.map((item) => TaskItem.fromMap(item)));
        tasks.add(task);
      }
      return tasks;
    } catch (e) {
      print('Lỗi khi lấy danh sách task: $e');
      throw Exception('Lỗi trong local getTasks: $e');
    }
  }

  // Chèn một task vào local, trả về ID của task mới được thêm
  Future<int> insertTask(Tasks tasks) async {
    final db = await instance.database;

    try {
      return await db.transaction((txn) async {
        final taskId = await txn.insert(
          'tasks',
          tasks.toMap(includeId: false), // Không bao gồm 'id' khi chèn mới
          conflictAlgorithm:
              ConflictAlgorithm.replace, // Nếu task đã tồn tại thì ghi đè
        );
        // Chèn các media items
        for (var media in tasks.taskItem) {
          await txn.insert('task_items', {
            'task_id': taskId,
            'type': media.type.value,
            'content': media.content,
            'created_at': media.createdAt?.millisecondsSinceEpoch,
          });
        }
        return taskId;
      });
    } catch (e) {
      print('Lỗi khi thêm task: ${e.toString()}');
      throw Exception('Lỗi trong local insertTask: ${e.toString()}');
    }
  }

  // Thêm hình nền cho một task
  Future<void> insertBackground(int taskId, String imageUrl) async {
    final db = await instance.database;
    try {
      return await db.transaction((txn) async {
        await db.update(
          'tasks', // Sửa từ 'background' thành 'tasks'
          {'image_url': imageUrl},
          where: 'id = ?',
          whereArgs: [taskId],
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      });
    } catch (e) {
      print('Lỗi khi thêm background: $e');
      throw Exception('Lỗi trong local insertBackground: $e');
    }
  }

  // Thêm nhắc nhở định kỳ cho một task
  Future<int> insertRecurringReminder(RecurringReminders recurring) async {
    final db = await instance.database;

    try {
      return await db.transaction((txn) async {
        final recurringRemindersid = await txn.insert(
          'recurring_reminders',
          recurring.toMap(includeId: false), // Không bao gồm 'id' khi chèn mới
          conflictAlgorithm:
              ConflictAlgorithm.replace, // Nếu task đã tồn tại thì ghi đè
        );
        return recurringRemindersid;
      });
    } catch (e) {
      print('Lỗi khi thêm recurring_reminders: ${e.toString()}');
      throw Exception('Lỗi trong local recurring_reminders: ${e.toString()}');
    }
  }

  // Xóa một nhắc nhở định kỳ theo ID
  Future<int> deleteRecurringReminder(int id) async {
    final db = await instance.database;
    try {
      return await db.delete(
        'recurring_reminders',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      print('Lỗi khi xóa recurring_reminders: $e');
      throw Exception('Lỗi trong local deleteRecurringReminder: $e');
    }
  }

  // Lấy thông tin nhắc nhở định kỳ cho một task
  Future<RecurringReminders?> getRecurringReminder(int task_id) async {
    final db = await instance.database;
    try {
      final List<Map<String, dynamic>> result = await db.query(
        'recurring_reminders',
        where: 'task_id = ?',
        whereArgs: [task_id],
      );
      print('Query result for taskId $task_id: $result');
      if (result.isNotEmpty) {
        return RecurringReminders.fromMap(result.first);
      } else {
        print(
          'Không tìm thấy dữ liệu trong recurring_reminders với task_id: $task_id',
        );
        return null; // Trả về null nếu không có dữ liệu
      }
    } catch (e) {
      print('Lỗi khi lấy danh sách recurring_reminders: $e');
      throw Exception('Lỗi trong local getRecurringReminders: $e');
    }
  }

  /// Thêm một nhóm mới
  Future<int> createGroup(String groupName, String user_id) async {
    final db = await instance.database;
    try {
      return await db.insert('group_tasks', {
        'group_name': groupName,
        'user_id': user_id,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      print('Lỗi khi thêm nhóm: $e');
      throw Exception('Lỗi trong local insertGroup: $e');
    }
  }

  // Lấy thông tin nhóm theo ID
  Future<ProjectManager> getGroupById(int groupId) async {
    final db = await instance.database;

    try {
      final List<Map<String, dynamic>> maps = await db.query(
        'group_tasks',
        where: 'id = ?',
        whereArgs: [groupId],
      );
      if (maps.isNotEmpty) {
        return ProjectManager.fromMap(maps.first);
      } else {
        throw Exception('Không tìm thấy nhóm với ID: $groupId');
      }
    } catch (e) {
      print('Lỗi khi lấy thông tin nhóm: $e');
      throw Exception('Lỗi trong local getGroupById: $e');
    }
  }

  /// Lấy danh sách tất cả các nhóm
  Future<List<Map<String, dynamic>>> getGroups() async {
    final db = await instance.database;
    try {
      return await db.query('group_tasks');
    } catch (e) {
      print('Lỗi khi lấy danh sách nhóm: $e');
      throw Exception('Lỗi trong local getGroups: $e');
    }
  }

  /// Thêm thành viên vào nhóm
  Future<int> insertGroupMember(int groupId, String userId, String role) async {
    final db = await instance.database;
    try {
      return await db.insert('group_members', {
        'group_id': groupId,
        'user_id': userId,
        'role': role,
      });
    } catch (e) {
      print('Lỗi khi thêm thành viên vào nhóm: $e');
      throw Exception('Lỗi trong local insertGroupMember: $e');
    }
  }

  // Gán một task cho một thành viên trong nhóm
  Future<int> insertMemberTask(int groupMemberId, int taskId) async {
    final db = await instance.database;
    try {
      return await db.insert(
        'member_tasks',
        {
          'group_member_id': groupMemberId,
          'task_id': taskId,
          'assigned_at': DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace, // Ghi đè nếu đã tồn tại
      );
    } catch (e) {
      print('Lỗi khi gán task cho thành viên: $e');
      throw Exception('Lỗi trong local insertMemberTask: $e');
    }
  }

  // Xóa một thành viên khỏi task
  Future<int> deleteMemberTask(int groupMemberId, int taskId) async {
    final db = await instance.database;
    try {
      return await db.delete(
        'member_tasks',
        where: 'group_member_id = ? AND task_id = ?',
        whereArgs: [groupMemberId, taskId],
      );
    } catch (e) {
      print('Lỗi khi xóa thành viên khỏi task: $e');
      throw Exception('Lỗi trong local deleteMemberTask: $e');
    }
  }

  // Lấy danh sách các task của một thành viên trong nhóm
  Future<List<Tasks>> getMemberTasks(int groupMemberId) async {
    final db = await instance.database;
    try {
      // Lấy danh sách task_id từ bảng member_tasks
      final List<Map<String, dynamic>> memberTaskMaps = await db.query(
        'member_tasks',
        where: 'group_member_id = ?',
        whereArgs: [groupMemberId],
      );
      List<Tasks> tasks = [];
      for (var memberTask in memberTaskMaps) {
        // Lấy thông tin task từ bảng tasks
        final taskMaps = await db.query(
          'tasks',
          where: 'id = ?',
          whereArgs: [memberTask['task_id']],
        );
        if (taskMaps.isNotEmpty) {
          final task = Tasks.fromMap(taskMaps.first);
          // Lấy các task items liên quan
          final taskItems = await db.query(
            'task_items',
            where: 'task_id = ?',
            whereArgs: [task.id],
          );
          task.taskItem.addAll(taskItems.map((item) => TaskItem.fromMap(item)));
          tasks.add(task);
        }
      }
      return tasks;
    } catch (e) {
      print('Lỗi khi lấy danh sách task của thành viên: $e');
      throw Exception('Lỗi trong local getMemberTasks: $e');
    }
  }

  // Lấy danh sách các thành viên được gán cho một task
  Future<List<Map<String, dynamic>>> getTaskMembers(int taskId) async {
    final db = await instance.database;
    try {
      // Lấy danh sách group_member_id từ bảng member_tasks
      final List<Map<String, dynamic>> memberTaskMaps = await db.query(
        'member_tasks',
        where: 'task_id = ?',
        whereArgs: [taskId],
      );
      List<Map<String, dynamic>> members = [];
      for (var memberTask in memberTaskMaps) {
        // Lấy thông tin thành viên từ bảng group_members
        final memberMaps = await db.query(
          'group_members',
          where: 'id = ?',
          whereArgs: [memberTask['group_member_id']],
        );
        if (memberMaps.isNotEmpty) {
          members.add(memberMaps.first);
        }
      }
      return members;
    } catch (e) {
      print('Lỗi khi lấy danh sách thành viên của task: $e');
      throw Exception('Lỗi trong local getTaskMembers: $e');
    }
  }
}
