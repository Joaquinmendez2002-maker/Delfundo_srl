import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/entrega.dart';

class EntregaDatabase {
  static Database? _database;

  static Future<Database> getDatabase() async {
    if (_database != null) return _database!;

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'entregas.db');

    _database = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE entregas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            cliente TEXT NOT NULL,
            estado TEXT NOT NULL,
            productoDevuelto TEXT,
            causaDevolucion TEXT,
            motivoEspecifico TEXT,
            ubicacion TEXT,
            fecha TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE entregas ADD COLUMN productoDevuelto TEXT');
          await db.execute('ALTER TABLE entregas ADD COLUMN causaDevolucion TEXT');
          await db.execute('ALTER TABLE entregas ADD COLUMN motivoEspecifico TEXT');
          await db.execute('ALTER TABLE entregas ADD COLUMN ubicacion TEXT');
          await db.execute('ALTER TABLE entregas ADD COLUMN fecha TEXT');
        }
      },
    );

    return _database!;
  }

  // Insertar una entrega
  static Future<int> insertarEntrega(Entrega entrega) async {
    final db = await getDatabase();
    return await db.insert('entregas', entrega.toMap());
  }

  // Obtener todas las entregas
  static Future<List<Entrega>> obtenerEntregas() async {
    final db = await getDatabase();
    final List<Map<String, dynamic>> maps = await db.query('entregas');
    return maps.map((map) => Entrega.fromMap(map)).toList();
  }

  // Eliminar una entrega por ID
  static Future<void> eliminarPorId(int id) async {
    final db = await getDatabase();
    await db.delete('entregas', where: 'id = ?', whereArgs: [id]);
  }

  // ✅ ACTUALIZAR entrega existente
  static Future<int> actualizarEntrega(Entrega entrega) async {
    final db = await getDatabase();
    return await db.update(
      'entregas',
      entrega.toMap(),
      where: 'id = ?',
      whereArgs: [entrega.id],
    );
  }

  // ✅ Eliminar todos los registros (opcional)
  static Future<void> eliminarTodo() async {
    final db = await getDatabase();
    await db.delete('entregas');
  }
}