import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/entrega.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    final path = join(await getDatabasesPath(), 'entregas.db');

    // Borra la base de datos si necesitas reiniciar (solo para pruebas)
    // await deleteDatabase(path);

    return await openDatabase(
      path,
      version: 2,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE entregas (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            cliente TEXT,
            estado TEXT,
            productoDevuelto TEXT,
            causaDevolucion TEXT,
            motivoEspecifico TEXT,
            ubicacion TEXT,
            fecha TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE entregas ADD COLUMN productoDevuelto TEXT');
          await db.execute('ALTER TABLE entregas ADD COLUMN causaDevolucion TEXT');
          await db.execute('ALTER TABLE entregas ADD COLUMN motivoEspecifico TEXT');
          await db.execute('ALTER TABLE entregas ADD COLUMN fecha TEXT');
        }
      },
    );
  }

  Future<int> insertarEntrega(Entrega entrega) async {
    final dbClient = await db;
    return await dbClient.insert('entregas', entrega.toMap());
  }

  Future<List<Entrega>> obtenerEntregas() async {
    final dbClient = await db;
    final List<Map<String, dynamic>> maps = await dbClient.query('entregas');
    return maps.map((map) => Entrega.fromMap(map)).toList();
  }

  Future<void> eliminarTodo() async {
    final dbClient = await db;
    await dbClient.delete('entregas');
  }
}