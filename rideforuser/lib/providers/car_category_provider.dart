import 'package:flutter/foundation.dart';
import 'package:ride_for_u_user/models/car_category_model.dart';
import 'package:ride_for_u_user/repositories/car_category_repository.dart';
import 'package:ride_for_u_user/functions/functions.dart';

class CarCategoryProvider with ChangeNotifier {
  final CarCategoryRepository _repository = CarCategoryRepository();

  // ===================== STATE =====================
  List<CarCategory> _categories = [];
  CarCategory? _selectedCategory;

  bool _isLoading = false;
  String _error = '';

  Map<String, dynamic>? _fareEstimate;
  bool _isEstimatingFare = false;
  String _fareEstimateError = '';

  // ===================== GETTERS =====================
  List<CarCategory> get categories => _categories;
  List<CarCategory> get carCategories => _categories; // backward compatibility
  CarCategory? get selectedCategory => _selectedCategory;

  bool get isLoading => _isLoading;
  String get error => _error;

  Map<String, dynamic>? get fareEstimate => _fareEstimate;
  bool get isEstimatingFare => _isEstimatingFare;
  String get fareEstimateError => _fareEstimateError;

  // ==================================================
  // ✅ LOAD VEHICLE TYPES (BY LOCATION)
  // ==================================================
  Future<void> loadCarCategories({
    required double lat,
    required double lng,
  }) async {
    debugPrint('==============================');
    debugPrint('PROVIDER → loadCarCategories()');
    debugPrint('LAT/LNG → $lat , $lng');

    // 🔥 MOST IMPORTANT DEBUG
    debugPrint('TOKEN FROM PROVIDER => ${userDetails['token']}');
    debugPrint('==============================');

    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      final result = await _repository.getCarCategories(
        lat: lat,
        lng: lng,
      );

      _categories = result;

      debugPrint(
          'PROVIDER → Categories loaded: ${_categories.length}');

      if (_categories.isNotEmpty) {
        _selectedCategory = _categories.first;
        debugPrint(
          'PROVIDER → Auto selected: '
              '${_selectedCategory!.id} | ${_selectedCategory!.name}',
        );
      } else {
        _error = 'No vehicle types available for this location';
      }
    } catch (e, s) {
      _error = e.toString();

      debugPrint('❌ PROVIDER ERROR');
      debugPrint(_error);
      debugPrintStack(stackTrace: s);

      /// 🔴 VERY IMPORTANT (UI ke liye)
      if (_error.contains('401')) {
        _error = 'Unauthorized (401) – Token invalid or expired';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ===================== SELECT CATEGORY =====================
  void selectCategory(CarCategory category) {
    _selectedCategory = category;

    debugPrint(
      'PROVIDER → Category selected: '
          '${category.id} | ${category.name}',
    );

    notifyListeners();
  }

  // ===================== FARE ESTIMATE =====================
  Future<void> getFareEstimate({
    required double pickupLat,
    required double pickupLng,
    required double dropLat,
    required double dropLng,
    required String carCategoryId,
  }) async {
    debugPrint('PROVIDER → getFareEstimate()');
    debugPrint('Category ID → $carCategoryId');

    // 🔥 TOKEN DEBUG AGAIN
    debugPrint('TOKEN (Fare) => ${userDetails['token']}');

    _isEstimatingFare = true;
    _fareEstimateError = '';
    notifyListeners();

    try {
      _fareEstimate = await _repository.getEstimatedFare(
        pickupLat: pickupLat,
        pickupLng: pickupLng,
        dropLat: dropLat,
        dropLng: dropLng,
        carCategoryId: carCategoryId,
      );

      debugPrint('PROVIDER → Fare response: $_fareEstimate');
    } catch (e) {
      _fareEstimateError = e.toString();
      debugPrint('❌ FARE ERROR → $_fareEstimateError');

      if (_fareEstimateError.contains('401')) {
        _fareEstimateError =
        'Unauthorized (401) – Please login again';
      }
    } finally {
      _isEstimatingFare = false;
      notifyListeners();
    }
  }

  // ===================== CLEAR FARE =====================
  void clearFareEstimate() {
    _fareEstimate = null;
    _fareEstimateError = '';
    notifyListeners();
  }

  // ===================== RESET =====================
  void reset() {
    _categories = [];
    _selectedCategory = null;
    _isLoading = false;
    _error = '';
    _fareEstimate = null;
    _isEstimatingFare = false;
    _fareEstimateError = '';
    notifyListeners();
  }
}
