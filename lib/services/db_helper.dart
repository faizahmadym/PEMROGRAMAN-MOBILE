import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/student.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  static Database? _database;

  DBHelper._internal();

  factory DBHelper() => _instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'students_v3.db'); // Menggunakan v3 agar database refresh
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          "CREATE TABLE students(id INTEGER PRIMARY KEY AUTOINCREMENT, nim TEXT, name TEXT, prodi TEXT, angkatan TEXT)"
        );
      },
    );
  }

  Future<int> insertStudent(Student student) async {
    final db = await database;
    return await db.insert('students', student.toMap());
  }

  Future<List<Student>> getStudents() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('students');
    return maps.map((e) => Student.fromMap(e)).toList();
  }

  Future<Student?> getStudentByNIM(String nim) async {
    final db = await database;
    var res = await db.query("students", where: "nim = ?", whereArgs: [nim]);
    return res.isNotEmpty ? Student.fromMap(res.first) : null;
  }
}