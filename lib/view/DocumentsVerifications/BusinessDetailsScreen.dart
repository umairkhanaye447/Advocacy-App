import 'package:advocacy/constants/Styles.dart';
import 'package:advocacy/view/DocumentsVerifications/DocumentUploadScreen.dart';
import 'package:advocacy/data/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BusinessDetailsScreen extends StatefulWidget {
  const BusinessDetailsScreen({super.key});

  @override
  State<BusinessDetailsScreen> createState() => _BusinessDetailsScreenState();
}

class _BusinessDetailsScreenState extends State<BusinessDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyNameController = TextEditingController();
  final _companyActivityController = TextEditingController();
  final _companyAddressController = TextEditingController();
  final _sharesController = TextEditingController();
  final _directorsController = TextEditingController();
  final _employeesController = TextEditingController();
  String? _bankName;
  final ApiService _apiService = ApiService();
  bool _isLoading = false;

  Future<void> _submitBusinessDetails() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        // TODO: Implement API call for business details
        Get.to(
          () => DocumentUploadScreen(
            isBahrainResident: Get.arguments['isBahrainResident'] ?? false,
          ),
        );
      } catch (e) {
        debugPrint('Error submitting business details: $e');
        Get.snackbar(
          'Error',
          'Failed to submit business details. Please try again.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Business Registration',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                const Text(
                  'Business Details',
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Please provide the details of your business.',
                  style: TextStyle(
                    fontSize: 13,
                    color: colorConstants.textColor,
                    fontFamily: 'SP Pro',
                  ),
                ),
                const SizedBox(height: 30),

                // Company Name Field
                _buildTextField(
                  label: 'Company Name',
                  controller: _companyNameController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter company name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Company Activity Field
                _buildTextField(
                  label: 'Company Activity',
                  controller: _companyActivityController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter company activity';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Company Address Field
                _buildTextField(
                  label: 'Company Address',
                  controller: _companyAddressController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter company address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Shares per Partner Field
                _buildTextField(
                  label: 'Shares per Partner',
                  controller: _sharesController,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter shares per partner';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Number of Directors Field
                _buildTextField(
                  label: 'Number of Directors',
                  controller: _directorsController,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter number of directors';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Number of Junior Employees Field
                _buildTextField(
                  label: 'Number of Junior Employees',
                  controller: _employeesController,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter number of junior employees';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Bank Name Dropdown
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Text(
                        'Connected Bank',
                        style: TextStyle(
                          fontSize: 15,
                          color: colorConstants.textColor,
                          fontFamily: 'SP Pro',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        label: Text('Select Bank'),
                        labelStyle: TextStyle(
                          fontSize: 15,
                          fontStyle: FontStyle.italic,
                          color: Colors.grey,
                          fontFamily: 'SP Pro',
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      value: _bankName,
                      items:
                          <String>[
                            'Bank of Bahrain and Kuwait',
                            'National Bank of Bahrain',
                            'Ahli United Bank',
                            'Standard Chartered',
                            'Other',
                          ].map<DropdownMenuItem<String>>((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _bankName = newValue;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select a bank';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorConstants.buttonColor,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                    onPressed: _isLoading ? null : _submitBusinessDetails,
                    child:
                        _isLoading
                            ? const CircularProgressIndicator()
                            : const Text(
                              'Next',
                              style: TextStyle(
                                color: colorConstants.textColor,
                                fontWeight: FontWeight.w700,
                              ),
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

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              color: colorConstants.textColor,
              fontFamily: 'SP Pro',
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            labelText: label,
            labelStyle: const TextStyle(
              fontSize: 15,
              fontStyle: FontStyle.italic,
              color: Colors.grey,
              fontFamily: 'SP Pro',
            ),
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(20)),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _companyActivityController.dispose();
    _companyAddressController.dispose();
    _sharesController.dispose();
    _directorsController.dispose();
    _employeesController.dispose();
    super.dispose();
  }
}
