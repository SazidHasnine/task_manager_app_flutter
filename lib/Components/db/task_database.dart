import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:task_manager_app/Components/models/task_model.dart';

class TaskDatabase {
  static Database ? _db;

  static Future<Database> getDB() async{
    if(_db != null ) return _db!;

    _db = await openDatabase(
      p.join(await getDatabasesPath(), 'task.db'),
      onCreate: (db, version){
        return db.execute(
          'CREATE TABLE tasks(id INTEGER PRIMARY KEY AUTOINCREMENT , title TEXT , isDone INTEGER )'
        );
      },
      version: 2,
    );

    return _db!;

  }

  static Future<void> insertTask(TaskModel taskModel) async {
    final db = await getDB();
    await db.insert('tasks', taskModel.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<TaskModel>> getTask() async {
    final db = await getDB();
    final List<Map<String, dynamic>> maps = await db.query('tasks');
    return List.generate(maps.length, (i)=>TaskModel.fromMap(maps[i]));
  }

  static Future<void> deleteTask(int id) async {
    final db = await getDB();

    db.delete('tasks', where: 'id = ?', whereArgs: [id]);

  }

  static Future<void> updateTask(TaskModel task) async {
    final db = await getDB();

    db.update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id]);
  }

}