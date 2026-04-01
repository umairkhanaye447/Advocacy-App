import 'package:advocacy/constants/Styles.dart';
import 'package:advocacy/view/MainScreens/HomeScreen/Drawer/Drawer.dart';
import 'package:advocacy/view/MainScreens/HomeScreen/GovernmentServices/GovernmentServicesScreen.dart';
import 'package:advocacy/data/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final ApiService _apiService = ApiService();
  final RxBool _isVerified = false.obs;
  final RxString _userRole = ''.obs;
  final RxBool _isLoading = true.obs;
  final RxString _userName = ''.obs;
  final RxList<Map<String, dynamic>> _categories = <Map<String, dynamic>>[].obs;
  final RxBool _isCategoryLoading = true.obs;
  final RxString _categoryError = ''.obs;

  final List<Map<String, String>> _slides = [
    {
      'title_en':
          'Introduces New Reforms to\nEnhance Legal Services for\nExpats and Businesses',
      'title_ar':
          'تقدم إصلاحات جديدة\nلتحسين الخدمات القانونية\nللوافدين والشركات',
      'image': 'assets/home_image.jpg',
    },
    {
      'title_en':
          'Streamlined Legal Processes\nfor Faster Resolution\nand Better Outcomes',
      'title_ar': 'عمليات قانونية مبسطة\nلحل أسرع\nونتائج أفضل',
      'image': 'assets/home_image.jpg',
    },
    {
      'title_en':
          'Expert Legal Support\nAvailable 24/7\nfor Your Peace of Mind',
      'title_ar': 'دعم قانوني من الخبراء\nمتاح على مدار الساعة\nلراحة بالك',
      'image': 'assets/home_image.jpg',
    },
  ];

  @override
  void initState() {
    super.initState();
    _fetchUserDetails();
    _fetchCategories();
  }

  Future<void> _fetchUserDetails() async {
    try {
      _isLoading.value = true;
      final userData = await _apiService.getUserDetails();
      _isVerified.value = userData['isVerified'] ?? false;
      _userRole.value = userData['role'] ?? '';
      _userName.value = userData['email'] ?? 'User'.tr;
    } catch (e) {
      debugPrint('Error fetching user details: $e');
      Get.snackbar(
        'Error'.tr,
        'Failed to fetch user details'.tr,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _fetchCategories() async {
    try {
      _isCategoryLoading.value = true;
      _categoryError.value = '';
      final cats = await _apiService.getCategories();
      _categories.value = cats;
    } catch (e) {
      _categoryError.value = e.toString();
    } finally {
      _isCategoryLoading.value = false;
    }
  }

  void _handleServiceBooking() {
    Get.to(() => const GovernmentServicesScreen());
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.background,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Colors.grey[200],
            child: Obx(
              () => Text(
                _userName.value.isNotEmpty
                    ? _userName.value[0].toUpperCase()
                    : 'U',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
        title: Obx(
          () => Text(
            '${'welcome'.tr},\n${_userName.value}',
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyLarge?.color,
              fontSize: 16,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications, color: Colors.yellow[700]),
            onPressed: () {},
          ),
          IconButton(
            icon: Icon(Icons.menu, color: Theme.of(context).iconTheme.color),
            onPressed: () {
              Get.to(() => DrawerScreen());
            },
          ),
        ],
      ),
      body: Obx(() {
        if (_isLoading.value) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                colorConstants.buttonColor,
              ),
            ),
          );
        }

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'search_here'.tr,
                    prefixIcon: Icon(
                      Icons.search,
                      color: Theme.of(context).iconTheme.color,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor:
                        Theme.of(context).inputDecorationTheme.fillColor ??
                        Colors.grey[200],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Text(
                      'verification_status'.tr,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: _isVerified.value ? Colors.green : Colors.red,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        _isVerified.value ? 'verified'.tr : 'unverified'.tr,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 200,
                  child: Stack(
                    children: [
                      PageView.builder(
                        controller: _pageController,
                        onPageChanged: (int page) {
                          setState(() {
                            _currentPage = page;
                          });
                        },
                        itemCount: _slides.length,
                        itemBuilder: (context, index) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              image: DecorationImage(
                                image: AssetImage(_slides[index]['image']!),
                                fit: BoxFit.cover,
                              ),
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withOpacity(0.7),
                                  ],
                                ),
                              ),
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    Get.locale?.languageCode == 'ar'
                                        ? _slides[index]['title_ar']!
                                        : _slides[index]['title_en']!,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      Positioned(
                        bottom: 10,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            _slides.length,
                            (index) => Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    _currentPage == index
                                        ? colorConstants.buttonColor
                                        : Colors.grey[300],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Our Services',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                const SizedBox(height: 10),
                Obx(() {
                  if (_isCategoryLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (_categoryError.value.isNotEmpty) {
                    return Center(
                      child: Text(
                        _categoryError.value,
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }
                  if (_categories.isEmpty) {
                    return Center(
                      child: Text(
                        'No categories found',
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                      ),
                    );
                  }
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent:
                          MediaQuery.of(context).size.width /
                          2, // Half screen width
                      childAspectRatio: 0.8, // Slightly wider than tall
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
                      return GestureDetector(
                        onTap: () {
                          // Pass id and name to next screen
                          Get.to(
                            () => GovernmentServicesScreen(),
                            arguments: {
                              'categoryId': cat['id'],
                              'categoryName': cat['name'],
                            },
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.background,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.category,
                                size: 40,
                                color: colorConstants.buttonColor,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                cat['name'] ?? '',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color:
                                      Theme.of(
                                        context,
                                      ).textTheme.bodyLarge?.color,
                                ),
                              ),
                              if (cat['description'] != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Text(
                                    cat['description'],
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color:
                                          Theme.of(
                                            context,
                                          ).textTheme.bodyMedium?.color,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    color: colorConstants.buttonColor,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Image.asset(
                          'assets/headphone.png',
                          height: 40,
                          width: 40,
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            Get.locale?.languageCode == 'ar'
                                ? 'دعم فوري! احصل على دعم فوري من خبرائنا لمساعدتك بسرعة وموثوقية!'
                                : 'Instant Support! Get real-time support from our experts for fast and reliable assistance!',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            textStyle: const TextStyle(fontSize: 12),
                            minimumSize: const Size(5, 5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: Text('chat'.tr),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
