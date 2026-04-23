import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ride_for_u_user/providers/car_category_provider.dart';
import 'package:ride_for_u_user/widgets/car_category_selector.dart';

class CarCategoryTestPage extends StatefulWidget {
  const CarCategoryTestPage({Key? key}) : super(key: key);

  @override
  State<CarCategoryTestPage> createState() => _CarCategoryTestPageState();
}

class _CarCategoryTestPageState extends State<CarCategoryTestPage> {

  /// 🔹 Demo location (Bangalore)
  /// Later replace with real pickup location / GPS
  final double demoLat = 12.9716;
  final double demoLng = 77.5946;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CarCategoryProvider>().loadCarCategories(
        lat: demoLat,
        lng: demoLng,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Vehicle Type'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              'Choose your ride',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            /// 🔹 VEHICLE TYPE SELECTOR
            const CarCategorySelector(showEstimate: true),

            const SizedBox(height: 24),

            /// 🔹 SELECTED CATEGORY DETAILS
            Consumer<CarCategoryProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.error.isNotEmpty) {
                  return Center(
                    child: Text(
                      provider.error,
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }

                if (provider.selectedCategory == null) {
                  return const Center(child: Text('No category selected'));
                }

                final category = provider.selectedCategory!;

                return Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selected: ${category.displayName}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('Base Fare: ₹${category.baseFare}'),
                        Text('Price per km: ₹${category.pricePerKm}'),
                        Text('Price per minute: ₹${category.pricePerMinute}'),
                        Text('Capacity: ${category.capacity} people'),
                        const SizedBox(height: 8),
                        Text(
                          category.description,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            /// 🔹 TEST FARE ESTIMATE
            Consumer<CarCategoryProvider>(
              builder: (context, provider, _) {
                return ElevatedButton(
                  onPressed: provider.selectedCategory == null
                      ? null
                      : () async {
                    await provider.getFareEstimate(
                      pickupLat: demoLat,
                      pickupLng: demoLng,
                      dropLat: 12.9352,
                      dropLng: 77.6245,
                      carCategoryId: provider.selectedCategory!.id,
                    );
                  },
                  child: const Text('Get Fare Estimate'),
                );
              },
            ),

            const SizedBox(height: 16),

            /// 🔹 FARE RESULT
            Consumer<CarCategoryProvider>(
              builder: (context, provider, _) {
                if (provider.isEstimatingFare) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.fareEstimateError.isNotEmpty) {
                  return Text(
                    provider.fareEstimateError,
                    style: const TextStyle(color: Colors.red),
                  );
                }

                if (provider.fareEstimate != null) {
                  return Text(
                    'Estimated Fare: ₹${provider.fareEstimate!['estimated_fare']}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }
}
