// Importa el modelo de datos Libro.
import 'package:guia05_unid2_act1_2/libros.dart';

// Importa la biblioteca sqflite para manejar bases de datos SQLite en Flutter.
import 'package:sqflite/sqflite.dart';

// Importa funciones para construir rutas de archivos.
import 'package:path/path.dart';

// Clase encargada de gestionar la base de datos local.
class DatabaseHelper {
  // Instancia única de la clase (patrón Singleton).
  static final DatabaseHelper instance = DatabaseHelper._internal();

  // Constructor fábrica que retorna la instancia única.
  factory DatabaseHelper() => instance;

  // Variable privada que almacena la base de datos.
  static Database? _database;

  // Constructor privado para evitar múltiples instancias.
  DatabaseHelper._internal();

  // Getter asincrónico que retorna la base de datos, inicializándola si es necesario.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDatabase();
    return _database!;
  }

  // Método que inicializa la base de datos y crea la tabla si no existe.
  Future<Database> initDatabase() async {
    // Obtiene la ruta del directorio de bases de datos y construye el path completo.
    String path = join(await getDatabasesPath(), 'bdlibros.db');

    // Abre la base de datos y define la estructura inicial.
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        // Crea la tabla 'libros' con columnas 'id' y 'tituloLibro'.
        return db.execute(
          "CREATE TABLE libros (id INTEGER PRIMARY KEY AUTOINCREMENT, tituloLibro TEXT)",
        );
      },
    );
  }

  // Método para insertar un nuevo libro en la tabla 'libros'.
  Future<void> insertLibro(Libro item) async {
    final db = await database;
    await db.insert(
      'libros',
      item.toMap(), // Convierte el objeto Libro a mapa.
      conflictAlgorithm: ConflictAlgorithm.replace // Reemplaza si hay conflicto de ID.
    );
  }

  // Método para obtener todos los libros almacenados en la base de datos.
  Future<List<Libro>> getItems() async {
    final db = await database;

    // Consulta todos los registros de la tabla 'libros'.
    final List<Map<String, dynamic>> maps = await db.query('libros');

    // Convierte cada mapa en una instancia de Libro.
    return List.generate(maps.length, (i) {
      return Libro(
        id: maps[i]['id'],
        tituloLibro: maps[i]['tituloLibro']
      );
    });
  }

  // Método genérico para eliminar registros de una tabla.
  Future<int> eliminar(String table, {String? where, List<Object?>? whereArgs}) async {
    final db = await database;
    return await db.delete(
      table,
      where: where,
      whereArgs: whereArgs
    );
  }

  // Método genérico para actualizar registros en una tabla.
  Future<int> actualizar(String table, Map<String, dynamic> values, {String? where, List<Object?>? whereArgs}) async {
    final db = await database;
    return await db.update(
      table,
      values,
      where: where,
      whereArgs: whereArgs
    );
  }
}
