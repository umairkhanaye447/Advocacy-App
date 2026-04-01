import 'package:advocacy/constants/Styles.dart';
import 'package:advocacy/view/MainScreens/HomeScreen/GovernmentServices/ServiceDetailsScreen.dart';
import 'package:advocacy/data/services/api_service.dart';
import 'package:advocacy/data/models/service_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class GovernmentServicesScreen extends StatefulWidget {
  const GovernmentServicesScreen({super.key});

  @override
  State<GovernmentServicesScreen> createState() =>
      _GovernmentServicesScreenState();
}

class _GovernmentServicesScreenState extends State<GovernmentServicesScreen>
    with SingleTickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  final RxList<Map<String, dynamic>> _subCategories =
      <Map<String, dynamic>>[].obs;
  final RxInt _selectedTab = 0.obs;
  final RxList<ServiceModel> _services = <ServiceModel>[].obs;
  final RxList<ServiceModel> _filteredServices = <ServiceModel>[].obs;
  final RxBool _isLoading = true.obs;
  final RxBool _isSubCatLoading = true.obs;
  final RxString _error = ''.obs;
  final RxString _subCatError = ''.obs;
  final RxString _searchQuery = ''.obs;
  final RxBool _isSearching = false.obs;
  int? _categoryId;
  String? _categoryName;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments as Map<String, dynamic>?;
    _categoryId = args?['categoryId'];
    _categoryName = args?['categoryName'];
    if (_categoryId != null) {
      _fetchSubCategories(_categoryId!);
    } else {
      _subCatError.value = 'No category selected.';
    }
  }

  Future<void> _fetchSubCategories(int categoryId) async {
    try {
      _isSubCatLoading.value = true;
      _subCatError.value = '';
      final subCats = await _apiService.getSubCategories(categoryId);
      _subCategories.value = subCats;
      if (subCats.isNotEmpty) {
        _selectedTab.value = 0;
        _fetchServices(subCats[0]['id']);
      }
    } catch (e) {
      _subCatError.value = e.toString();
    } finally {
      _isSubCatLoading.value = false;
    }
  }

  Future<void> _fetchServices(int subCategoryId) async {
    try {
      _isLoading.value = true;
      _error.value = '';
      final response = await _apiService.getGovernmentServices(subCategoryId);
      if (response['status'] == 'success') {
        final List<dynamic> servicesData = response['data'] ?? [];
        _services.clear();
        for (var serviceData in servicesData) {
          try {
            final service = ServiceModel.fromJson(serviceData);
            _services.add(service);
          } catch (e) {
            debugPrint('Error parsing service data: $e');
            continue;
          }
        }
      } else {
        _error.value = response['message'] ?? 'Failed to fetch services';
      }
    } catch (e) {
      debugPrint('Error in _fetchServices: $e');
      _error.value = 'Failed to fetch services. Please try again.';
    } finally {
      _isLoading.value = false;
    }
  }

  void _handleSearch(String query) {
    if (query.isEmpty) {
      _isSearching.value = false;
      _filteredServices.clear();
      return;
    }

    _isSearching.value = true;
    final currentServices = _services;

    _filteredServices.value =
        currentServices.where((service) {
          final name = service.serviceName.toLowerCase();
          final searchLower = query.toLowerCase();
          return name.contains(searchLower);
        }).toList();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header and search area
            Container(
              height: 150,
              color: colorConstants.buttonColor,
              child: Stack(
                children: [
                  Positioned(
                    top: 30,
                    left: 0,
                    right: 0,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.arrow_back_ios,
                              color: Colors.grey,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                          const Expanded(
                            child: Text(
                              'Government Services',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    left: 16,
                    right: 16,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: TextField(
                        onChanged: _handleSearch,
                        decoration: const InputDecoration(
                          hintText: 'Search Here',
                          suffixIcon: Icon(Icons.search, color: Colors.grey),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.all(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Obx(() {
                if (_isSubCatLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (_subCatError.value.isNotEmpty) {
                  return Center(
                    child: Text(
                      _subCatError.value,
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }
                if (_subCategories.isEmpty) {
                  return Center(
                    child: Text(
                      'No subcategories found',
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                  );
                }
                return DefaultTabController(
                  length: _subCategories.length,
                  child: Column(
                    children: [
                      Obx(
                        () => TabBar(
                          isScrollable: true,
                          indicator: const UnderlineTabIndicator(
                            borderSide: BorderSide(
                              width: 3.0,
                              color: colorConstants.buttonColor,
                            ),
                          ),
                          labelColor: Colors.black,
                          unselectedLabelColor: Colors.grey,
                          onTap: (index) {
                            _selectedTab.value = index;
                            _fetchServices(_subCategories[index]['id']);
                          },
                          tabs:
                              _subCategories
                                  .map(
                                    (subCat) => Tab(text: subCat['name'] ?? ''),
                                  )
                                  .toList(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(child: Obx(() => _buildServiceList(_services))),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_filteredServices.isEmpty) {
      return const Center(
        child: Text('No services found matching your search'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _filteredServices.length,
      itemBuilder: (context, index) {
        final service = _filteredServices[index];
        return ServiceTile(
          service: service,
          onTap: () => _navigateToServiceDetails(service),
        );
      },
    );
  }

  Widget _buildTabContent() {
    if (_isLoading.value) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(colorConstants.buttonColor),
        ),
      );
    }

    if (_error.value.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _error.value,
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                _fetchServices(_categoryId!);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colorConstants.buttonColor,
                foregroundColor: Colors.black,
              ),
              child: Text('retry'.tr),
            ),
          ],
        ),
      );
    }

    return _buildServiceList(_services);
  }

  Widget _buildServiceList(RxList<ServiceModel> services) {
    if (services.isEmpty) {
      return const Center(
        child: Text(
          'No services available',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: services.length,
      itemBuilder: (context, index) {
        final service = services[index];
        return ServiceTile(
          service: service,
          onTap: () => _navigateToServiceDetails(service),
        );
      },
    );
  }

  void _navigateToServiceDetails(ServiceModel service) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ServiceDetailsScreen(service: service),
      ),
    );
  }
}

class ServiceTile extends StatelessWidget {
  final ServiceModel service;
  final VoidCallback onTap;

  const ServiceTile({super.key, required this.service, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.0),
          side: const BorderSide(
            color: Color.fromARGB(255, 199, 199, 199),
            width: 1.0,
          ),
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Image.asset('assets/services_logo.png', height: 50, width: 50),
              const SizedBox(width: 16),
              // Service details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.serviceName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (service.servicePoints.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        service.servicePoints.first,
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              // Price
              if (service.price.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorConstants.buttonColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'BD ${service.price}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
