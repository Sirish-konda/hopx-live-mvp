import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/api_client.dart';

class CreateRequestScreen extends StatefulWidget {
  const CreateRequestScreen({super.key});

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final subcategoryController = TextEditingController();
  final roleController = TextEditingController();
  final quantityController = TextEditingController(text: '1');
  final shiftTimingController = TextEditingController();
  final durationController = TextEditingController();
  final locationController = TextEditingController();
  final budgetAmountController = TextEditingController();
  final toolsController = TextEditingController();
  final transportController = TextEditingController();
  final notesController = TextEditingController();

  List categories = [];
  bool isLoading = true;
  bool isSubmitting = false;
  bool partialFulfillment = false;

  int? selectedCategoryId;
  String workMode = 'on_site';
  String budgetType = 'hourly';
  String providerPreference = 'any';
  String orderModel = 'quantity_booking';

  DateTime? startDate;
  DateTime? endDate;

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future<void> loadCategories() async {
    try {
      final response = await ApiClient.get('categories.php');
      if (response['success'] == true) {
        categories = response['data'];
        if (categories.isNotEmpty) {
          selectedCategoryId = categories.first['id'];
        }
      }
    } catch (e) {
      debugPrint('Category load error: $e');
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<void> pickDate(bool isStart) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year),
      lastDate: DateTime(now.year + 3),
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          startDate = picked;
        } else {
          endDate = picked;
        }
      });
    }
  }

  String formatDate(DateTime? date) {
    if (date == null) return 'Select date';
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> submitRequest() async {
    if (selectedCategoryId == null ||
        roleController.text.trim().isEmpty ||
        locationController.text.trim().isEmpty ||
        startDate == null ||
        endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('user_id');

      final response = await ApiClient.post('requests_create.php', {
        'user_id': userId,
        'category_id': selectedCategoryId,
        'subcategory': subcategoryController.text.trim(),
        'role_service_type': roleController.text.trim(),
        'quantity_needed': int.tryParse(quantityController.text.trim()) ?? 1,
        'start_date': formatDate(startDate),
        'end_date': formatDate(endDate),
        'shift_timing': shiftTimingController.text.trim(),
        'duration': durationController.text.trim(),
        'work_mode': workMode,
        'location': locationController.text.trim(),
        'budget_type': budgetType,
        'budget_amount':
            double.tryParse(budgetAmountController.text.trim()) ?? 0,
        'provider_preference': providerPreference,
        'tools_required': toolsController.text.trim(),
        'transport_requirement': transportController.text.trim(),
        'notes': notesController.text.trim(),
        'partial_fulfillment': partialFulfillment ? 1 : 0,
        'order_model': orderModel,
      });

      if (response['success'] == true) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Service request created successfully')),
        );
        Navigator.pop(context, true);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? 'Request creation failed'),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }

    setState(() {
      isSubmitting = false;
    });
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  void dispose() {
    subcategoryController.dispose();
    roleController.dispose();
    quantityController.dispose();
    shiftTimingController.dispose();
    durationController.dispose();
    locationController.dispose();
    budgetAmountController.dispose();
    toolsController.dispose();
    transportController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Create Service Request')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    sectionTitle('Service Details'),
                    DropdownButtonFormField<int>(
                      initialValue: selectedCategoryId,
                      decoration: const InputDecoration(
                        labelText: 'Service Category',
                      ),
                      items: categories.map<DropdownMenuItem<int>>((category) {
                        return DropdownMenuItem<int>(
                          value: category['id'],
                          child: Text(category['name']),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCategoryId = value;
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: subcategoryController,
                      decoration: const InputDecoration(
                        labelText: 'Subcategory',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: roleController,
                      decoration: const InputDecoration(
                        labelText: 'Role or Service Type *',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: quantityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Quantity Needed',
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: orderModel,
                      decoration: const InputDecoration(
                        labelText: 'Order Model',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'instant_booking',
                          child: Text('Instant Booking'),
                        ),
                        DropdownMenuItem(
                          value: 'request_for_quote',
                          child: Text('Request for Quote'),
                        ),
                        DropdownMenuItem(
                          value: 'quantity_booking',
                          child: Text('Quantity Booking'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          orderModel = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 18),

                    sectionTitle('Schedule'),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => pickDate(true),
                            child: Text('Start: ${formatDate(startDate)}'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => pickDate(false),
                            child: Text('End: ${formatDate(endDate)}'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: shiftTimingController,
                      decoration: const InputDecoration(
                        labelText: 'Shift Timing',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: durationController,
                      decoration: const InputDecoration(labelText: 'Duration'),
                    ),
                    const SizedBox(height: 18),

                    sectionTitle('Location'),
                    DropdownButtonFormField<String>(
                      initialValue: workMode,
                      decoration: const InputDecoration(
                        labelText: 'On-site / Off-site',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'on_site',
                          child: Text('On-site'),
                        ),
                        DropdownMenuItem(
                          value: 'off_site',
                          child: Text('Off-site'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          workMode = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: locationController,
                      decoration: const InputDecoration(
                        labelText: 'Address / Location *',
                      ),
                    ),
                    const SizedBox(height: 18),

                    sectionTitle('Budget'),
                    DropdownButtonFormField<String>(
                      initialValue: budgetType,
                      decoration: const InputDecoration(
                        labelText: 'Budget Type',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'hourly',
                          child: Text('Hourly'),
                        ),
                        DropdownMenuItem(value: 'daily', child: Text('Daily')),
                        DropdownMenuItem(value: 'fixed', child: Text('Fixed')),
                        DropdownMenuItem(
                          value: 'quote_based',
                          child: Text('Quote-based'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          budgetType = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: budgetAmountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Budget Amount',
                      ),
                    ),
                    const SizedBox(height: 18),

                    sectionTitle('Provider Preferences'),
                    DropdownButtonFormField<String>(
                      initialValue: providerPreference,
                      decoration: const InputDecoration(
                        labelText: 'Provider Type Preferred',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'individual',
                          child: Text('Individual'),
                        ),
                        DropdownMenuItem(
                          value: 'team',
                          child: Text('Team / Crew'),
                        ),
                        DropdownMenuItem(
                          value: 'company',
                          child: Text('Company Provider'),
                        ),
                        DropdownMenuItem(value: 'any', child: Text('Any')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          providerPreference = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: toolsController,
                      decoration: const InputDecoration(
                        labelText: 'Tools/Equipment Required',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: transportController,
                      decoration: const InputDecoration(
                        labelText: 'Transport/Vehicle Requirement',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: notesController,
                      maxLines: 4,
                      decoration: const InputDecoration(labelText: 'Notes'),
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Partial fulfillment acceptable'),
                      value: partialFulfillment,
                      onChanged: (value) {
                        setState(() {
                          partialFulfillment = value;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isSubmitting ? null : submitRequest,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: isSubmitting
                            ? const CircularProgressIndicator()
                            : const Text('Create Request'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
