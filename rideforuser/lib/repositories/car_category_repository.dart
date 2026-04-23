import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:ride_for_u_user/models/car_category_model.dart';
import 'package:ride_for_u_user/functions/functions.dart';

class CarCategoryRepository {
  final String baseUrl = 'https://rideforu.in/admin/public';

  // ============================================================
  // ✅ GET VEHICLE TYPES BY LOCATION
  // ============================================================
  Future<List<CarCategory>> getCarCategories({
    required double lat,
    required double lng,
  }) async {
    final url = '$baseUrl/api/v1/types/by-location/$lat/$lng';

    debugPrint('================ REPOSITORY =================');
    debugPrint('API HIT ▶ $url');
    debugPrint('TOKEN ▶ ${userDetails['token']}');
    debugPrint('============================================');

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          if (userDetails['token'] != null)
            'Authorization': 'Bearer ${userDetails['token']}',
        },
      );

      debugPrint('STATUS ▶ ${response.statusCode}');
      debugPrint('RAW RESPONSE ▶ ${response.body}');

      // ❌ HTTP ERROR
      if (response.statusCode != 200) {
        throw Exception(
          'HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
      }

      final Map<String, dynamic> jsonData =
      json.decode(response.body) as Map<String, dynamic>;

      // 🔥 REQUIRED PRINT (AS YOU ASKED)
      print('API DATA => ${jsonData['data']}');

      // ❌ BACKEND STRUCTURE ERROR
      if (!jsonData.containsKey('data') || jsonData['data'] == null) {
        throw Exception('Invalid API response: data key missing');
      }

      final List list = jsonData['data'];

      debugPrint('VEHICLE TYPES COUNT ▶ ${list.length}');

      final categories = list
          .map<CarCategory>(
            (e) => CarCategory.fromJson(e as Map<String, dynamic>),
      )
          .toList();

      return categories;
    } catch (e, s) {
      debugPrint('❌ REPOSITORY ERROR (getCarCategories)');
      debugPrint(e.toString());
      debugPrintStack(stackTrace: s);

      rethrow; // 👈 provider ko real error mile
    }
  }

  // ============================================================
  // ✅ ESTIMATE FARE
  // ============================================================
  Future<Map<String, dynamic>> getEstimatedFare({
    required double pickupLat,
    required double pickupLng,
    required double dropLat,
    required double dropLng,
    required String carCategoryId,
  }) async {
    final url = '$baseUrl/api/user/estimate-fare';

    debugPrint('================ FARE API =================');
    debugPrint('URL ▶ $url');
    debugPrint('CATEGORY ▶ $carCategoryId');
    debugPrint('==========================================');

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          if (userDetails['token'] != null)
            'Authorization': 'Bearer ${userDetails['token']}',
        },
        body: json.encode({
          'pickup_lat': pickupLat,
          'pickup_lng': pickupLng,
          'drop_lat': dropLat,
          'drop_lng': dropLng,
          'car_category_id': carCategoryId,
        }),
      );

      debugPrint('FARE STATUS ▶ ${response.statusCode}');
      debugPrint('FARE RAW ▶ ${response.body}');

      if (response.statusCode != 200) {
        throw Exception(
          'Fare API failed (${response.statusCode})',
        );
      }

      final Map<String, dynamic> jsonData =
      json.decode(response.body) as Map<String, dynamic>;

      if (!jsonData.containsKey('data') || jsonData['data'] == null) {
        throw Exception('Fare data missing in response');
      }

      return jsonData['data'];
    } catch (e, s) {
      debugPrint('❌ REPOSITORY ERROR (getEstimatedFare)');
      debugPrint(e.toString());
      debugPrintStack(stackTrace: s);
      rethrow;
    }
  }
}
