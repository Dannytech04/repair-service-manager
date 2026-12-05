import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/customer.dart';
import '../models/repair_ticket.dart';
import '../services/repair_db.dart';

class RepairProvider extends ChangeNotifier {
  List<Customer> _customers = [];
  List<RepairTicket> _tickets = [];
  bool _isLoading = false;
  bool _isDarkMode = true;
  String _currencySymbol = '₦';
  String _statusFilter = 'ALL'; // ALL, ACTIVE, or specific status
  String _searchQuery = '';

  List<Customer> get customers => _customers;
  List<RepairTicket> get allTickets => _tickets;
  bool get isLoading => _isLoading;
  bool get isDarkMode => _isDarkMode;
  String get currencySymbol => _currencySymbol;
  String get statusFilter => _statusFilter;
  String get searchQuery => _searchQuery;

  List<RepairTicket> get filteredTickets {
    return _tickets.where((ticket) {
      final matchesStatus = switch (_statusFilter) {
        'ALL' => true,
        'ACTIVE' => ticket.status != 'Delivered',
        _ => ticket.status == _statusFilter,
      };
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          ticket.ticketCode.toLowerCase().contains(q) ||
          ticket.customerName.toLowerCase().contains(q) ||
          ticket.deviceModel.toLowerCase().contains(q) ||
          ticket.issueDescription.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  int get activeJobsCount =>
      _tickets.where((t) => t.status != 'Delivered').length;

  int get readyForPickupCount =>
      _tickets.where((t) => t.status == 'Ready').length;

  double get totalCollectedRevenue =>
      _tickets.fold(0.0, (sum, t) => sum + t.amountPaid);

  double get totalOutstandingBalance =>
      _tickets.fold(0.0, (sum, t) => sum + t.balanceDue);

  String generateNextTicketCode() {
    final nextNum = 1001 + _tickets.length;
    return 'DT-$nextNum';
  }

  List<RepairTicket> ticketsForCustomer(int customerId) {
    return _tickets.where((t) => t.customerId == customerId).toList();
  }

  Future<void> initialize({bool seedDemoIfEmpty = true}) async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('isDarkMode') ?? true;
    _currencySymbol = prefs.getString('currencySymbol') ?? '₦';

    if (seedDemoIfEmpty) {
      await RepairDb.seedSampleDataIfEmpty();
    }
    await refreshData();
  }

  Future<void> refreshData() async {
    _isLoading = true;
    notifyListeners();
    _customers = await RepairDb.getAllCustomers();
    _tickets = await RepairDb.getAllTicketsWithCustomers();
    _isLoading = false;
    notifyListeners();
  }

  Future<int> addCustomer({
    required String fullName,
    required String phone,
    String notes = '',
  }) async {
    final now = DateTime.now().toIso8601String().split('T').first;
    final id = await RepairDb.insertCustomer(Customer(
      fullName: fullName.trim(),
      phone: phone.trim(),
      notes: notes.trim(),
      createdAt: now,
    ));
    await refreshData();
    return id;
  }

  Future<void> deleteCustomer(int customerId) async {
    await RepairDb.deleteCustomer(customerId);
    await refreshData();
  }

  Future<void> saveTicket(RepairTicket ticket) async {
    if (ticket.id == null) {
      await RepairDb.insertTicket(ticket);
    } else {
      await RepairDb.updateTicket(ticket);
    }
    await refreshData();
  }

  Future<void> updateTicketStatus(RepairTicket ticket, String newStatus) async {
    final now = DateTime.now().toIso8601String().split('T').first;
    await RepairDb.updateTicket(
      ticket.copyWith(status: newStatus, updatedAt: now),
    );
    await refreshData();
  }

  Future<void> deleteTicket(int ticketId) async {
    await RepairDb.deleteTicket(ticketId);
    await refreshData();
  }

  void setStatusFilter(String filter) {
    _statusFilter = filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> setCurrencySymbol(String symbol) async {
    final prefs = await SharedPreferences.getInstance();
    _currencySymbol = symbol;
    await prefs.setString('currencySymbol', symbol);
    notifyListeners();
  }

  Future<void> toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = value;
    await prefs.setBool('isDarkMode', value);
    notifyListeners();
  }
}