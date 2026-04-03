import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../widgets/request_card.dart';
import 'request_detail_screen.dart';

class RequestListScreen extends StatefulWidget {
  const RequestListScreen({super.key});

  @override
  State<RequestListScreen> createState() => _RequestListScreenState();
}

class _RequestListScreenState extends State<RequestListScreen> {
  List requests = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadRequests();
  }

  Future<void> loadRequests() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await ApiClient.get('requests_list.php');
      if (response['success'] == true) {
        requests = response['data'];
      }
    } catch (e) {
      debugPrint('Request load error: $e');
    }

    setState(() {
      isLoading = false;
    });
  }

  bool isClosedRequest(String status) {
    return status == 'fulfilled' || status == 'cancelled';
  }

  Future<void> deleteRequest(int requestId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete request'),
        content: const Text(
          'Are you sure you want to delete this closed request?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final response = await ApiClient.post('requests_delete.php', {
        'id': requestId,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['message'] ?? 'Delete response received'),
        ),
      );

      if (response['success'] == true) {
        loadRequests();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Delete failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Service Requests')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : requests.isEmpty
          ? const Center(child: Text('No requests found'))
          : RefreshIndicator(
              onRefresh: loadRequests,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: requests.length,
                itemBuilder: (context, index) {
                  final item = requests[index];
                  final closed = isClosedRequest(item['status'] ?? 'open');

                  return RequestCard(
                    request: item,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              RequestDetailScreen(requestId: item['id']),
                        ),
                      );
                      loadRequests();
                    },
                    onDelete: closed ? () => deleteRequest(item['id']) : null,
                  );
                },
              ),
            ),
    );
  }
}
