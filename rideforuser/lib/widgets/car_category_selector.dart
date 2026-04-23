import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:ride_for_u_user/models/car_category_model.dart';
import 'package:ride_for_u_user/providers/car_category_provider.dart';

class CarCategorySelector extends StatelessWidget {
  final Function(CarCategory)? onCategorySelected;
  final bool showEstimate;

  const CarCategorySelector({
    Key? key,
    this.onCategorySelected,
    this.showEstimate = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<CarCategoryProvider>(
      builder: (context, provider, _) {
        // 🔍 DEBUG CONFIRMATION
        debugPrint('UI ▶ isLoading: ${provider.isLoading}');
        debugPrint('UI ▶ categories count: ${provider.categories.length}');

        /// 1️⃣ LOADING
        if (provider.isLoading && provider.categories.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }

        /// 2️⃣ ERROR
        if (provider.error.isNotEmpty) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '❌ ${provider.error}',
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
          );
        }

        /// 3️⃣ EMPTY
        if (provider.categories.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'No car categories available',
              textAlign: TextAlign.center,
            ),
          );
        }

        /// 4️⃣ SUCCESS
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Select Vehicle Type',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),

            SizedBox(
              height: 140,
              child: ListView.builder(
                key: ValueKey(provider.categories.length),
                scrollDirection: Axis.horizontal,
                itemCount: provider.categories.length,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemBuilder: (context, index) {
                  final category = provider.categories[index];
                  final isSelected =
                      provider.selectedCategory?.id == category.id;

                  return GestureDetector(
                    onTap: () {
                      try {
                        provider.selectCategory(category);

                        debugPrint(
                          'UI ✅ Car clicked → '
                              'ID=${category.id}, NAME=${category.name}',
                        );

                        if (onCategorySelected != null) {
                          onCategorySelected!(category);
                        }
                      } catch (e, s) {
                        debugPrint('UI ❌ Car tap error: $e');
                        debugPrintStack(stackTrace: s);

                        // 🔔 TOAST / SNACKBAR
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.red,
                            content: Text(
                              'Car select error:\n$e',
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        );
                      }
                    },
                    child: Container(
                      width: 120,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Theme.of(context)
                            .primaryColor
                            .withOpacity(0.1)
                            : Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? Theme.of(context).primaryColor
                              : Colors.grey[300]!,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 60,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.directions_car,
                              size: 30,
                            ),
                          ),
                          const SizedBox(height: 8),

                          Text(
                            category.displayName,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? Theme.of(context).primaryColor
                                  : Colors.black87,
                            ),
                          ),

                          /// Fare (optional)
                          if (showEstimate &&
                              provider.fareEstimate != null &&
                              isSelected)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '₹${provider.fareEstimate!['estimated_fare'] ?? 'N/A'}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            /// Fare loading
            if (provider.isEstimatingFare)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Center(child: CircularProgressIndicator()),
              ),

            /// Fare error
            if (provider.fareEstimateError.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  provider.fareEstimateError,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        );
      },
    );
  }
}
