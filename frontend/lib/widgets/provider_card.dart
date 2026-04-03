import 'package:flutter/material.dart';

class ProviderCard extends StatelessWidget {
  final Map<String, dynamic> provider;

  const ProviderCard({super.key, required this.provider});

  Color availabilityColor(String status) {
    switch (status) {
      case 'available':
        return Colors.green;
      case 'limited':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  String formatProviderType(String value) {
    switch (value) {
      case 'individual':
        return 'Individual';
      case 'team':
        return 'Team / Crew';
      case 'company':
        return 'Company Provider';
      default:
        return value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final availability = provider['availability_status'] ?? 'unknown';

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              provider['name'] ?? '',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _InfoChip(
                  label: 'Type',
                  value: formatProviderType(provider['provider_type'] ?? ''),
                ),
                _InfoChip(
                  label: 'Category',
                  value: provider['category_name'] ?? '-',
                ),
                _InfoChip(
                  label: 'Capacity',
                  value: '${provider['capacity'] ?? '-'}',
                ),
                _InfoChip(
                  label: 'Location',
                  value: provider['location'] ?? '-',
                ),
                _InfoChip(
                  label: 'Rating',
                  value: '${provider['rating'] ?? '-'}',
                ),
              ],
            ),
            const SizedBox(height: 12),
            Chip(
              label: Text(
                availability,
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: availabilityColor(availability),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;

  const _InfoChip({required this.label, required this.value});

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
