import 'package:flutter/material.dart';
import '../models/repair_ticket.dart';
import '../providers/repair_provider.dart';

class TicketFormScreen extends StatefulWidget {
  final RepairProvider provider;
  final RepairTicket? existingTicket;

  const TicketFormScreen({
    super.key,
    required this.provider,
    this.existingTicket,
  });

  @override
  State<TicketFormScreen> createState() => _TicketFormScreenState();
}

class _TicketFormScreenState extends State<TicketFormScreen> {
  final _formKey = GlobalKey<FormState>();

  bool _isNewCustomer = false;
  int? _selectedCustomerId;

  late TextEditingController _newCustNameCtrl;
  late TextEditingController _newCustPhoneCtrl;
  late TextEditingController _newCustNotesCtrl;

  late TextEditingController _ticketCodeCtrl;
  late String _deviceType;
  late TextEditingController _deviceModelCtrl;
  late TextEditingController _serialCtrl;
  late String _serviceType;
  late String _status;
  late TextEditingController _issueCtrl;
  late TextEditingController _estCostCtrl;
  late TextEditingController _paidCtrl;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTicket;
    final customers = widget.provider.customers;

    if (t != null) {
      _selectedCustomerId = t.customerId;
      _isNewCustomer = false;
    } else if (customers.isNotEmpty) {
      _selectedCustomerId = customers.first.id;
      _isNewCustomer = false;
    } else {
      _isNewCustomer = true;
    }

    _newCustNameCtrl = TextEditingController();
    _newCustPhoneCtrl = TextEditingController();
    _newCustNotesCtrl = TextEditingController();

    _ticketCodeCtrl = TextEditingController(
      text: t?.ticketCode ?? widget.provider.generateNextTicketCode(),
    );
    _deviceType = t?.deviceType ?? RepairTicket.deviceTypes.first;
    _deviceModelCtrl = TextEditingController(text: t?.deviceModel ?? '');
    _serialCtrl = TextEditingController(text: t?.serialOrImei ?? '');
    _serviceType = t?.serviceType ?? RepairTicket.serviceTypes.first;
    _status = t?.status ?? RepairTicket.statuses.first;
    _issueCtrl = TextEditingController(text: t?.issueDescription ?? '');
    _estCostCtrl = TextEditingController(
      text: t != null ? t.estimatedCost.toStringAsFixed(0) : '',
    );
    _paidCtrl = TextEditingController(
      text: t != null ? t.amountPaid.toStringAsFixed(0) : '0',
    );
  }

  @override
  void dispose() {
    _newCustNameCtrl.dispose();
    _newCustPhoneCtrl.dispose();
    _newCustNotesCtrl.dispose();
    _ticketCodeCtrl.dispose();
    _deviceModelCtrl.dispose();
    _serialCtrl.dispose();
    _issueCtrl.dispose();
    _estCostCtrl.dispose();
    _paidCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    int customerId;
    if (_isNewCustomer) {
      customerId = await widget.provider.addCustomer(
        fullName: _newCustNameCtrl.text,
        phone: _newCustPhoneCtrl.text,
        notes: _newCustNotesCtrl.text,
      );
    } else {
      if (_selectedCustomerId == null) return;
      customerId = _selectedCustomerId!;
    }

    final today = DateTime.now().toIso8601String().split('T').first;
    final estCost = double.tryParse(_estCostCtrl.text.trim()) ?? 0.0;
    final paid = double.tryParse(_paidCtrl.text.trim()) ?? 0.0;

    final ticket = RepairTicket(
      id: widget.existingTicket?.id,
      customerId: customerId,
      ticketCode: _ticketCodeCtrl.text.trim(),
      deviceType: _deviceType,
      deviceModel: _deviceModelCtrl.text.trim(),
      serialOrImei: _serialCtrl.text.trim(),
      issueDescription: _issueCtrl.text.trim(),
      serviceType: _serviceType,
      status: _status,
      estimatedCost: estCost,
      amountPaid: paid,
      createdAt: widget.existingTicket?.createdAt ?? today,
      updatedAt: today,
    );

    await widget.provider.saveTicket(ticket);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingTicket != null;
    final customers = widget.provider.customers;
    final curr = widget.provider.currencySymbol;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing
              ? 'Edit Ticket ${widget.existingTicket!.ticketCode}'
              : 'New Repair Ticket',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Customer Details',
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (customers.isNotEmpty)
                          TextButton.icon(
                            onPressed: () {
                              setState(() {
                                _isNewCustomer = !_isNewCustomer;
                                if (!_isNewCustomer &&
                                    _selectedCustomerId == null) {
                                  _selectedCustomerId = customers.first.id;
                                }
                              });
                            },
                            icon: Icon(
                              _isNewCustomer ? Icons.people : Icons.person_add,
                              size: 18,
                            ),
                            label:
                                Text(_isNewCustomer ? 'Existing' : 'New Client'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_isNewCustomer) ...[
                      TextFormField(
                        controller: _newCustNameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Customer Full Name *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter customer name'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _newCustPhoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Phone / WhatsApp Number *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter phone number'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _newCustNotesCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Customer Notes (Optional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ] else
                      DropdownButtonFormField<int>(
                        initialValue: _selectedCustomerId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Select Customer *',
                          border: OutlineInputBorder(),
                        ),
                        items: customers
                            .map((c) => DropdownMenuItem<int>(
                                  value: c.id,
                                  child: Text(
                                    '${c.fullName} (${c.phone})',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ))
                            .toList(),
                        onChanged: (val) =>
                            setState(() => _selectedCustomerId = val),
                        validator: (v) =>
                            v == null ? 'Please select a customer' : null,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Device & Fault Information',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _ticketCodeCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Ticket Code *',
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Required'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _deviceType,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Device Type',
                              border: OutlineInputBorder(),
                            ),
                            items: RepairTicket.deviceTypes
                                .map((d) => DropdownMenuItem(
                                      value: d,
                                      child: Text(
                                        d,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _deviceType = val);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _deviceModelCtrl,
                      decoration: const InputDecoration(
                        labelText:
                            'Device Brand & Model * (e.g. HP EliteBook 840)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter device model'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _serialCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Serial Number / IMEI (Optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _serviceType,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Service Category',
                        border: OutlineInputBorder(),
                      ),
                      items: RepairTicket.serviceTypes
                          .map((s) => DropdownMenuItem(
                                value: s,
                                child: Text(
                                  s,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _serviceType = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _issueCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Fault Description / Work Required *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Describe the issue'
                          : null,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status & Service Charges',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _status,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Repair Progress Status',
                        border: OutlineInputBorder(),
                      ),
                      items: RepairTicket.statuses
                          .map((st) => DropdownMenuItem(
                                value: st,
                                child: Text(
                                  st,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _status = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _estCostCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: InputDecoration(
                              labelText: 'Total Charge ($curr) *',
                              border: const OutlineInputBorder(),
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Required';
                              }
                              if (double.tryParse(v.trim()) == null) {
                                return 'Invalid number';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _paidCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: InputDecoration(
                              labelText: 'Amount Paid ($curr)',
                              border: const OutlineInputBorder(),
                            ),
                            validator: (v) {
                              if (v != null &&
                                  v.trim().isNotEmpty &&
                                  double.tryParse(v.trim()) == null) {
                                return 'Invalid number';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.save),
              label: Text(
                isEditing ? 'Update Repair Ticket' : 'Create Repair Ticket',
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}