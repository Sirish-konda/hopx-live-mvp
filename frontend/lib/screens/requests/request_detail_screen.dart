import 'package:flutter/material.dart';
import '../../core/api_client.dart';

class RequestDetailScreen extends StatefulWidget {
  final int requestId;

  const RequestDetailScreen({super.key, required this.requestId});

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  Map<String, dynamic>? request;
  List matches = [];
  bool isLoading = true;
  String selectedStatus = 'open';

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() {
      isLoading = true;
    });

    try {
      final requestResponse = await ApiClient.get(
        'requests_get.php?id=${widget.requestId}',
      );
      final matchResponse = await ApiClient.get(
        'requests_matches.php?request_id=${widget.requestId}',
      );

      if (requestResponse['success'] == true) {
        request = requestResponse['data'];
        selectedStatus = request?['status'] ?? 'open';
      }

      if (matchResponse['success'] == true) {
        matches = matchResponse['data'];
      }
    } catch (e) {
      debugPrint('Detail load error: $e');
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<void> updateStatus() async {
    final response = await ApiClient.post('requests_status_update.php', {
      'id': widget.requestId,
      'status': selectedStatus,
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(response['message'] ?? 'Status updated')),
    );

    loadData();
  }

  Widget detailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text('$label: ${value ?? '-'}'),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (request == null) {
      return const Scaffold(body: Center(child: Text('Request not found')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Request Detail')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          request!['role_service_type'] ?? '',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        detailRow('Category', request!['category_name']),
                        detailRow('Subcategory', request!['subcategory']),
                        detailRow(
                          'Quantity Needed',
                          request!['quantity_needed'],
                        ),
                        detailRow('Start Date', request!['start_date']),
                        detailRow('End Date', request!['end_date']),
                        detailRow('Shift Timing', request!['shift_timing']),
                        detailRow('Duration', request!['duration']),
                        detailRow('On-site / Off-site', request!['work_mode']),
                        detailRow('Location', request!['location']),
                        detailRow('Budget Type', request!['budget_type']),
                        detailRow('Budget Amount', request!['budget_amount']),
                        detailRow(
                          'Provider Preference',
                          request!['provider_preference'],
                        ),
                        detailRow(
                          'Tools / Equipment',
                          request!['tools_required'],
                        ),
                        detailRow(
                          'Transport Requirement',
                          request!['transport_requirement'],
                        ),
                        detailRow('Notes', request!['notes']),
                        detailRow(
                          'Partial Fulfillment',
                          request!['partial_fulfillment'].toString() == '1'
                              ? 'Yes'
                              : 'No',
                        ),
                        detailRow('Order Model', request!['order_model']),
                        detailRow('Status', request!['status']),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: selectedStatus,
                                decoration: const InputDecoration(
                                  labelText: 'Update Status',
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'open',
                                    child: Text('Open'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'in_progress',
                                    child: Text('In Progress'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'fulfilled',
                                    child: Text('Fulfilled'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'cancelled',
                                    child: Text('Cancelled'),
                                  ),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    selectedStatus = value!;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton(
                              onPressed: updateStatus,
                              child: const Text('Save'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Matched Providers',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (matches.isEmpty)
                          const Text('No matching providers found')
                        else
                          ...matches.map((provider) {
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                title: Text(provider['name']),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Type: ${provider['provider_type']}'),
                                    Text(
                                      'Category: ${provider['category_name']}',
                                    ),
                                    Text('Location: ${provider['location']}'),
                                    Text('Capacity: ${provider['capacity']}'),
                                    Text(
                                      'Availability: ${provider['availability_status']}',
                                    ),
                                    Text('Rating: ${provider['rating']}'),
                                    Text(
                                      'Match Score: ${provider['match_score']}',
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
