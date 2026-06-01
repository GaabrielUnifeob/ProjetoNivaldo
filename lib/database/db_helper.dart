import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/gasto.dart';

class DBHelper {
  static Database? _database;

  static Future<Database> getDatabase() async {
    if (_database != null) return _database!;

    String path = join(await getDatabasesPath(), 'gastos.db');

    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE gastos(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nome TEXT,
            valor REAL,
            categoria TEXT
          )
        ''');
      },
    );

    return _database!;
  }

  static Future<int> inserirGasto(Gasto gasto) async {
    final db = await getDatabase();

    int resultado = await db.insert('gastos', gasto.toMap());

    return resultado;
  }

  static Future<List<Gasto>> listarGastos() async {
    final db = await getDatabase();

    List<Map<String, dynamic>> maps = await db.query('gastos');

    return List.generate(maps.length, (i) {
      return Gasto.fromMap(maps[i]);
    });
  }

  static Future<void> deletarGasto(int id) async {
    final db = await getDatabase();

    await db.delete('gastos', where: 'id = ?', whereArgs: [id]);
  }
}
