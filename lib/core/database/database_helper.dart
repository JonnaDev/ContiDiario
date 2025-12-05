import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:crypto/crypto.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('conti_diario.db');
    return _database!;
  }

  // Inicializar base de datos
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onOpen: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  // Crear tablas
  Future<void> _createDB(Database db, int version) async {
    // Tabla de usuarios
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        role TEXT NOT NULL,
        full_name TEXT,
        created_at TEXT NOT NULL,
        is_active INTEGER DEFAULT 1
      )
    ''');

    // Tabla de categorías
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT UNIQUE NOT NULL,
        icon TEXT NOT NULL,
        color TEXT NOT NULL,
        created_by INTEGER,
        created_at TEXT NOT NULL,
        is_active INTEGER DEFAULT 1,
        FOREIGN KEY (created_by) REFERENCES users (id) ON DELETE SET NULL
      )
    ''');

    // Tabla de gastos
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        category_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        description TEXT,
        date TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
        FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE RESTRICT
      )
    ''');

    // Insertar datos iniciales
    await _insertInitialData(db);
  }

  // Insertar datos iniciales (seed)
  Future<void> _insertInitialData(Database db) async {
    final now = DateTime.now().toIso8601String();

    // Hash de la contraseña 'admin123'
    final adminPassword = _hashPassword('admin123');

    // Insertar usuario administrador
    await db.insert('users', {
      'username': 'admin',
      'email': 'admin@contidiario.com',
      'password': adminPassword,
      'role': 'admin',
      'full_name': 'Administrador',
      'created_at': now,
      'is_active': 1,
    });

    // Insertar categorías iniciales
    final categories = [
      {
        'name': 'Hogar',
        'icon': 'home',
        'color': '#4CAF50',
        'created_by': 1,
        'created_at': now,
        'is_active': 1,
      },
      {
        'name': 'Lujo',
        'icon': 'diamond',
        'color': '#9C27B0',
        'created_by': 1,
        'created_at': now,
        'is_active': 1,
      },
      {
        'name': 'Salida',
        'icon': 'restaurant',
        'color': '#FF9800',
        'created_by': 1,
        'created_at': now,
        'is_active': 1,
      },
      {
        'name': 'Emergencia',
        'icon': 'local_hospital',
        'color': '#F44336',
        'created_by': 1,
        'created_at': now,
        'is_active': 1,
      },
      {
        'name': 'Recibos',
        'icon': 'receipt',
        'color': '#2196F3',
        'created_by': 1,
        'created_at': now,
        'is_active': 1,
      },
      {
        'name': 'Crédito',
        'icon': 'credit_card',
        'color': '#607D8B',
        'created_by': 1,
        'created_at': now,
        'is_active': 1,
      },
    ];

    for (var category in categories) {
      await db.insert('categories', category);
    }
  }

  // Función para hashear contraseñas
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  // Verificar contraseña
  bool verifyPassword(String password, String hashedPassword) {
    return _hashPassword(password) == hashedPassword;
  }

  // Hash una contraseña (pública para uso externo)
  String hashPassword(String password) {
    return _hashPassword(password);
  }

  // Cerrar base de datos
  Future<void> close() async {
    final db = await instance.database;
    await db.close();
  }

  // Eliminar base de datos (solo para desarrollo/testing)
  Future<void> deleteDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'conti_diario.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }

  // Resetear base de datos (solo para desarrollo/testing)
  Future<void> resetDatabase() async {
    await deleteDatabase();
    _database = await _initDB('conti_diario.db');
  }
}
