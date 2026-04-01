import 'package:advocacy/constants/Styles.dart';
import 'package:advocacy/data/services/api_service.dart';
import 'package:advocacy/view/DocumentsVerifications/OwnerDetailsScreen.dart';
import 'package:advocacy/view/DocumentsVerifications/PersonalDetails.dart';
import 'package:advocacy/view/DocumentsVerifications/ResidenceCheckScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:advocacy/data/models/service_model.dart';

class ServiceDetailsScreen extends StatefulWidget {
  final ServiceModel service;

  const ServiceDetailsScreen({super.key, required this.service});

  @override
  State<ServiceDetailsScreen> createState() => _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends State<ServiceDetailsScreen> {
  final ApiService _apiService = ApiService();
  final RxBool _isVerified = false.obs;
  final RxString _userRole = ''.obs;
  final RxBool _isLoading = true.obs;
  final Rx<ServiceModel?> _serviceDetails = Rx<ServiceModel?>(null);

  @override
  void initState() {
    super.initState();
    _fetchUserDetails();
    _fetchServiceDetails();
  }

  Future<void> _fetchServiceDetails() async {
    try {
      final response = await _apiService.getServiceDetails(
        widget.service.id.toString(),
      );
      _serviceDetails.value = response;
    } catch (e) {
      debugPrint('Error fetching service details: $e');
      Get.snackbar(
        'Error',
        'Failed to fetch service details',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _fetchUserDetails() async {
    try {
      final userData = await _apiService.getUserDetails();
      _isVerified.value = userData['isVerified'] ?? false;
      _userRole.value = userData['role'] ?? '';
    } catch (e) {
      debugPrint('Error fetching user details: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  void _handleBooking() async {
    if (!_isVerified.value) {
      await Get.to(() => const ResidenceCheckScreen(role: 'personal'));
      await _fetchUserDetails();

      if (!_isVerified.value) {
        Get.snackbar(
          'Verification Required',
          'Please complete your verification process to book services.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
    }

    Get.snackbar(
      'Booking',
      'Service booking functionality will be implemented soon.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Widget _buildServiceItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle,
            color: colorConstants.buttonColor,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: Column(
        children: [
          Container(
            height: 150,
            color: colorConstants.buttonColor,
            padding: const EdgeInsets.only(top: 50, left: 16, right: 16),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back_ios,
                        color: Theme.of(context).iconTheme.color,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    Obx(
                      () => Text(
                        _serviceDetails.value?.serviceName ??
                            widget.service.serviceName,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // White Content Area with Transform instead of negative margin
          Expanded(
            child: Transform.translate(
              offset: const Offset(0, -30),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
                child: Container(
                  color: Theme.of(context).colorScheme.background,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(top: 40, bottom: 100),
                    child: Column(
                      children: [
                        // Logo
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colorConstants.buttonColor!,
                              width: 3,
                            ),
                            color: Theme.of(context).colorScheme.background,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Image.asset(
                              'assets/services_logo.png',
                              height: 80,
                              width: 80,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        Obx(
                          () => Text(
                            _serviceDetails.value?.serviceName ??
                                widget.service.serviceName,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color:
                                  Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        Obx(() {
                          final service =
                              _serviceDetails.value ?? widget.service;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              service.subCategory?.description ??
                                  'Professional service',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                color:
                                    Theme.of(
                                      context,
                                    ).textTheme.bodyMedium?.color,
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 30),

                        // Service Detail Card
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.background,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Service Details',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      Theme.of(
                                        context,
                                      ).textTheme.bodyLarge?.color,
                                ),
                              ),
                              const SizedBox(height: 15),

                              // Category and SubCategory
                              Obx(() {
                                final service = _serviceDetails.value;
                                if (service?.category != null ||
                                    service?.subCategory != null) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (service?.category != null)
                                        _buildServiceItem(
                                          'Category: ${service!.category!.name}',
                                        ),
                                      if (service?.subCategory != null)
                                        _buildServiceItem(
                                          'Sub Category: ${service!.subCategory!.name}',
                                        ),
                                      const SizedBox(height: 15),
                                    ],
                                  );
                                }
                                return const SizedBox.shrink();
                              }),

                              // Service Points
                              Obx(() {
                                final points =
                                    _serviceDetails.value?.servicePoints ??
                                    widget.service.servicePoints;
                                if (points.isNotEmpty) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Service Includes:',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      ...points.map(
                                        (point) => _buildServiceItem(point),
                                      ),
                                    ],
                                  );
                                }
                                return const SizedBox.shrink();
                              }),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),

                        // Price
                        Obx(() {
                          final price =
                              _serviceDetails.value?.price ??
                              widget.service.price;
                          if (price.isNotEmpty) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 30,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: colorConstants.buttonColor,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'BD $price',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black,
                                ),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      // Book Button
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
        child: Obx(
          () => ElevatedButton(
            onPressed: _isLoading.value ? null : _handleBooking,
            style: ElevatedButton.styleFrom(
              backgroundColor: colorConstants.buttonColor,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              elevation: 5,
              minimumSize: const Size(double.infinity, 50),
            ),
            child:
                _isLoading.value
                    ? const CircularProgressIndicator()
                    : Text(
                      _isVerified.value
                          ? 'Book Service'
                          : 'Complete Verification',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
          ),
        ),
      ),
    );
  }
}
