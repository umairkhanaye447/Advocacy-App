import 'package:advocacy/constants/Styles.dart';
import 'package:flutter/material.dart';

class ServiceItem {
  final String id;
  final String name;
  final String? description;

  const ServiceItem({required this.id, required this.name, this.description});
}

class ServicesScreen extends StatelessWidget {
  final String ministryName;
  final String ministryDescription;
  final List<ServiceItem> services;
  final VoidCallback onBookService;

  const ServicesScreen({
    super.key,
    required this.ministryName,
    required this.ministryDescription,
    required this.services,
    required this.onBookService,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          colorConstants
              .buttonColor, // Keep yellow for brand, or use Theme.of(context).colorScheme.primary if you want theme-aware
      body: Column(
        children: [
          Container(
            height: 150,
            padding: const EdgeInsets.only(top: 10, left: 10),
            child: Center(
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      Icons.arrow_back_ios,
                      color: Theme.of(context).iconTheme.color,
                    ),
                  ), // Ministry icon
                  const SizedBox(width: 16),
                  Text(
                    ministryName,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // White content container with rounded top corners
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.background,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Services title
                    Center(
                      child: Text(
                        'Our Services',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: Text(
                        ministryDescription,
                        style: TextStyle(
                          fontSize: 15,
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Services list
                    ...services.map(
                      (service) => _buildServiceItem(context, service),
                    ),

                    const SizedBox(height: 32),

                    // Book Service button
                    Center(
                      child: ElevatedButton(
                        onPressed: onBookService,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.yellow[700],
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: Text(
                          'Book Service',
                          style: TextStyle(
                            fontSize: 18,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceItem(BuildContext context, ServiceItem service) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle, color: Colors.green, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                if (service.description != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    service.description!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Example usage
class ExampleUsage extends StatelessWidget {
  const ExampleUsage({super.key});

  @override
  Widget build(BuildContext context) {
    return ServicesScreen(
      ministryName: 'Ministry of Interior',
      ministryDescription:
          '"Protecting communities, upholding security. Ministry of Interior stands at the heart of national safety."',
      services: [
        ServiceItem(
          id: '1',
          name: 'Visa services',
          description: '(e.g. Golden Residency, business visas)',
        ),
        ServiceItem(
          id: '2',
          name: 'Traffic services',
          description: '(e.g. vehicle registration, licenses)',
        ),
        ServiceItem(
          id: '3',
          name: 'Civil Defense',
          description: '(e.g. fire safety certificates)',
        ),
        ServiceItem(id: '4', name: 'Community Police programs'),
      ],
      onBookService: () {
        // Handle book service action
        print('Service booking initiated');
      },
    );
  }
}
