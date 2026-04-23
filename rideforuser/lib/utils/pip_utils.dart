import 'package:flutter/services.dart';

class PipUtils {
  static const MethodChannel _channel = MethodChannel('com.cits.rideforu/pip');

  static Future<bool> enterPictureInPictureMode() async {
    try {
      final bool result = await _channel.invokeMethod('enterPictureInPictureMode');
      return result;
    } on PlatformException catch (e) {
      print("Failed to enter PIP mode: '${e.message}'.");
      return false;
    }
  }

  static Future<bool> isInPictureInPictureMode() async {
    try {
      final bool result = await _channel.invokeMethod('isInPictureInPictureMode');
      return result;
    } on PlatformException catch (e) {
      print("Failed to check PIP mode: '${e.message}'.");
      return false;
    }
  }
}