import 'package:flutter/material.dart';
import 'package:ride_for_u_user/functions/functions.dart';
import 'package:ride_for_u_user/functions/notifications.dart';
import 'package:ride_for_u_user/functions/notification_permission.dart';
import 'pages/loadingPage/loadingPage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:ride_for_u_user/providers/providers.dart';
import 'package:ride_for_u_user/widgets/pip_wrapper.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  await Firebase.initializeApp();
  checkInternetConnection();
  initMessaging();

  // Check if it's first launch and request notification permission
  final prefs = await SharedPreferences.getInstance();
  final isFirstLaunch = prefs.getBool('first_launch') ?? true;
  if (isFirstLaunch) {
    await prefs.setBool('first_launch', false);
    // Request notification permission on first launch
    await NotificationPermissionHandler.checkAndRequestNotificationPermission();
  }

  runApp(
    const AppProviders(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    platform = Theme.of(context).platform;
    return GestureDetector(
        onTap: () {
          //remove keyboard on touching anywhere on the screen.
          FocusScopeNode currentFocus = FocusScope.of(context);

          if (!currentFocus.hasPrimaryFocus) {
            currentFocus.unfocus();
            FocusManager.instance.primaryFocus?.unfocus();
          }
        },
        child: ValueListenableBuilder(
            valueListenable: valueNotifierHome.value,
            builder: (context, value, child) {
              return PipWrapper(
                child: MaterialApp(
                    debugShowCheckedModeBanner: false,
                    title: 'RideForU',
                    theme: ThemeData(),
                    home: const LoadingPage()),
              );
            }));
  }
}
