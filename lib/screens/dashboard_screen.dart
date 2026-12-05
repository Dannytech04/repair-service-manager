import 'package:flutter/material.dart';
import '../providers/repair_provider.dart';
import 'ticket_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  final RepairProvider provider;

  const DashboardScreen({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final curr = provider.currencySymbol;
    final recent = provider.allTickets.take(6).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: _metricCard(
                context,
                title: 'Active Jobs',
                value: '${provider.activeJobsCount}',
                subtitle: '${provider.readyForPickupCount} ready for pickup',
                icon: Icons.build_circle_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _metricCard(
                context,
                title: 'Customers',
                value: '${provider.customers.length}',
                subtitle: '${provider.allTickets.length} total tickets',
                icon: Icons.people_outline,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _metricCard(
                context,
                title: 'Collected Revenue',
                value: '$curr${provider.totalCollectedRevenue.toStringAsFixed(0)}',
                subtitle: 'Payments received',
                icon: Icons.payments_outlined,
                valueColor: Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _metricCard(
                context,
                title: 'Balance Due',
                value: '$curr${provider.totalOutstandingBalance.toStringAsFixed(0)}',
                subtitle: 'Pending collection',
                icon: Icons.account_balance_wallet_outlined,
                valueColor: provider.totalOutstandingBalance > 0
                    ? Colors.orange
                    : Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Recent Repair Tickets',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        if (recent.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'No repair tickets yet. Tap + New Ticket to log a device.',
                ),
              ),
            ),
          )
        else
          ...recent.map((ticket) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  child: Icon(_deviceIcon(ticket.deviceType), size: 20),
                ),
                title: Text(
                  '${ticket.ticketCode} • ${ticket.deviceModel}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('${ticket.customerName} • ${ticket.status}'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$curr${ticket.estimatedCost.toStringAsFixed(0)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      ticket.paymentStatus,
                      style: TextStyle(
                        fontSize: 12,
                        color: ticket.paymentStatus == 'Paid'
                            ? Colors.green
                            : Colors.orange,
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
          }),
      ],
    );
  }

  IconData _deviceIcon(String type) {
    return switch (type) {
      'Laptop' => Icons.laptop_mac,
      'Desktop PC' => Icons.desktop_windows,
      'Android' => Icons.phone_android,
      'iPhone' => Icons.phone_iphone,
      _ => Icons.devices,
    };
  }

  Widget _metricCard(
    BuildContext context, {
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    Color? valueColor,
  }) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(icon, size: 18, color: theme.colorScheme.primary),
              ],
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: valueColor,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}