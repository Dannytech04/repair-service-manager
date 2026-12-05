import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:repair_service_manager/main.dart';
import 'package:repair_service_manager/models/repair_ticket.dart';
import 'package:repair_service_manager/providers/repair_provider.dart';

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    final dbPath = await getDatabasesPath();
    await deleteDatabase(join(dbPath, 'dizzzy_repair_manager.db'));
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'isDarkMode': true,
      'currencySymbol': '₦',
    });
  });

  test('RepairTicket computes balanceDue and paymentStatus accurately', () {
    const depositTicket = RepairTicket(
      customerId: 1,
      ticketCode: 'DT-2001',
      deviceType: 'Laptop',
      deviceModel: 'Dell Latitude 7490',
      issueDescription: 'Charging port replacement',
      serviceType: 'Hardware Repair',
      status: 'In Repair',
      estimatedCost: 30000,
      amountPaid: 10000,
      createdAt: '2026-12-05',
      updatedAt: '2026-12-05',
    );

    expect(depositTicket.balanceDue, 20000);
    expect(depositTicket.paymentStatus, 'Deposit');
    expect(depositTicket.isActive, true);

    final paidTicket = depositTicket.copyWith(
      amountPaid: 30000,
      status: 'Delivered',
    );
    expect(paidTicket.balanceDue, 0);
    expect(paidTicket.paymentStatus, 'Paid');
    expect(paidTicket.isActive, false);
  });

  test('RepairProvider initializes seeded SQLite data and relational joins',
      () async {
    final provider = RepairProvider();
    await provider.initialize(seedDemoIfEmpty: true);

    expect(provider.customers.length, 2);
    expect(provider.allTickets.length, 2);
    expect(provider.activeJobsCount, 2);
    expect(provider.readyForPickupCount, 1);
    expect(provider.totalCollectedRevenue, 65000);
    expect(provider.totalOutstandingBalance, 55000);

    final laptopTicket =
        provider.allTickets.firstWhere((t) => t.ticketCode == 'DT-1001');
    expect(laptopTicket.customerName, 'Chinedu Okafor');
    expect(laptopTicket.customerPhone, '0803 451 2290');
  });

  test('Adding and cascade-deleting a customer updates linked tickets',
      () async {
    final provider = RepairProvider();
    await provider.initialize(seedDemoIfEmpty: false);

    final newCustId = await provider.addCustomer(
      fullName: 'Tunde Bakare',
      phone: '0809 111 2233',
    );

    await provider.saveTicket(RepairTicket(
      customerId: newCustId,
      ticketCode: 'DT-1003',
      deviceType: 'Android',
      deviceModel: 'Samsung Galaxy S23',
      issueDescription: 'FRP unlock & firmware flash',
      serviceType: 'Unlock / Bypass',
      status: 'Diagnosing',
      estimatedCost: 15000,
      amountPaid: 15000,
      createdAt: '2026-12-05',
      updatedAt: '2026-12-05',
    ));

    expect(provider.allTickets.any((t) => t.ticketCode == 'DT-1003'), true);

    await provider.deleteCustomer(newCustId);
    expect(provider.allTickets.any((t) => t.ticketCode == 'DT-1003'), false);
  });

  testWidgets('Dashboard renders workshop metrics and updates ticket stage',
      (WidgetTester tester) async {
    final provider = RepairProvider();
    await provider.initialize(seedDemoIfEmpty: true);

    await tester.pumpWidget(RepairServiceManagerApp(provider: provider));
    await tester.pumpAndSettle();

    expect(find.text('DIZZZY Tech Repair'), findsOneWidget);
    expect(find.text('₦65000'), findsOneWidget);
    expect(find.text('₦55000'), findsOneWidget);

    await tester.tap(find.text('Tickets'));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('DT-1002'));
    await tester.pumpAndSettle();

    expect(find.text('Update Repair Stage'), findsOneWidget);

    await tester.ensureVisible(find.text('Ready'));
    await tester.tap(find.text('Ready'));
    await tester.pumpAndSettle();

    expect(provider.readyForPickupCount, 2);
  });
}