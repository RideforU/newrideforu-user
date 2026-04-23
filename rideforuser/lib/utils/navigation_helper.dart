import 'package:flutter/material.dart';
import 'package:ride_for_u_user/pages/test/car_category_test_page.dart';

class NavigationHelper {
  // Navigate to the car category test page
  static void navigateToCarCategoryTestPage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CarCategoryTestPage(),
      ),
    );
  }
}
