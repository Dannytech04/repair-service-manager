import 'package:flutter/material.dart';
import '../models/repair_ticket.dart';
import '../providers/repair_provider.dart';
import 'ticket_detail_screen.dart';

class TicketsScreen extends StatelessWidget {
  final RepairProvider provider;

  const TicketsScreen({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final tickets = provider.filteredTickets;
    final curr = provider.currencySymbol;
    final filters = ['ALL', 'ACTIVE', ...RepairTicket.statuses];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search ticket code, customer, device, or fault...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: provider.setSearchQuery,
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final filter = filters[index];
              return ChoiceChip(
                label: Text(filter),
                selected: provider.statusFilter == filter,
                onSelected: (_) => provider.setStatusFilter(filter),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: tickets.isEmpty
              ? const Center(child: Text('No matching repair tickets found.'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: tickets.length,
                  itemBuilder: (context, index) {
                    final ticket = tickets[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(
                          '${ticket.ticketCode} • ${ticket.deviceModel}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${ticket.customerName} (${ticket.customerPhone})\nStatus: ${ticket.status} • ${ticket.serviceType}',
                        ),
                        isThreeLine: true,
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '$curr${ticket.estimatedCost.toStringAsFixed(0)}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              ticket.balanceDue > 0
                                  ? 'Bal: $curr${ticket.balanceDue.toStringAsFixed(0)}'
                                  : 'Paid',
                              style: TextStyle(
                                fontSize: 12,
                                color: ticket.balanceDue > 0
                                    ? Colors.orange
                                    : Colors.green,
                              ),
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TicketDetailScreen(
                                provider: provider,
                                ticketId: ticket.id!,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}