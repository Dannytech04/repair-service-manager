import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/customer.dart';
import '../models/repair_ticket.dart';

class RepairDb {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'dizzzy_repair_manager.db');

    _database = await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE customers (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            full_name TEXT NOT NULL,
            phone TEXT NOT NULL,
            notes TEXT,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE repair_tickets (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            customer_id INTEGER NOT NULL,
            ticket_code TEXT NOT NULL,
            device_type TEXT NOT NULL,
            device_model TEXT NOT NULL,
            serial_or_imei TEXT,
            issue_description TEXT NOT NULL,
            service_type TEXT NOT NULL,
            status TEXT NOT NULL,
            estimated_cost REAL NOT NULL,
            amount_paid REAL NOT NULL,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            FOREIGN KEY (customer_id) REFERENCES customers (id) ON DELETE CASCADE
          )
        ''');
      },
    );
    return _database!;
  }

  // --- Customer CRUD ---

  static Future<int> insertCustomer(Customer customer) async {
    final db = await database;
    return db.insert('customers', customer.toMap());
  }

  static Future<int> updateCustomer(Customer customer) async {
    final db = await database;
    return db.update(
      'customers',
      customer.toMap(),
      where: 'id = ?',
      whereArgs: [customer.id],
    );
  }

  static Future<int> deleteCustomer(int id) async {
    final db = await database;
    return db.delete('customers', where: 'id = ?', whereArgs: [id]);
  }

  static Future<List<Customer>> getAllCustomers() async {
    final db = await database;
    final rows = await db.query('customers', orderBy: 'full_name ASC');
    return rows.map((row) => Customer.fromMap(row)).toList();
  }

  // --- Repair Ticket CRUD (with Customer JOIN) ---

  static Future<int> insertTicket(RepairTicket ticket) async {
    final db = await database;
    return db.insert('repair_tickets', ticket.toMap());
  }

  static Future<int> updateTicket(RepairTicket ticket) async {
    final db = await database;
    return db.update(
      'repair_tickets',
      ticket.toMap(),
      where: 'id = ?',
      whereArgs: [ticket.id],
    );
  }

  static Future<int> deleteTicket(int id) async {
    final db = await database;
    return db.delete('repair_tickets', where: 'id = ?', whereArgs: [id]);
  }

  static Future<List<RepairTicket>> getAllTicketsWithCustomers() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT 
        t.*,
        c.full_name AS customer_name,
        c.phone AS customer_phone
      FROM repair_tickets t
      INNER JOIN customers c ON t.customer_id = c.id
      ORDER BY t.id DESC
    ''');
    return rows.map((row) => RepairTicket.fromMap(row)).toList();
  }

  static Future<void> seedSampleDataIfEmpty() async {
    final db = await database;
    final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM customers'),
        ) ??
        0;
    if (count > 0) return;

    final now = DateTime.now().toIso8601String().split('T').first;

    final cust1 = await insertCustomer(Customer(
      fullName: 'Chinedu Okafor',
      phone: '0803 451 2290',
      notes: 'Regular laptop client',
      createdAt: now,
    ));

    final cust2 = await insertCustomer(Customer(
      fullName: 'Amina Yusuf',
      phone: '0812 884 1903',
      notes: 'Referred via WhatsApp',
      createdAt: now,
    ));

    await insertTicket(RepairTicket(
      customerId: cust1,
      ticketCode: 'DT-1001',
      deviceType: 'Laptop',
      deviceModel: 'HP EliteBook 840 G6',
      serialOrImei: '5CG9421KLM',
      issueDescription: 'Windows boot loop + SSD upgrade & fresh OS install',
      serviceType: 'OS / Flashing',
      status: 'Ready',
      estimatedCost: 25000,
      amountPaid: 15000,
      createdAt: now,
      updatedAt: now,
    ));

    await insertTicket(RepairTicket(
      customerId: cust2,
      ticketCode: 'DT-1002',
      deviceType: 'iPhone',
      deviceModel: 'iPhone 13 Pro',
      serialOrImei: '356789104512349',
      issueDescription: 'Cracked OLED display replacement + battery health check',
      serviceType: 'Screen / Battery',
      status: 'Awaiting Parts',
      estimatedCost: 95000,
      amountPaid: 50000,
      createdAt: now,
      updatedAt: now,
    ));
  }
}