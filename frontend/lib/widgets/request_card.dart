import 'package:flutter/material.dart';

class RequestCard extends StatelessWidget {
  final Map<String, dynamic> request;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const RequestCard({
    super.key,
    required this.request,
    required this.onTap,
    this.onDelete,
  });

  Color getStatusColor(String status) {
    switch (status) {
      case 'fulfilled':
        return Colors.green;
      case 'in_progress':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  String extractCity(String location) {
    if (location.trim().isEmpty) return '-';
    final parts = location.split(',');
    return parts.first.trim();
  }

  String formatPreference(String value) {
    switch (value) {
      case 'individual':
        return 'Individual';
      case 'team':
        return 'Team / Crew';
      case 'company':
        return 'Company';
      case 'any':
        return 'Any';
      default:
        return value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = request['status'] ?? 'open';
    final location = request['location'] ?? '';
    final city = extractCity(location);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                request['role_service_type'] ?? '',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _InfoBadge(
                    label: 'Category',
                    value: request['category_name'] ?? '-',
                  ),
                  _InfoBadge(
                    label: 'Quantity',
                    value: '${request['quantity_needed'] ?? '-'}',
                  ),
                  _InfoBadge(label: 'City', value: city),
                  _InfoBadge(
                    label: 'Budget',
                    value:
                        '${request['budget_type'] ?? '-'} - ${request['budget_amount'] ?? '-'}',
                  ),
                  _InfoBadge(
                    label: 'Preference',
                    value: formatPreference(
                      request['provider_preference'] ?? 'any',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Chip(
                    label: Text(
                      status,
                      style: const TextStyle(color: Colors.white),
                    ),
                    backgroundColor: getStatusColor(status),
                  ),
                  const Spacer(),
                  if (onDelete != null)
                    OutlinedButton.icon(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final String label;
  final String value;

  const _InfoBadge({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xfff3f4f8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
    );
  }
}
