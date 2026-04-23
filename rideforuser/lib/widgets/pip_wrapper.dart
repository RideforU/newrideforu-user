import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ride_for_u_user/utils/pip_utils.dart';

class PipWrapper extends StatefulWidget {
  final Widget child;

  const PipWrapper({Key? key, required this.child}) : super(key: key);

  @override
  State<PipWrapper> createState() => _PipWrapperState();
}

class _PipWrapperState extends State<PipWrapper> with WidgetsBindingObserver {
  bool _isInPip = false;
  Timer? _pipCheckTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Start PIP check timer
    _pipCheckTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      bool inPip = await PipUtils.isInPictureInPictureMode();
      if (inPip != _isInPip && mounted) {
        setState(() {
          _isInPip = inPip;
        });
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // Optionally enter PIP mode when app is paused
      PipUtils.enterPictureInPictureMode();
    }
  }

  @override
  void dispose() {
    _pipCheckTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isInPip) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Image.asset(
            'assets/images/logo.png', // Use your app icon asset
            width: 100,
            height: 100,
          ),
        ),
      );
    }
    return widget.child;
  }
}