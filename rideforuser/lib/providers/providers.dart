import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ride_for_u_user/providers/car_category_provider.dart';

class AppProviders extends StatelessWidget {
  final Widget child;

  const AppProviders({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CarCategoryProvider()),
        // Add other providers here as needed
      ],
      child: child,
    );
  }
}
