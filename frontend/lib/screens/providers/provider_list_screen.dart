import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../widgets/provider_card.dart';

class ProviderListScreen extends StatefulWidget {
  const ProviderListScreen({super.key});

  @override
  State<ProviderListScreen> createState() => _ProviderListScreenState();
}

class _ProviderListScreenState extends State<ProviderListScreen> {
  List providers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProviders();
  }

  Future<void> loadProviders() async {
    try {
      final response = await ApiClient.get('providers.php');
      if (response['success'] == true) {
        providers = response['data'];
      }
    } catch (e) {
      debugPrint('Provider load error: $e');
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Providers')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : providers.isEmpty
          ? const Center(child: Text('No providers found'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: providers.length,
              itemBuilder: (context, index) {
                return ProviderCard(provider: providers[index]);
              },
            ),
    );
  }
}
