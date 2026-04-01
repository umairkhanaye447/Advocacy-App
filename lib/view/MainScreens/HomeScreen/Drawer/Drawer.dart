import 'package:advocacy/constants/Styles.dart';
import 'package:advocacy/controllers/language_controller.dart';
import 'package:advocacy/controllers/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DrawerScreen extends StatefulWidget {
  const DrawerScreen({super.key});

  @override
  State<DrawerScreen> createState() => _DrawerScreenState();
}

class _DrawerScreenState extends State<DrawerScreen> {
  final LanguageController _languageController = Get.put(LanguageController());
  final ThemeController _themeController = Get.find<ThemeController>();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Padding(
        padding: const EdgeInsets.only(top: 30.0, left: 20, right: 20),
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            ListTile(
              leading: Icon(Icons.language, color: colorConstants.buttonColor),
              title: Row(
                children: [
                  Text('language'.tr),
                  SizedBox(width: 20),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        _buildLanguageOption(
                          'English',
                          'en',
                          _languageController,
                        ),
                        SizedBox(width: 10),
                        _buildLanguageOption(
                          'العربية',
                          'ar',
                          _languageController,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              onTap: () {
                // Handle language selection
              },
            ),
            Obx(
              () => SwitchListTile(
                secondary: Icon(
                  _themeController.themeMode.value == ThemeMode.dark
                      ? Icons.dark_mode
                      : Icons.light_mode,
                  color: colorConstants.buttonColor,
                ),
                title: Text('Dark Mode'),
                value: _themeController.themeMode.value == ThemeMode.dark,
                onChanged: (val) {
                  _themeController.toggleTheme();
                },
              ),
            ),
            ListTile(
              leading: Icon(Icons.home, color: colorConstants.buttonColor),
              title: Text('home'.tr),
              trailing: Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Icon(
                Icons.monetization_on,
                color: colorConstants.buttonColor,
              ),
              title: Text('my_subscription'.tr),
              trailing: Icon(Icons.arrow_forward_ios),
              onTap: () {
                // Handle subscription navigation
              },
            ),
            ListTile(
              leading: Icon(Icons.gavel, color: colorConstants.buttonColor),
              title: Text('services'.tr),
              trailing: Icon(Icons.arrow_forward_ios),
              onTap: () {
                // Handle services navigation
              },
            ),
            ListTile(
              leading: Icon(Icons.person, color: colorConstants.buttonColor),
              title: Text('profile'.tr),
              trailing: Icon(Icons.arrow_forward_ios),
              onTap: () {
                // Handle profile navigation
              },
            ),
            ListTile(
              leading: Icon(Icons.file_copy, color: colorConstants.buttonColor),
              title: Text('legal_documents'.tr),
              trailing: Icon(Icons.arrow_forward_ios),
              onTap: () {
                // Handle legal documents navigation
              },
            ),
            ListTile(
              leading: Icon(Icons.report, color: colorConstants.buttonColor),
              title: Text('reports'.tr),
              trailing: Icon(Icons.arrow_forward_ios),
              onTap: () {
                // Handle reports navigation
              },
            ),
            ListTile(
              leading: Icon(
                Icons.notifications,
                color: colorConstants.buttonColor,
              ),
              title: Text('notification'.tr),
              trailing: Icon(Icons.arrow_forward_ios),
              onTap: () {
                // Handle notification navigation
              },
            ),
            ListTile(
              leading: Icon(Icons.group_add, color: colorConstants.buttonColor),
              title: Text('invite_friends'.tr),
              trailing: Icon(Icons.arrow_forward_ios),
              onTap: () {
                // Handle invite friends navigation
              },
            ),
            ListTile(
              leading: Icon(Icons.settings, color: colorConstants.buttonColor),
              title: Text('settings'.tr),
              trailing: Icon(Icons.arrow_forward_ios),
              onTap: () {
                // Handle settings navigation
              },
            ),
            ListTile(
              leading: Icon(Icons.logout, color: colorConstants.buttonColor),
              title: Text('logout'.tr),
              trailing: Icon(Icons.arrow_forward_ios),
              onTap: () {
                // Handle logout action
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(
    String language,
    String languageCode,
    LanguageController controller,
  ) {
    final isSelected = controller.currentLanguage.value == languageCode;
    return GestureDetector(
      onTap: () => controller.changeLanguage(languageCode),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          language,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.grey[800],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
