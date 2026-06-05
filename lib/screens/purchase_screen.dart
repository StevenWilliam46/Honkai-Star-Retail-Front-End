import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PurchaseScreen extends StatelessWidget {
  const PurchaseScreen({super.key});

  final List<Map<String, String>> _purchaseStatus = const [
    {
      'title': 'Waiting for Confirmation',
      'subtitle': 'Your order will be processed soon',
      'status': 'Pending',
    },
    {
      'title': 'On the way',
      'subtitle': 'Your order is on its way',
      'status': 'On Delivery',
    },
    {
      'title': 'Delivered',
      'subtitle': 'Your order has been delivered',
      'status': 'Delivered',
    },
  ];

  final List<Map<String, String>> _orderHistory = const [
    {
      'id': 'PO-20260601-001',
      'date': '01 Jun 2026',
      'total': '120K',
      'status': 'Delivered',
    },
    {
      'id': 'PO-20260528-002',
      'date': '28 Mei 2026',
      'total': '80K',
      'status': 'Canceled',
    },
    {
      'id': 'PO-20260520-003',
      'date': '20 Mei 2026',
      'total': '220K',
      'status': 'Delivered',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Purchase', style: AppTheme.headingMedium),
            const SizedBox(height: 24),
            const Text('Purchase Status', style: AppTheme.headingSmall),
            const SizedBox(height: 12),
            ..._purchaseStatus.map((status) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppTheme.primary.withOpacity(0.2),
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              status['title'] ?? '',
                              style: AppTheme.bodyLarge,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              status['subtitle'] ?? '',
                              style: AppTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.accent.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          status['status'] ?? '',
                          style: const TextStyle(
                            color: AppTheme.accent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
            const SizedBox(height: 24),
            const Text('Purchase History', style: AppTheme.headingSmall),
            const SizedBox(height: 12),
            if (_orderHistory.isEmpty)
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppTheme.cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
                ),
                padding: const EdgeInsets.all(24),
                child: const Text(
                  'No purchase history available.',
                  style: AppTheme.bodyMedium,
                ),
              )
            else
              ..._orderHistory.map((order) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.primary.withOpacity(0.2),
                      ),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              order['id'] ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              order['status'] ?? '',
                              style: const TextStyle(
                                color: AppTheme.accent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Date: ${order['date']}',
                          style: AppTheme.bodyMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Total: ${order['total']}',
                          style: AppTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
          ],
        ),
      ),
    );
  }
}
