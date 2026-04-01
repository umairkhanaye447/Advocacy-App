import 'package:advocacy/constants/Styles.dart';
import 'package:advocacy/view/DocumentsVerifications/DocumentUploadScreen.dart';
import 'package:advocacy/view/DocumentsVerifications/OwnerDetailsScreen.dart';
import 'package:advocacy/view/DocumentsVerifications/PersonalDetails.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ResidenceCheckScreen extends StatelessWidget {
  final String role;

  const ResidenceCheckScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(Icons.home, size: 100, color: colorConstants.buttonColor),
              SizedBox(height: 20),
              Text(
                'Your Residence',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text(
                'To proceed, please let us know if you\nare a resident of Bahrain or not.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: colorConstants.buttonColor,
                    padding: EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () async {
                    if (role.toLowerCase() == 'business') {
                      await Get.to(
                        () => const OwnerDetailsScreen(),
                        arguments: {'isBahrainResident': true},
                      );
                    } else {
                      await Get.to(
                        () => const PersonalDetailsScreen(),
                        arguments: {'isBahrainResident': true},
                      );
                    }
                  },
                  child: Text(
                    'Bahrain',
                    style: TextStyle(
                      fontSize: 18,
                      color: colorConstants.textColor,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorConstants.textColor,
                    padding: EdgeInsets.symmetric(vertical: 15),
                    side: BorderSide(color: colorConstants.textColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () async {
                    if (role.toLowerCase() == 'business') {
                      await Get.to(
                        () => const OwnerDetailsScreen(),
                        arguments: {'isBahrainResident': false},
                      );
                    } else {
                      await Get.to(
                        () => const PersonalDetailsScreen(),
                        arguments: {'isBahrainResident': false},
                      );
                    }
                  },
                  child: Text(
                    'Other',
                    style: TextStyle(
                      fontSize: 18,
                      color: colorConstants.textColor,
                    ),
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
