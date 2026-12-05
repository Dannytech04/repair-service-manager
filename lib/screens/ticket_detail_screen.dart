import 'package:flutter/material.dart';
import '../models/repair_ticket.dart';
import '../providers/repair_provider.dart';
import 'ticket_form_screen.dart';

class TicketDetailScreen extends StatelessWidget {
  final RepairProvider provider;
  final int ticketId;

  const TicketDetailScreen({
    super.key,
    required this.provider,
    required this.ticketId,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final match = provider.allTickets.where((t) => t.id == ticketId);
        if (match.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Ticket Details')),
            body: const Center(child: Text('Ticket no longer exists.')),
          );
        }

        final ticket = match.first;
        final curr = provider.currencySymbol;
        final theme = Theme.of(context);

        return Scaffold(
          appBar: AppBar(
            title: Text('${ticket.ticketCode} • ${ticket.deviceModel}'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                tooltip: 'Edit Ticket',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TicketFormScreen(
                        provider: provider,
                        existingTicket: ticket,
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Delete Ticket',
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete Repair Ticket?'),
                      content: Text(
                        'Remove ticket ${ticket.ticketCode} (${ticket.deviceModel}) permanently?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await provider.deleteTicket(ticket.id!);
                    if (context.mounted) Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Update Repair Stage',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: RepairTicket.statuses.map((st) {
                          final selected = ticket.status == st;
                          return ChoiceChip(
                            label: Text(st),
                            selected: selected,
                            onSelected: (_) =>
                                provider.updateTicketStatus(ticket, st),
                          );
                        }).toList(),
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
                        'Billing & Payment (${ticket.paymentStatus})',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(height: 24),
                      _row('Estimated Charge', '$curr${ticket.estimatedCost.toStringAsFixed(2)}'),
                      _row('Amount Paid', '$curr${ticket.amountPaid.toStringAsFixed(2)}'),
                      _row(
                        'Balance Due',
                        '$curr${ticket.balanceDue.toStringAsFixed(2)}',
                        valueColor: ticket.balanceDue > 0 ? Colors.orange : Colors.green,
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
                        'Customer & Device Specs',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(height: 24),
                      _row('Customer', ticket.customerName),
                      _row('Phone', ticket.customerPhone),
                      _row('Device Type', ticket.deviceType),
                      _row('Model', ticket.deviceModel),
                      if (ticket.serialOrImei.isNotEmpty)
                        _row('Serial / IMEI', ticket.serialOrImei),
                      _row('Service Type', ticket.serviceType),
                      _row('Logged Date', ticket.createdAt),
                      _row('Last Updated', ticket.updatedAt),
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
                        'Fault & Technician Notes',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(ticket.issueDescription),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _row(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}