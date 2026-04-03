import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/api_client.dart';
import '../../widgets/category_card.dart';
import '../auth/login_screen.dart';
import '../providers/provider_list_screen.dart';
import '../requests/create_request_screen.dart';
import '../requests/request_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List categories = [];
  bool isLoading = true;
  String userName = '';

  final Map<String, String> categorySubtitles = {
    'Experts': 'Book specialists',
    'Teams': 'Hire crews',
    'Trainers': 'Arrange training support',
    'Skilled Trades': 'Find technical workers',
    'Events': 'Staff your event',
    'Food Providers': 'Order catering',
    'Transport': 'Find transport units',
    'B2B Staffing': 'Scale workforce fast',
  };

  @override
  void initState() {
    super.initState();
    loadHome();
  }

  Future<void> loadHome() async {
    final prefs = await SharedPreferences.getInstance();
    userName = prefs.getString('user_name') ?? '';

    try {
      final response = await ApiClient.get('categories.php');
      if (response['success'] == true) {
        categories = response['data'];
      }
    } catch (e) {
      debugPrint('Home load error: $e');
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  IconData getCategoryIcon(String iconName) {
    switch (iconName) {
      case 'psychology':
        return Icons.psychology;
      case 'groups':
        return Icons.groups;
      case 'school':
        return Icons.school;
      case 'construction':
        return Icons.construction;
      case 'event':
        return Icons.event;
      case 'restaurant':
        return Icons.restaurant;
      case 'local_shipping':
        return Icons.local_shipping;
      case 'business_center':
        return Icons.business_center;
      default:
        return Icons.category;
    }
  }

  Widget quickAction({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Icon(icon, size: 34, color: Colors.indigo),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(subtitle, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }

  int gridCount(double width) {
    if (width > 1100) return 4;
    if (width > 750) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('HopX Live MVP'),
        actions: [
          IconButton(onPressed: logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1150),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: Colors.indigo,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Welcome, $userName',
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Create structured quantity-based service requests and find matching providers.',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                ElevatedButton.icon(
                                  onPressed: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const CreateRequestScreen(),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.add),
                                  label: const Text('Create Service Request'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: Colors.indigo,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          if (constraints.maxWidth > 800)
                            Row(
                              children: [
                                quickAction(
                                  title: 'View Requests',
                                  subtitle:
                                      'Open and manage all service requests',
                                  icon: Icons.list_alt,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const RequestListScreen(),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(width: 12),
                                quickAction(
                                  title: 'Browse Providers',
                                  subtitle:
                                      'See individuals, teams, and companies',
                                  icon: Icons.business_center,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const ProviderListScreen(),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            )
                          else
                            Column(
                              children: [
                                quickAction(
                                  title: 'View Requests',
                                  subtitle:
                                      'Open and manage all service requests',
                                  icon: Icons.list_alt,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const RequestListScreen(),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: 12),
                                quickAction(
                                  title: 'Browse Providers',
                                  subtitle:
                                      'See individuals, teams, and companies',
                                  icon: Icons.business_center,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const ProviderListScreen(),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          const SizedBox(height: 24),
                          const Text(
                            'Categories',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 14),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: categories.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: gridCount(
                                    constraints.maxWidth,
                                  ),
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                  childAspectRatio: 1.15,
                                ),
                            itemBuilder: (context, index) {
                              final item = categories[index];
                              final title = item['name'] ?? '';
                              return CategoryCard(
                                icon: getCategoryIcon(item['icon'] ?? ''),
                                title: title,
                                subtitle:
                                    categorySubtitles[title] ??
                                    'Explore services',
                              );
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
    );
  }
}
