import 'dart:convert';
import 'dart:math';
import 'package:url_launcher/url_launcher.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:ride_for_u_user/functions/notifications.dart';
import 'package:ride_for_u_user/pages/NavigatorPages/notification.dart';
import 'package:ride_for_u_user/pages/onTripPage/booking_confirmation.dart';
import 'package:ride_for_u_user/pages/onTripPage/drop_loc_select.dart';
import 'package:ride_for_u_user/pages/login/login.dart';
import 'package:ride_for_u_user/pages/noInternet/nointernet.dart';
import 'package:ride_for_u_user/translations/translation.dart';
import 'package:uuid/uuid.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ride_for_u_user/functions/functions.dart';
import 'package:ride_for_u_user/functions/geohash.dart';
import 'package:ride_for_u_user/pages/loadingPage/loading.dart';
import 'package:ride_for_u_user/styles/styles.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:async';
import 'package:location/location.dart';
import 'package:ride_for_u_user/widgets/widgets.dart';
import 'dart:ui' as ui;
import '../navDrawer/nav_drawer.dart';
import 'package:geolocator/geolocator.dart' as geolocs;
import 'package:permission_handler/permission_handler.dart' as perm;
import 'package:vector_math/vector_math.dart' as vector;
import 'package:http/http.dart' as http;

class Maps extends StatefulWidget {
  const Maps({Key? key}) : super(key: key);

  @override
  State<Maps> createState() => _MapsState();
}

dynamic serviceEnabled;
dynamic currentLocation;
LatLng center = const LatLng(41.4219057, -102.0840772);
String mapStyle = '';
List myMarkers = [];
Set<Marker> markers = {};
String dropAddressConfirmation = '';
List<AddressList> addressList = <AddressList>[];
dynamic favLat;
dynamic favLng;
String favSelectedAddress = '';
String favName = 'Home';
String favNameText = '';
bool requestCancelledByDriver = false;
bool cancelRequestByUser = false;
bool logout = false;
bool deleteAccount = false;

class _MapsState extends State<Maps> with WidgetsBindingObserver, TickerProviderStateMixin {
  List<String> bannerUrls = [];

  getBanner() async {
    try {
      var response = await http.get(
        Uri.parse('${url}api/v1/getBanner'),
        headers: {'Authorization': 'Bearer ${bearerToken[0].token}', 'Content-Type': 'application/json'},
      );
      var urls = jsonDecode(response.body)['user']['url'];
      bannerUrls = urls.map<String>((url) => "https://rideforu.net/rideforu/public/storage/uploads/system-admin/logo/$url").toList();
      setState(() {});
    } catch (e) {
      print(e);
    }
  }

  LatLng _centerLocation = const LatLng(41.4219057, -102.0840772);
  final _debouncer = Debouncer(milliseconds: 1000);

  dynamic animationController;
  dynamic _sessionToken;
  bool _loading = false;
  bool _pickaddress = false;
  bool _dropaddress = false;
  bool _dropLocationMap = false;
  bool _locationDenied = false;
  int gettingPerm = 0;
  Animation<double>? _animation;
  bool _isDarkTheme = false;

  Map<String, dynamic>? _selectedVehicleType;
  bool _isLoadingVehicleTypes = true;
  Map<String, dynamic>? _selectedCarType;

  Map<String, List<Map<String, dynamic>>> _groupedVehicleTypes = {};

  late PermissionStatus permission;
  Location location = Location();
  String state = '';
  dynamic _controller;
  Map myBearings = {};

  BitmapDescriptor? pinLocationIcon;
  BitmapDescriptor? pinLocationIcon2;
  BitmapDescriptor? pinLocationIcon3;
  dynamic userLocationIcon;
  bool favAddressAdd = false;
  bool contactus = false;
  final _mapMarkerSC = StreamController<List<Marker>>();

  StreamSink<List<Marker>> get _mapMarkerSink => _mapMarkerSC.sink;

  Stream<List<Marker>> get carMarkerStream => _mapMarkerSC.stream;

  // Vehicle types list
  final List<Map<String, dynamic>> _vehicleTypes = [];
  late final ValueNotifier<int> _valueNotifierHome;

  void _onMapCreated(GoogleMapController controller) {
    setState(() {
      _controller = controller;
      _controller?.setMapStyle(mapStyle);
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Initialize value notifier
    _valueNotifierHome = ValueNotifier<int>(0);

    // Listen to value notifier updates
    _valueNotifierHome.addListener(() {
      if (mounted) {
        setState(() {
          // This will trigger a rebuild when vehicle types are updated
        });
      }
    });

    _initializeData();
  }

  bool timerTest = false;
  int timerTime = 0;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_controller != null) {
        _controller?.setMapStyle(mapStyle);
      }
      if (locationAllowed == true) {
        if (positionStream == null || positionStream!.isPaused) {
          positionStreamData();
        }
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _controller = null;
    animationController?.dispose();

    super.dispose();
  }

  Future<void> _initializeData() async {
    try {
      setState(() {
        _loading = true;
        state = '1'; // Set initial loading state
      });

      await getBanner();
      await getCurrentLocation();
      await getLocalData();
      await _fetchVehicleTypes();

      // After successful initialization, set state to show the map
      if (mounted) {
        setState(() {
          state = '3'; // Set to show the map and vehicle selector
          _loading = false;
        });
      }
    } catch (e) {
      print('Error initializing map: $e');
      if (mounted) {
        setState(() {
          state = '2'; // Error state
          _loading = false;
        });
      }
    }
  }

  Future<void> getCurrentLocation() async {
    try {
      if (mounted) {
        setState(() {
          _loading = true;
        });
      }

      // Ensure location services are enabled
      bool isServiceEnabled = await geolocs.Geolocator.isLocationServiceEnabled();
      if (!isServiceEnabled) {
        // If using the Location package service toggle helps
        await location.requestService();
      }

      // Check and request permissions using Geolocator
      var permission = await geolocs.Geolocator.checkPermission();
      if (permission == geolocs.LocationPermission.denied) {
        permission = await geolocs.Geolocator.requestPermission();
      }
      if (permission == geolocs.LocationPermission.deniedForever || permission == geolocs.LocationPermission.denied) {
        if (mounted) {
          setState(() {
            state = '2';
          });
        }
        return;
      }

      // Try last known position first for faster, more reliable location
      final lastKnown = await geolocs.Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        if (mounted) {
          setState(() {
            center = LatLng(lastKnown.latitude, lastKnown.longitude);
            _centerLocation = center;
            currentLocation = center;
          });
        }
        // Debug log to verify coordinates used
        // ignore: avoid_print
        print('Using last known position lat=${center.latitude}, lng=${center.longitude}');
        return;
      }

      // If no last known, fetch fresh high-accuracy position
      final position = await geolocs.Geolocator.getCurrentPosition(
        desiredAccuracy: geolocs.LocationAccuracy.best,
        timeLimit: const Duration(seconds: 20),
      );

      if (mounted) {
        setState(() {
          center = LatLng(position.latitude, position.longitude);
          _centerLocation = center;
          currentLocation = center;
        });
      }

      // Debug log to verify coordinates used
      // ignore: avoid_print
      print('Current position lat=${center.latitude}, lng=${center.longitude}');
    } catch (e) {
      // ignore: avoid_print
      print('Error getting location: $e');
      if (mounted) {
        setState(() {
          state = '2';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Future<Uint8List> getBytesFromAsset(String path, int width) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(), targetWidth: width);
    ui.FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
  }

//navigate
  navigate() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => BookingConfirmation()));
  }

  navigateLogout() {
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const Login()), (route) => false);
  }

//get location permission and location details
  getLocs() async {
    myBearings.clear;
    addressList.clear();
    serviceEnabled = await location.serviceEnabled();
    polyline.clear();
    final Uint8List markerIcon = await getBytesFromAsset('assets/images/top-taxi.png', 40);
    final Uint8List bikeIcons = await getBytesFromAsset('assets/images/top-bike.png', 40);
    final Uint8List carIcons = await getBytesFromAsset('assets/images/top_taxi.png', 40);
    pinLocationIcon = BitmapDescriptor.fromBytes(markerIcon);
    pinLocationIcon2 = BitmapDescriptor.fromBytes(bikeIcons);
    pinLocationIcon3 = BitmapDescriptor.fromBytes(carIcons);

    permission = await location.hasPermission();

    if (permission == PermissionStatus.denied || permission == PermissionStatus.deniedForever || serviceEnabled == false) {
      gettingPerm++;

      if (gettingPerm > 1 || locationAllowed == false) {
        state = '3';
        locationAllowed = false;
      } else {
        state = '2';
      }
      _loading = false;
      setState(() {});
    } else if (permission == PermissionStatus.granted || permission == PermissionStatus.grantedLimited) {
      var locs = await geolocs.Geolocator.getLastKnownPosition();
      if (locs != null) {
        setState(() {
          center = LatLng(double.parse(locs.latitude.toString()), double.parse(locs.longitude.toString()));
          _centerLocation = LatLng(double.parse(locs.latitude.toString()), double.parse(locs.longitude.toString()));
          currentLocation = LatLng(double.parse(locs.latitude.toString()), double.parse(locs.longitude.toString()));
        });
      } else {
        var loc = await geolocs.Geolocator.getCurrentPosition(desiredAccuracy: geolocs.LocationAccuracy.low);
        setState(() {
          center = LatLng(double.parse(loc.latitude.toString()), double.parse(loc.longitude.toString()));
          _centerLocation = LatLng(double.parse(loc.latitude.toString()), double.parse(loc.longitude.toString()));
          currentLocation = LatLng(double.parse(loc.latitude.toString()), double.parse(loc.longitude.toString()));
        });
      }
      _controller?.animateCamera(CameraUpdate.newLatLngZoom(center, 14.0));

      //remove in original

      var val = await geoCoding(_centerLocation.latitude, _centerLocation.longitude);
      setState(() {
        if (addressList.where((element) => element.id == 'pickup').isNotEmpty) {
          var add = addressList.firstWhere((element) => element.id == 'pickup');
          add.address = val;
          add.latlng = LatLng(_centerLocation.latitude, _centerLocation.longitude);
        } else {
          addressList.add(AddressList(id: 'pickup', address: val, latlng: LatLng(_centerLocation.latitude, _centerLocation.longitude)));
        }
      });
      //remove in original

      setState(() {
        locationAllowed = true;
        state = '3';
        _loading = false;
      });
      if (locationAllowed == true) {
        if (positionStream == null || positionStream!.isPaused) {
          positionStreamData();
        }
      }
    }
  }

  // Fetch vehicle types using shared function (same pattern as driver app)
  Future<void> _fetchVehicleTypes() async {
    try {
      if (mounted) {
        setState(() {
          _isLoadingVehicleTypes = true;
        });
      }

      // Uses global getVehicleTypes() from functions.dart which hits
      // ${url}api/v1/types/by-location/{lat}/{lng} and fills global vehicleTypes
      await getVehicleTypes();

      if (mounted) {
        setState(() {
          _vehicleTypes.clear();
          _vehicleTypes.addAll(List<Map<String, dynamic>>.from(vehicleTypes.cast<Map>()));
          if (_vehicleTypes.isNotEmpty) {
            _selectedVehicleType = _vehicleTypes.first;
          }
          _isLoadingVehicleTypes = false;
        });
        _valueNotifierHome.value++;
      }

      // Group vehicles by category
      _groupedVehicleTypes.clear();
      for (var vehicle in _vehicleTypes) {
        String name = vehicle['name'] ?? '';
        String category;
        String? subCategory;
        if (name.contains('_')) {
          List<String> parts = name.split('_');
          category = parts[0][0].toUpperCase() + parts[0].substring(1);
          if (parts.length > 1) {
            subCategory = parts[1][0].toUpperCase() + parts[1].substring(1);
          } else {
            subCategory = null;
          }
        } else {
          category = name[0].toUpperCase() + name.substring(1);
          subCategory = null;
        }
        if (!_groupedVehicleTypes.containsKey(category)) {
          _groupedVehicleTypes[category] = [];
        }
        _groupedVehicleTypes[category]!.add({
          ...vehicle,
          'subCategory': subCategory,
        });
      }

      // Assign parent icon to all vehicles in each category
      for (var category in _groupedVehicleTypes.keys) {
        var vehicles = _groupedVehicleTypes[category]!;
        var parentVehicle = vehicles.firstWhere(
          (v) => !(v['name'] as String).contains('_'),
          orElse: () => vehicles[0],
        );
        var parentIcon = parentVehicle['icon'];
        for (var vehicle in vehicles) {
          vehicle['parentIcon'] = parentIcon;
        }
      }
    } catch (e) {
      debugPrint('Error fetching vehicle types: $e');
      if (mounted) {
        setState(() => _isLoadingVehicleTypes = false);
      }
    }
  }

  getLocationPermission() async {
    if (serviceEnabled == false) {
      // await location.requestService();
      await geolocs.Geolocator.getCurrentPosition(desiredAccuracy: geolocs.LocationAccuracy.low);
    }
    if (permission == geolocs.LocationPermission.denied || permission == geolocs.LocationPermission.deniedForever) {
      //  var _lpermission = await perm.Permission.location.shouldShowRequestRationale;
      //  print(_lpermission);
      if (permission != geolocs.LocationPermission.deniedForever) {
        await perm.Permission.location.request();
      }
    }
    setState(() {
      _loading = true;
    });
    getLocs();
  }

  int _bottom = 0;

  GeoHasher geo = GeoHasher();

  int activeIndex = 0;

  // final List<Map<String, String>> items = [
  //   {"image": "https://via.placeholder.com/300", "text": "Feel safe and \n comfortable"},
  //   {"image": "https://via.placeholder.com/300", "text": "You will find our ride \n everywhere easily"},
  //   {"image": "https://via.placeholder.com/300", "text": "Enable Location"},
  // ];
  final List<Map<String, String>> items = [
    {"image": "assets/images/aauto.png", "text": "Feel safe and \n comfortable"},
    {"image": "assets/images/ascooty.png", "text": "You will find our ride \n everywhere easily"},
    {"image": "assets/images/aloc.png", "text": "Enable Location"},
  ];

  @override
  Widget build(BuildContext context) {
    double lat = 0.0144927536231884;
    double lon = 0.0181818181818182;
    double lowerLat = center.latitude - (lat * 1.24);
    double lowerLon = center.longitude - (lon * 1.24);

    double greaterLat = center.latitude + (lat * 1.24);
    double greaterLon = center.longitude + (lon * 1.24);
    var lower = geo.encode(lowerLon, lowerLat);
    var higher = geo.encode(greaterLon, greaterLat);

    var fdb = FirebaseDatabase.instance.ref('drivers').orderByChild('g').startAt(lower).endAt(higher);

    var media = MediaQuery.of(context).size;
    return WillPopScope(
      onWillPop: () async {
        if (_bottom == 1) {
          setState(() {
            _bottom = 0;
          });
          return false;
        }
        return true;
      },
      child: Material(
        child: ValueListenableBuilder(
            valueListenable: valueNotifierHome.value,
            builder: (context, value, child) {
              if (_isDarkTheme != isDarkTheme && _controller != null) {
                _controller!.setMapStyle(mapStyle);
                _isDarkTheme = isDarkTheme;
              }
              if (isGeneral == true) {
                isGeneral = false;
                if (lastNotification != latestNotification) {
                  lastNotification = latestNotification;
                  pref.setString('lastNotification', latestNotification);
                  latestNotification = '';
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationPage()));
                  });
                }
              }
              if (userRequestData.isNotEmpty && userRequestData['is_later'] == 1 && userRequestData['is_completed'] != 1 && userRequestData['accepted_at'] != null) {
                Future.delayed(const Duration(seconds: 2), () {
                  if (userRequestData['is_rental'] == true) {
                    Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (context) => BookingConfirmation(
                                  type: 1,
                                )),
                        (route) => false);
                  } else if (userRequestData['drop_lat'] == null) {
                    Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (context) => BookingConfirmation(
                                  type: 2,
                                )),
                        (route) => false);
                  } else {
                    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => BookingConfirmation()), (route) => false);
                  }
                });
              }
              if (package == null) {
                checkVersion();
              }
              return Directionality(
                textDirection: (languageDirection == 'rtl') ? TextDirection.rtl : TextDirection.ltr,
                child: Scaffold(
                  resizeToAvoidBottomInset: false,
                  drawer: const NavDrawer(),
                  body: Stack(
                    children: [
                      Container(
                        color: page,
                        height: media.height * 1,
                        width: media.width * 1,
                        child: Column(mainAxisAlignment: (state == '1' || state == '2') ? MainAxisAlignment.center : MainAxisAlignment.start, children: [
                          (state == '1')
                              ? Container(
                                  height: media.height * 1,
                                  width: media.width * 1,
                                  alignment: Alignment.center,
                                  child: Container(
                                    padding: EdgeInsets.all(media.width * 0.05),
                                    width: media.width * 0.6,
                                    height: media.width * 0.3,
                                    decoration: BoxDecoration(
                                        color: page, boxShadow: [BoxShadow(blurRadius: 5, color: Colors.black.withOpacity(0.1), spreadRadius: 2)], borderRadius: BorderRadius.circular(10)),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          languages["en"]['text_enable_location'],
                                          style: GoogleFonts.roboto(fontSize: media.width * sixteen, color: textColor, fontWeight: FontWeight.bold),
                                        ),
                                        Container(
                                          alignment: Alignment.centerRight,
                                          child: InkWell(
                                            onTap: () {
                                              setState(() {
                                                state = '';
                                              });
                                              getLocs();
                                            },
                                            child: Text(
                                              languages["en"]['text_ok'],
                                              style: GoogleFonts.roboto(fontWeight: FontWeight.bold, fontSize: media.width * twenty, color: buttonColor),
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                )
                              : (state == '2')
                                  // todo
                                  ? Container(
                                      padding: EdgeInsets.all(media.width * 0.025),
                                      height: media.height * 1,
                                      width: media.width * 1,
                                      alignment: Alignment.center,
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          // CarouselSlider.builder(
                                          //   itemCount: items.length,
                                          //   itemBuilder: (context, index, realIndex) {
                                          //     return Column(
                                          //       children: [
                                          //         Image.network(items[index]["image"]!, width: 300, height: 200, fit: BoxFit.cover),
                                          //         const SizedBox(height: 10),
                                          //         Text(items[index]["text"]!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                          //       ],
                                          //     );
                                          //   },
                                          //   options: CarouselOptions(
                                          //     height: 250,
                                          //     enlargeCenterPage: true,
                                          //     autoPlay: true,
                                          //     autoPlayInterval: const Duration(seconds: 3),
                                          //     onPageChanged: (index, reason) {
                                          //       setState(() {
                                          //         activeIndex = index;
                                          //       });
                                          //     },
                                          //   ),
                                          // ),
                                          // const SizedBox(height: 10),
                                          // AnimatedSmoothIndicator(
                                          //   activeIndex: activeIndex,
                                          //   count: items.length,
                                          //   effect: const ExpandingDotsEffect(dotHeight: 8, dotWidth: 8, activeDotColor: Colors.blue),
                                          // ),

                                          CarouselSlider.builder(
                                            itemCount: items.length,
                                            itemBuilder: (context, index, realIndex) {
                                              return Column(
                                                children: [
                                                  SizedBox(height: 300, child: Image.asset(items[index]["image"]!, width: 300, fit: BoxFit.cover)),
                                                  const SizedBox(height: 10),
                                                  Text(items[index]["text"]!, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
                                                ],
                                              );
                                            },
                                            options: CarouselOptions(
                                              height: 475,
                                              enlargeCenterPage: true,
                                              autoPlay: true,
                                              autoPlayInterval: const Duration(seconds: 5),
                                              onPageChanged: (index, reason) {
                                                setState(() {
                                                  activeIndex = index;
                                                });
                                              },
                                            ),
                                          ),
                                          const SizedBox(height: 20),

                                          const SizedBox(height: 60),

                                          // SizedBox(
                                          //   height: media.height * 0.31,
                                          //   child: Image.asset(
                                          //     'assets/images/allow_location_permission.png',
                                          //     fit: BoxFit.contain,
                                          //   ),
                                          // ),
                                          // SizedBox(
                                          //   height: media.width * 0.05,
                                          // ),
                                          // Text(
                                          //   languages["en"]
                                          //       ['text_trustedtaxi'],
                                          //   style: GoogleFonts.roboto(
                                          //       color: textColor,
                                          //       fontSize:
                                          //           media.width * eighteen,
                                          //       fontWeight:
                                          //           FontWeight.w600),
                                          // ),
                                          // SizedBox(
                                          //   height: media.width * 0.025,
                                          // ),
                                          // Text(
                                          //   languages["en"]
                                          //       ['text_allowpermission1'],
                                          //   style: GoogleFonts.roboto(
                                          //     color: textColor,
                                          //     fontSize:
                                          //         media.width * fourteen,
                                          //   ),
                                          // ),
                                          // Text(
                                          //   languages["en"]
                                          //       ['text_allowpermission2'],
                                          //   style: GoogleFonts.roboto(
                                          //     color: textColor,
                                          //     fontSize:
                                          //         media.width * fourteen,
                                          //   ),
                                          // ),
                                          // SizedBox(
                                          //   height: media.width * 0.05,
                                          // ),
                                          // Container(
                                          //   padding: EdgeInsets.all(
                                          //       media.width * 0.05),
                                          //   child: Row(
                                          //     mainAxisAlignment:
                                          //         MainAxisAlignment.start,
                                          //     children: [
                                          //       SizedBox(
                                          //           height:
                                          //               media.width * 0.075,
                                          //           width:
                                          //               media.width * 0.075,
                                          //           child: Icon(
                                          //               Icons
                                          //                   .location_on_outlined,
                                          //               color: textColor)),
                                          //       SizedBox(
                                          //         width:
                                          //             media.width * 0.025,
                                          //       ),
                                          //       SizedBox(
                                          //         width: media.width * 0.7,
                                          //         child: Text(
                                          //           languages[
                                          //                   choosenLanguage]
                                          //               [
                                          //               'text_loc_permission_user'],
                                          //           style:
                                          //               GoogleFonts.roboto(
                                          //                   color:
                                          //                       textColor,
                                          //                   fontSize: media
                                          //                           .width *
                                          //                       fourteen,
                                          //                   fontWeight:
                                          //                       FontWeight
                                          //                           .w600),
                                          //         ),
                                          //       ),
                                          //     ],
                                          //   ),
                                          // ),
                                          Container(
                                              padding: EdgeInsets.all(media.width * 0.05),
                                              child: Button(
                                                  onTap: () async
                                                      //
                                                      {
                                                    if (serviceEnabled == false) {
                                                      if (permission == PermissionStatus.denied || permission == PermissionStatus.deniedForever) {
                                                        await location.requestPermission();
                                                        await geolocs.Geolocator.getCurrentPosition(desiredAccuracy: geolocs.LocationAccuracy.low);
                                                      } else {
                                                        await geolocs.Geolocator.getCurrentPosition(desiredAccuracy: geolocs.LocationAccuracy.low);
                                                      }
                                                      // await location
                                                      //     .requestService();
                                                    }
                                                    if (await geolocs.GeolocatorPlatform.instance.isLocationServiceEnabled()) {
                                                      if (permission == PermissionStatus.denied || permission == PermissionStatus.deniedForever) {
                                                        await location.requestPermission();
                                                      }
                                                    }
                                                    setState(() {
                                                      _loading = true;
                                                    });
                                                    getLocs();
                                                  },
                                                  text: languages[choosenLanguage]['text_continue']))
                                        ],
                                      ),
                                    )
                                  : (state == '3')
                                      ? Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            SizedBox(
                                                height: media.height * 1,
                                                width: media.width * 1,
                                                child: StreamBuilder<DatabaseEvent>(
                                                    stream: fdb.onValue,
                                                    builder: (context, AsyncSnapshot<DatabaseEvent> event) {
                                                      if (event.hasData) {
                                                        // myMarkers.removeWhere(
                                                        //     (element) => element.markerId.toString().contains('car'));
                                                        List driverData = [];
                                                        event.data!.snapshot.children
                                                            // ignore: avoid_function_literals_in_foreach_calls
                                                            .forEach((element) {
                                                          driverData.add(element.value);
                                                        });
                                                        // ignore: avoid_function_literals_in_foreach_calls
                                                        driverData.forEach((element) {
                                                          if (element['is_active'] == 1 && element['is_available'] == true) {
                                                            DateTime dt = DateTime.fromMillisecondsSinceEpoch(element['updated_at']);

                                                            if (DateTime.now().difference(dt).inMinutes <= 2) {
                                                              if (myMarkers.where((e) => e.markerId.toString().contains('car${element['id']}')).isEmpty) {
                                                                myMarkers.add(Marker(
                                                                  markerId: MarkerId('car${element['id']}'),
                                                                  rotation: (myBearings[element['id'].toString()] != null) ? myBearings[element['id'].toString()] : 0.0,
                                                                  position: LatLng(element['l'][0], element['l'][1]),
                                                                  icon: (element['icon_types_for'] == 'taxi')
                                                                      ? (pinLocationIcon ?? BitmapDescriptor.defaultMarker)
                                                                      : (element['icon_types_for'] == "car")
                                                                          ? (pinLocationIcon3 ?? BitmapDescriptor.defaultMarker)
                                                                          : (pinLocationIcon2 ?? BitmapDescriptor.defaultMarker),
                                                                ));
                                                              } else if (_controller != null) {
                                                                if (myMarkers.lastWhere((e) => e.markerId.toString().contains('car${element['id']}')).position.latitude != element['l'][0] ||
                                                                    myMarkers.lastWhere((e) => e.markerId.toString().contains('car${element['id']}')).position.longitude != element['l'][1]) {
                                                                  var dist = calculateDistance(
                                                                      myMarkers.lastWhere((e) => e.markerId.toString().contains('car${element['id']}')).position.latitude,
                                                                      myMarkers.lastWhere((e) => e.markerId.toString().contains('car${element['id']}')).position.longitude,
                                                                      element['l'][0],
                                                                      element['l'][1]);
                                                                  if (dist > 10 && _controller != null) {
                                                                    animationController = AnimationController(
                                                                      duration: const Duration(milliseconds: 500), //Animation duration of marker

                                                                      vsync: this, //From the widget
                                                                    );

                                                                    animateCar(
                                                                        myMarkers.lastWhere((e) => e.markerId.toString().contains('car${element['id']}')).position.latitude,
                                                                        myMarkers.lastWhere((e) => e.markerId.toString().contains('car${element['id']}')).position.longitude,
                                                                        element['l'][0],
                                                                        element['l'][1],
                                                                        _mapMarkerSink,
                                                                        this,
                                                                        _controller,
                                                                        'car${element['id']}',
                                                                        element['id'],
                                                                        (element['icon_types_for'] == 'taxi')
                                                                            ? (pinLocationIcon ?? BitmapDescriptor.defaultMarker)
                                                                            : (element['icon_types_for'] == "car")
                                                                                ? (pinLocationIcon3 ?? BitmapDescriptor.defaultMarker)
                                                                                : (pinLocationIcon2 ?? BitmapDescriptor.defaultMarker));
                                                                  }
                                                                }
                                                              }
                                                            }
                                                          } else {
                                                            if (myMarkers.where((e) => e.markerId.toString().contains('car${element['id']}')).isNotEmpty) {
                                                              myMarkers.removeWhere((e) => e.markerId.toString().contains('car${element['id']}'));
                                                            }
                                                          }
                                                        });
                                                      }
                                                      return StreamBuilder<List<Marker>>(
                                                          stream: carMarkerStream,
                                                          builder: (context, snapshot) {
                                                            return GoogleMap(
                                                              onMapCreated: _onMapCreated,
                                                              compassEnabled: false,
                                                              mapToolbarEnabled: false,
                                                              initialCameraPosition: CameraPosition(
                                                                target: center,
                                                                zoom: 14.0,
                                                              ),
                                                              onCameraMove: (CameraPosition position) {
                                                                _centerLocation = position.target;
                                                              },
                                                              onCameraIdle: () async {
                                                                if (_bottom == 0 && _pickaddress == false) {
                                                                  var val = await geoCoding(_centerLocation.latitude, _centerLocation.longitude);
                                                                  setState(() {
                                                                    if (addressList.where((element) => element.id == 'pickup').isNotEmpty) {
                                                                      var add = addressList.firstWhere((element) => element.id == 'pickup');
                                                                      add.address = val;
                                                                      add.latlng = LatLng(_centerLocation.latitude, _centerLocation.longitude);
                                                                    } else {
                                                                      addressList.add(AddressList(id: 'pickup', address: val, latlng: LatLng(_centerLocation.latitude, _centerLocation.longitude)));
                                                                    }
                                                                  });
                                                                } else if (_pickaddress == true) {
                                                                  setState(() {
                                                                    _pickaddress = false;
                                                                  });
                                                                }
                                                              },
                                                              minMaxZoomPreference: const MinMaxZoomPreference(8.0, 20.0),
                                                              myLocationButtonEnabled: false,
                                                              markers: Set<Marker>.from(myMarkers),
                                                              buildingsEnabled: false,
                                                              zoomControlsEnabled: false,
                                                              myLocationEnabled: true,
                                                            );
                                                          });
                                                    })),
                                            Positioned(
                                                top: 0,
                                                child: Container(
                                                    height: media.height * 1,
                                                    width: media.width * 1,
                                                    alignment: Alignment.center,
                                                    child: (_dropLocationMap == false)
                                                        ? Column(
                                                            children: [
                                                              SizedBox(
                                                                height: (media.height / 2) - media.width * 0.08,
                                                              ),
                                                              Image.asset(
                                                                'assets/images/pickupmarker.png',
                                                                width: media.width * 0.07,
                                                                height: media.width * 0.08,
                                                              ),
                                                            ],
                                                          )
                                                        : Image.asset('assets/images/dropmarker.png'))),
                                            Positioned(
                                                top: 0,
                                                child: Container(
                                                  width: media.width * 1,
                                                  decoration: BoxDecoration(
                                                    color: (_bottom == 0) ? null : page,
                                                  ),
                                                  padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12.5),
                                                  child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.end,
                                                    children: [
                                                      InkWell(
                                                        onTap: () {
                                                          setState(() {
                                                            _bottom = 1;
                                                            _dropaddress = false;
                                                            addAutoFill.clear();
                                                            if (_pickaddress == false) {
                                                              _dropLocationMap = false;
                                                              _sessionToken = const Uuid().v4();
                                                              _pickaddress = true;
                                                            }
                                                          });
                                                        },
                                                        child: Container(
                                                          margin: EdgeInsets.only(left: media.width * 0.05, right: media.width * 0.05, bottom: media.width * 0.05),
                                                          padding: EdgeInsets.fromLTRB(media.width * 0.03, 0, media.width * 0.03, 0),
                                                          height: media.width * 0.1,
                                                          width: (_bottom == 0) ? media.width * 0.75 : media.width * 0.9,
                                                          decoration: BoxDecoration(
                                                              boxShadow: [
                                                                BoxShadow(
                                                                    blurRadius: (_bottom == 0) ? 2 : 0,
                                                                    color: (_bottom == 0) ? Colors.black.withOpacity(0.2) : Colors.transparent,
                                                                    spreadRadius: (_bottom == 0) ? 2 : 0)
                                                              ],
                                                              border: Border.all(color: (_bottom == 0) ? page : Colors.grey, width: (_bottom == 0) ? 0 : 1.5),
                                                              color: (_pickaddress == true && _bottom == 1)
                                                                  ? (isDarkTheme == true)
                                                                      ? Colors.grey.withOpacity(0.3)
                                                                      : Colors.grey[300]
                                                                  : page,
                                                              borderRadius: BorderRadius.circular(media.width * 0.02)),
                                                          alignment: Alignment.center,
                                                          child: Row(
                                                            children: [
                                                              Container(
                                                                height: media.width * 0.04,
                                                                width: media.width * 0.04,
                                                                alignment: Alignment.center,
                                                                decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xff319900).withOpacity(0.3)),
                                                                child: Container(
                                                                  height: media.width * 0.02,
                                                                  width: media.width * 0.02,
                                                                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xff319900)),
                                                                ),
                                                              ),
                                                              Container(width: media.width * 0.02),
                                                              (_pickaddress == true && _bottom == 1)
                                                                  ? Expanded(
                                                                      child: TextField(
                                                                          autofocus: true,
                                                                          decoration: InputDecoration(
                                                                            contentPadding: (languageDirection == 'rtl')
                                                                                ? EdgeInsets.only(bottom: media.width * 0.035)
                                                                                : EdgeInsets.only(bottom: media.width * 0.047),
                                                                            hintText: languages["en"]['text_4lettersforautofill'],
                                                                            hintStyle: GoogleFonts.roboto(
                                                                                fontSize: media.width * twelve, color: (isDarkTheme == true) ? textColor.withOpacity(0.4) : hintColor),
                                                                            border: InputBorder.none,
                                                                          ),
                                                                          style: GoogleFonts.roboto(color: textColor),
                                                                          maxLines: 1,
                                                                          onChanged: (val) {
                                                                            _debouncer.run(() {
                                                                              if (val.length >= 4) {
                                                                                if (storedAutoAddress
                                                                                    .where((element) => element['description'].toString().toLowerCase().contains(val.toLowerCase()))
                                                                                    .isNotEmpty) {
                                                                                  addAutoFill
                                                                                      .removeWhere((element) => element['description'].toString().toLowerCase().contains(val.toLowerCase()) == false);
                                                                                  storedAutoAddress
                                                                                      .where((element) => element['description'].toString().toLowerCase().contains(val.toLowerCase()))
                                                                                      .forEach((element) {
                                                                                    addAutoFill.add(element);
                                                                                  });
                                                                                  valueNotifierHome.incrementNotifier();
                                                                                } else {
                                                                                  getAutoAddress(val, _sessionToken, center.latitude, center.longitude);
                                                                                }
                                                                              } else {
                                                                                setState(() {
                                                                                  addAutoFill.clear();
                                                                                });
                                                                              }
                                                                            });
                                                                          }),
                                                                    )
                                                                  : Expanded(
                                                                      child: Row(
                                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                        children: [
                                                                          Container(
                                                                            width: media.width * 0.55,
                                                                            child: Text(
                                                                              (addressList.where((element) => element.id == 'pickup').isNotEmpty)
                                                                                  ? addressList
                                                                                      .firstWhere((element) => element.id == 'pickup',
                                                                                          orElse: () => AddressList(id: '', address: '', latlng: const LatLng(0.0, 0.0)))
                                                                                      .address
                                                                                  : languages["en"]['text_4lettersforautofill'],
                                                                              style: GoogleFonts.roboto(
                                                                                fontSize: media.width * twelve,
                                                                                color: textColor,
                                                                              ),
                                                                              maxLines: 1,
                                                                              overflow: TextOverflow.ellipsis,
                                                                            ),
                                                                          ),
                                                                          (addressList.where((element) => element.id == 'pickup').isNotEmpty && favAddress.length < 4)
                                                                              ? InkWell(
                                                                                  onTap: () {
                                                                                    if (favAddress
                                                                                        .where(
                                                                                            (element) => element['pick_address'] == addressList.firstWhere((element) => element.id == 'pickup').address)
                                                                                        .isEmpty) {
                                                                                      setState(() {
                                                                                        favSelectedAddress = addressList.firstWhere((element) => element.id == 'pickup').address;
                                                                                        favLat = addressList.firstWhere((element) => element.id == 'pickup').latlng.latitude;
                                                                                        favLng = addressList.firstWhere((element) => element.id == 'pickup').latlng.longitude;
                                                                                        favAddressAdd = true;
                                                                                      });
                                                                                    }
                                                                                  },
                                                                                  child: Icon(
                                                                                    Icons.favorite_outline,
                                                                                    size: media.width * 0.05,
                                                                                    color: favAddress
                                                                                            .where((element) =>
                                                                                                element['pick_address'] == addressList.firstWhere((element) => element.id == 'pickup').address)
                                                                                            .isEmpty
                                                                                        ? (isDarkTheme == true)
                                                                                            ? textColor.withOpacity(0.4)
                                                                                            : Colors.black
                                                                                        : buttonColor,
                                                                                  ),
                                                                                )
                                                                              : Container()
                                                                        ],
                                                                      ),
                                                                    )
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                )),
                                            Positioned(
                                              right: 10,
                                              top: 150,
                                              child: Column(
                                                children: [
                                                  InkWell(
                                                    onTap: () async {
                                                      if (contactus == false) {
                                                        setState(() {
                                                          contactus = true;
                                                        });
                                                      } else {
                                                        setState(() {
                                                          contactus = false;
                                                        });
                                                      }
                                                    },
                                                    child: Container(
                                                      height: media.width * 0.1,
                                                      width: media.width * 0.1,
                                                      decoration: BoxDecoration(
                                                          boxShadow: [BoxShadow(blurRadius: 2, color: textColor.withOpacity(0.2), spreadRadius: 2)],
                                                          color: page,
                                                          borderRadius: BorderRadius.circular(media.width * 0.02)),
                                                      alignment: Alignment.center,
                                                      child: Image.asset('assets/images/customercare.png', fit: BoxFit.contain, width: media.width * 0.06, color: textColor),
                                                      // Icon(
                                                      //     Icons
                                                      //         .my_location_sharp,
                                                      //     size: media
                                                      //             .width *
                                                      //         0.06),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 10),
                                                  InkWell(
                                                    onTap: () async {
                                                      //todo go to current location
                                                      if (locationAllowed == true) {
                                                        if (currentLocation != null) {
                                                          _controller?.animateCamera(CameraUpdate.newLatLngZoom(currentLocation, 18.0));
                                                          center = currentLocation;
                                                        } else {
                                                          _controller?.animateCamera(CameraUpdate.newLatLngZoom(center, 18.0));
                                                        }
                                                      } else {
                                                        if (serviceEnabled == true) {
                                                          setState(() {
                                                            _locationDenied = true;
                                                          });
                                                        } else {
                                                          await geolocs.Geolocator.getCurrentPosition(desiredAccuracy: geolocs.LocationAccuracy.low);
                                                          // await location
                                                          //     .requestService();
                                                          if (await geolocs.GeolocatorPlatform.instance.isLocationServiceEnabled()) {
                                                            setState(() {
                                                              _locationDenied = true;
                                                            });
                                                          }
                                                        }
                                                      }
                                                    },
                                                    child: Container(
                                                      height: media.width * 0.1,
                                                      width: media.width * 0.1,
                                                      decoration: BoxDecoration(
                                                          boxShadow: [BoxShadow(blurRadius: 2, color: textColor.withOpacity(0.2), spreadRadius: 2)],
                                                          color: page,
                                                          borderRadius: BorderRadius.circular(media.width * 0.02)),
                                                      alignment: Alignment.center,
                                                      child: Icon(Icons.my_location_sharp, size: media.width * 0.06),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            (contactus == true)
                                                ? Positioned(
                                                    right: 10,
                                                    top: 190,
                                                    child: InkWell(
                                                      onTap: () async {},
                                                      child: Container(
                                                          padding: const EdgeInsets.all(10),
                                                          height: media.width * 0.3,
                                                          width: media.width * 0.45,
                                                          decoration: BoxDecoration(
                                                              boxShadow: [BoxShadow(blurRadius: 2, color: Colors.black.withOpacity(0.2), spreadRadius: 2)],
                                                              color: page,
                                                              borderRadius: BorderRadius.circular(media.width * 0.02)),
                                                          alignment: Alignment.center,
                                                          child: SingleChildScrollView(
                                                            child: Column(
                                                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                                              children: [
                                                                InkWell(
                                                                  onTap: () {
                                                                    makingPhoneCall(userDetails['contact_us_mobile1']);
                                                                  },
                                                                  child: Row(
                                                                    children: [
                                                                      Expanded(flex: 20, child: Icon(Icons.call, color: textColor)),
                                                                      Expanded(
                                                                          flex: 80,
                                                                          child: Text(
                                                                            userDetails['contact_us_mobile1'],
                                                                            // 'contact_us_mobile1',
                                                                            style: GoogleFonts.roboto(fontSize: media.width * fourteen, color: textColor),
                                                                          ))
                                                                    ],
                                                                  ),
                                                                ),
                                                                InkWell(
                                                                  onTap: () {
                                                                    makingPhoneCall(userDetails['contact_us_mobile1']);
                                                                  },
                                                                  child: Row(
                                                                    children: [
                                                                      Expanded(flex: 20, child: Icon(Icons.call, color: textColor)),
                                                                      Expanded(
                                                                          flex: 80,
                                                                          child: Text(
                                                                            userDetails['contact_us_mobile2'],
                                                                            // 'contact_us_mobile2',

                                                                            style: GoogleFonts.roboto(fontSize: media.width * fourteen, color: textColor),
                                                                          ))
                                                                    ],
                                                                  ),
                                                                ),
                                                                InkWell(
                                                                  onTap: () {
                                                                    openBrowser(userDetails['contact_us_link'].toString());
                                                                  },
                                                                  child: Row(
                                                                    children: [
                                                                      Expanded(flex: 20, child: Icon(Icons.vpn_lock_rounded, color: textColor)),
                                                                      Expanded(
                                                                          flex: 80,
                                                                          child: Text(
                                                                            languages["en"]['text_goto_url'],
                                                                            maxLines: 1,
                                                                            // overflow:
                                                                            //     TextOverflow.ellipsis,
                                                                            style: GoogleFonts.roboto(fontSize: media.width * fourteen, color: textColor),
                                                                          ))
                                                                    ],
                                                                  ),
                                                                )
                                                              ],
                                                            ),
                                                          )),
                                                    ),
                                                  )
                                                : Container(),
                                            (_bottom == 0)
                                                ? Positioned(
                                                    top: MediaQuery.of(context).padding.top + 12.5,
                                                    child: SizedBox(
                                                      width: media.width * 0.9,
                                                      child: Row(
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        children: [
                                                          Container(
                                                            height: media.width * 0.1,
                                                            width: media.width * 0.1,
                                                            decoration: BoxDecoration(boxShadow: [
                                                              (_bottom == 0)
                                                                  ? BoxShadow(
                                                                      blurRadius: (_bottom == 0) ? 2 : 0,
                                                                      color: (_bottom == 0) ? textColor.withOpacity(0.2) : Colors.transparent,
                                                                      spreadRadius: (_bottom == 0) ? 2 : 0)
                                                                  : const BoxShadow(),
                                                            ], color: page, borderRadius: BorderRadius.circular(media.width * 0.02)),
                                                            alignment: Alignment.center,
                                                            child: StatefulBuilder(builder: (context, setState) {
                                                              return InkWell(
                                                                  onTap: () {
                                                                    Scaffold.of(context).openDrawer();
                                                                  },
                                                                  child: Icon(
                                                                    Icons.menu,
                                                                    color: textColor,
                                                                  ));
                                                            }),
                                                          ),
                                                        ],
                                                      ),
                                                    ))
                                                : Container(),
                                            Positioned(
                                                bottom: (userDetails['show_ride_without_destination'].toString() == '1') ? 20 + media.width * 0.4 : 20 + media.width * 0.25,
                                                child: SizedBox(
                                                  width: media.width * 0.9,
                                                  child: Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      (userDetails['show_rental_ride'] == true)
                                                          ? Container()
                                                          // Button(
                                                          //         onTap: () {
                                                          //           if (addressList
                                                          //               .isNotEmpty) {
                                                          //             Navigator.push(
                                                          //                 context,
                                                          //                 MaterialPageRoute(
                                                          //                     builder: (context) => BookingConfirmation(
                                                          //                           type: 1,
                                                          //                         )));
                                                          //           }
                                                          //         },
                                                          //         text: languages[
                                                          //                 choosenLanguage]
                                                          //             [
                                                          //             'text_rental'],
                                                          //       )
                                                          : Container(),
                                                      InkWell(
                                                        onTap: () async {
                                                          if (locationAllowed == true) {
                                                            if (currentLocation != null) {
                                                              _controller?.animateCamera(CameraUpdate.newLatLngZoom(currentLocation, 18.0));
                                                              center = currentLocation;
                                                            } else {
                                                              _controller?.animateCamera(CameraUpdate.newLatLngZoom(center, 18.0));
                                                            }
                                                          } else {
                                                            if (serviceEnabled == true) {
                                                              setState(() {
                                                                _locationDenied = true;
                                                              });
                                                            } else {
                                                              await geolocs.Geolocator.getCurrentPosition(desiredAccuracy: geolocs.LocationAccuracy.low);
                                                              // await location
                                                              //     .requestService();
                                                              if (await geolocs.GeolocatorPlatform.instance.isLocationServiceEnabled()) {
                                                                setState(() {
                                                                  _locationDenied = true;
                                                                });
                                                              }
                                                            }
                                                          }
                                                        },
                                                        child: Container(
                                                          height: media.width * 0.1,
                                                          width: media.width * 0.1,
                                                          decoration: BoxDecoration(
                                                              boxShadow: [BoxShadow(blurRadius: 2, color: textColor.withOpacity(0.2), spreadRadius: 2)],
                                                              color: page,
                                                              borderRadius: BorderRadius.circular(media.width * 0.02)),
                                                          child: Icon(Icons.my_location_sharp, color: textColor),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                )),
                                            Positioned(
                                                bottom: 0,
                                                child: GestureDetector(
                                                  onPanUpdate: (val) {
                                                    if (val.delta.dy > 0) {
                                                      setState(() {
                                                        _bottom = 0;
                                                        addAutoFill.clear();
                                                        _pickaddress = false;
                                                        _dropaddress = false;
                                                      });
                                                    }
                                                    // Removed: expansion on upward slide
                                                    // The bottom sheet will only expand when Destination input is clicked
                                                  },

                                                  /// --- bottom container with text field  of destination --- ///
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                        color: page, //page
                                                        borderRadius: BorderRadius.circular(20)),
                                                    padding: EdgeInsets.fromLTRB(media.width * 0.05, media.width * 0.03, media.width * 0.05, 0),
                                                    height: (_bottom == 0)
                                                        ? (userDetails['show_ride_without_destination'].toString() == '1')
                                                            ? media.height / 2.2
                                                            // *
                                                            //         0.4
                                                            : media.width * 0.25
                                                        : media.height - (MediaQuery.of(context).padding.top + 12.5 + media.width * 0.12),
                                                    width: media.width * 1,
                                                    child: Column(
                                                      children: [
                                                        (_bottom == 0)
                                                            ? Container(
                                                                height: media.width * 0.01,
                                                                width: media.width * 0.2,
                                                                decoration: BoxDecoration(
                                                                  borderRadius: BorderRadius.circular(media.width * 0.01),
                                                                  color: Colors.grey.withOpacity(0.5),
                                                                ),
                                                              )
                                                            : Container(),
                                                        SizedBox(
                                                          height: media.width * 0.03,
                                                        ),
                                                        InkWell(
                                                          onTap: () {
                                                            if (addressList.where((element) => element.id == 'pickup').isNotEmpty) {
                                                              setState(() {
                                                                _pickaddress = false;
                                                                _dropaddress = true;
                                                                addAutoFill.clear();
                                                                _bottom = 1;
                                                              });
                                                            }
                                                          },
                                                          child: Container(
                                                            padding: EdgeInsets.fromLTRB(media.width * 0.03, 0, media.width * 0.03, 0),
                                                            height: media.width * 0.1,
                                                            width: media.width * 0.9,
                                                            decoration: BoxDecoration(
                                                                boxShadow: [
                                                                  BoxShadow(
                                                                      blurRadius: (_bottom == 0) ? 2 : 0,
                                                                      color: (_bottom == 0) ? Colors.black.withOpacity(0.2) : Colors.transparent,
                                                                      spreadRadius: (_bottom == 0) ? 2 : 0)
                                                                ],
                                                                border: Border.all(color: (_bottom == 0) ? page : Colors.grey, width: (_bottom == 0) ? 0 : 1.5),
                                                                color: (_pickaddress == true && _bottom == 1)
                                                                    ? (isDarkTheme == true)
                                                                        ? Colors.grey.withOpacity(0.3)
                                                                        : Colors.grey[300]
                                                                    : page,
                                                                borderRadius: BorderRadius.circular(media.width * 0.02)),
                                                            alignment: Alignment.center,
                                                            child: Row(
                                                              children: [
                                                                Container(
                                                                  height: media.width * 0.04,
                                                                  width: media.width * 0.04,
                                                                  alignment: Alignment.center,
                                                                  decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xffFF0000).withOpacity(0.3)),
                                                                  child: Container(
                                                                    height: media.width * 0.02,
                                                                    width: media.width * 0.02,
                                                                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xffFF0000)),
                                                                  ),
                                                                ),
                                                                SizedBox(width: media.width * 0.02),
                                                                (_dropaddress == true && _bottom == 1)
                                                                    ? Expanded(
                                                                        child: TextField(
                                                                            autofocus: true,
                                                                            decoration: InputDecoration(
                                                                              focusColor: Colors.white,
                                                                              contentPadding: (languageDirection == 'rtl')
                                                                                  ? EdgeInsets.only(bottom: media.width * 0.035)
                                                                                  : EdgeInsets.only(bottom: media.width * 0.047),
                                                                              border: InputBorder.none,
                                                                              hintText: languages["en"]['text_4lettersforautofill'],
                                                                              hintStyle: GoogleFonts.roboto(
                                                                                  fontSize: media.width * twelve, color: (isDarkTheme == true) ? textColor.withOpacity(0.3) : hintColor),
                                                                            ),
                                                                            style: GoogleFonts.roboto(color: textColor),
                                                                            maxLines: 1,
                                                                            onChanged: (val) {
                                                                              _debouncer.run(() {
                                                                                if (val.length >= 4) {
                                                                                  if (storedAutoAddress
                                                                                      .where((element) => element['description'].toString().toLowerCase().contains(val.toLowerCase()))
                                                                                      .isNotEmpty) {
                                                                                    addAutoFill
                                                                                        .removeWhere((element) => element['description'].toString().toLowerCase().contains(val.toLowerCase()) == false);

                                                                                    storedAutoAddress
                                                                                        .where((element) => element['description'].toString().toLowerCase().contains(val.toLowerCase()))
                                                                                        .forEach((element) {
                                                                                      addAutoFill.add(element);
                                                                                    });
                                                                                    valueNotifierHome.incrementNotifier();
                                                                                  } else {
                                                                                    getAutoAddress(val, _sessionToken, center.latitude, center.longitude);
                                                                                  }
                                                                                } else {
                                                                                  setState(() {
                                                                                    addAutoFill.clear();
                                                                                  });
                                                                                }
                                                                              });
                                                                            }),
                                                                      )
                                                                    : Expanded(
                                                                        child: Text(
                                                                        languages["en"]['text_4lettersforautofill'],
                                                                        style:
                                                                            GoogleFonts.roboto(fontSize: media.width * twelve, color: (isDarkTheme == true) ? textColor.withOpacity(0.3) : hintColor),
                                                                      )),
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                        SizedBox(
                                                          height: media.width * 0.05,
                                                        ),



                                                        /// --- our services --- ///
                                                        if (_bottom == 0) ...[
                                                          SizedBox(
                                                            width: media.width * 0.9,
                                                            child: Text(
                                                              'Our Services',
                                                              style: GoogleFonts.roboto(
                                                                fontSize: media.width * sixteen,
                                                                color: textColor,
                                                                fontWeight: FontWeight.bold,
                                                              ),
                                                              textAlign: TextAlign.start,
                                                            ),
                                                          ),
                                                          // const SizedBox(height: 10),
                                                          SizedBox(
                                                            height: MediaQuery.of(context).size.height * 0.3,
                                                            child: GridView.builder(
                                                              shrinkWrap: true,
                                                              physics: const NeverScrollableScrollPhysics(),
                                                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                                                crossAxisCount: 3,
                                                                mainAxisSpacing: 10,
                                                                crossAxisSpacing: 1,
                                                                childAspectRatio: 1.5,
                                                              ),

                                                              /// CAR + baki categories
                                                              itemCount: _groupedVehicleTypes.keys.where((k) => k != 'Sedan Max' && k != 'Economy GO' && k != 'Premium Space ++').length + 1,

                                                              itemBuilder: (context, index) {
                                                                bool isCarTile = index == 0;

                                                                String mainCategory;
                                                                List<Map<String, dynamic>> vehicles;

                                                                if (isCarTile) {
                                                                  mainCategory = _selectedCarType != null ? _selectedCarType!['name'] : 'Car';

                                                                  vehicles = [
                                                                    if (_groupedVehicleTypes['Sedan Max'] != null) _groupedVehicleTypes['Sedan Max']!.first,
                                                                    if (_groupedVehicleTypes['Economy GO'] != null) _groupedVehicleTypes['Economy GO']!.first,
                                                                    if (_groupedVehicleTypes['Premium Space ++'] != null) _groupedVehicleTypes['Premium Space ++']!.first,
                                                                  ];
                                                                } else {
                                                                  final filteredKeys =
                                                                      _groupedVehicleTypes.keys.where((k) => k != 'Sedan Max' && k != 'Economy GO' && k != 'Premium Space ++').toList();

                                                                  mainCategory = filteredKeys[index - 1];
                                                                  vehicles = _groupedVehicleTypes[mainCategory]!;
                                                                }

                                                                /// ✅ ONLY ONE SELECTED AT A TIME
                                                                bool isSelected =
                                                                    isCarTile ? _selectedCarType != null : _selectedVehicleType != null && vehicles.first['id'] == _selectedVehicleType!['id'];

                                                                return GestureDetector(
                                                                  onTap: () {
                                                                    /// 🚗 CAR → ONLY DROPDOWN
                                                                    if (isCarTile) {
                                                                      showModalBottomSheet(
                                                                        context: context,
                                                                        shape: const RoundedRectangleBorder(
                                                                          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                                                                        ),
                                                                        builder: (_) {
                                                                          return Padding(
                                                                            padding: const EdgeInsets.all(16),
                                                                            child: Column(
                                                                              mainAxisSize: MainAxisSize.min,
                                                                              children: [
                                                                                const Text(
                                                                                  'Select Car Type',
                                                                                  style: TextStyle(
                                                                                    fontSize: 18,
                                                                                    fontWeight: FontWeight.bold,
                                                                                  ),
                                                                                ),
                                                                                const SizedBox(height: 16),
                                                                                ...vehicles.map((vehicle) {
                                                                                  bool isVehSelected = _selectedCarType?['id'] == vehicle['id'];

                                                                                  return ListTile(
                                                                                    leading: Image.network(
                                                                                      vehicle['icon'],
                                                                                      height: 30,
                                                                                      errorBuilder: (_, __, ___) => const Icon(Icons.directions_car),
                                                                                    ),
                                                                                    title: Text(vehicle['name']),
                                                                                    trailing: isVehSelected ? Icon(Icons.check, color: Theme.of(context).primaryColor) : null,
                                                                                    onTap: () {
                                                                                      setState(() {
                                                                                        _selectedCarType = vehicle;
                                                                                        _selectedVehicleType = null; // 🔥 CLEAR OTHERS
                                                                                      });
                                                                                      Navigator.pop(context);
                                                                                    },
                                                                                  );
                                                                                }).toList(),
                                                                              ],
                                                                            ),
                                                                          );
                                                                        },
                                                                      );
                                                                      return;
                                                                    }

                                                                    /// 📞 CALL
                                                                    if (mainCategory.toLowerCase().contains('call')) {
                                                                      launchUrl(Uri.parse("tel:6207315245"));
                                                                      return;
                                                                    }

                                                                    /// ✅ AUTO / BIKE / HIRE → CAR CLEAR
                                                                    setState(() {
                                                                      _selectedVehicleType = vehicles.first;
                                                                      _selectedCarType = null; // 🔥 CLEAR CAR
                                                                    });
                                                                  },
                                                                  child: Container(
                                                                    width: 70,
                                                                    height: 70,
                                                                    margin: const EdgeInsets.only(right: 12),
                                                                    decoration: BoxDecoration(
                                                                      color: isSelected ? Theme.of(context).primaryColor.withOpacity(0.1) : Colors.transparent,
                                                                      borderRadius: BorderRadius.circular(12),
                                                                      border: Border.all(
                                                                        color: isSelected ? Theme.of(context).primaryColor : Colors.grey[300]!,
                                                                        width: isSelected ? 1.5 : 1.0,
                                                                      ),
                                                                    ),
                                                                    child: Column(
                                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                                      children: [
                                                                        /// ICON
                                                                        isCarTile
                                                                            ? (_selectedCarType != null
                                                                                ? Image.network(
                                                                                    _selectedCarType!['icon'],
                                                                                    height: 30,
                                                                                    errorBuilder: (_, __, ___) => const Icon(Icons.directions_car),
                                                                                  )
                                                                                : const Icon(Icons.directions_car, size: 30))
                                                                            : Image.network(
                                                                                vehicles.first['icon'],
                                                                                height: 30,
                                                                                errorBuilder: (_, __, ___) => const Icon(Icons.directions_car),
                                                                              ),

                                                                        const SizedBox(height: 4),

                                                                        /// TITLE
                                                                        Text(
                                                                          mainCategory,
                                                                          style: TextStyle(
                                                                            fontSize: 12,
                                                                            color: isSelected ? Theme.of(context).primaryColor : textColor,
                                                                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                                                          ),
                                                                          textAlign: TextAlign.center,
                                                                          maxLines: 1,
                                                                          overflow: TextOverflow.ellipsis,
                                                                        ),

                                                                        if (isCarTile) const Icon(Icons.arrow_drop_down, size: 16),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                );
                                                              },
                                                            ),
                                                          ),

                                                          const SizedBox(height: 20),
                                                        ],

                                                        /// --- banner --- ///
                                                        ///
                                                        (_bottom == 0)
                                                            ? true
                                                                ? Container()
                                                                : Container()
                                                            : Container(),
                                                        Expanded(
                                                            child: SingleChildScrollView(
                                                                physics: const BouncingScrollPhysics(),
                                                                child: Column(
                                                                  children: [
                                                                    (addAutoFill.isNotEmpty)
                                                                        ? Column(
                                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                                            children: addAutoFill
                                                                                .asMap()
                                                                                .map((i, value) {
                                                                                  return MapEntry(
                                                                                      i,
                                                                                      (i < 5)
                                                                                          ? Container(
                                                                                              padding: EdgeInsets.fromLTRB(0, media.width * 0.04, 0, media.width * 0.04),
                                                                                              child: Row(
                                                                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                                children: [
                                                                                                  Container(
                                                                                                    height: media.width * 0.1,
                                                                                                    width: media.width * 0.1,
                                                                                                    decoration: BoxDecoration(
                                                                                                      shape: BoxShape.circle,
                                                                                                      color: (isDarkTheme == true) ? textColor.withOpacity(0.3) : Colors.grey[200],
                                                                                                    ),
                                                                                                    child: Icon(
                                                                                                      Icons.access_time,
                                                                                                      color: textColor,
                                                                                                    ),
                                                                                                  ),
                                                                                                  InkWell(
                                                                                                    onTap: () async {
                                                                                                      var val = await geoCodingForLatLng(addAutoFill[i]['place_id']);

                                                                                                      if (_pickaddress == true) {
                                                                                                        setState(() {
                                                                                                          if (addressList.where((element) => element.id == 'pickup').isEmpty) {
                                                                                                            addressList
                                                                                                                .add(AddressList(id: 'pickup', address: addAutoFill[i]['description'], latlng: val));
                                                                                                          } else {
                                                                                                            addressList.firstWhere((element) => element.id == 'pickup').address =
                                                                                                                addAutoFill[i]['description'];
                                                                                                            addressList.firstWhere((element) => element.id == 'pickup').latlng = val;
                                                                                                          }
                                                                                                        });
                                                                                                      } else {
                                                                                                        setState(() {
                                                                                                          if (addressList.where((element) => element.id == 'drop').isEmpty) {
                                                                                                            addressList
                                                                                                                .add(AddressList(id: 'drop', address: addAutoFill[i]['description'], latlng: val));
                                                                                                          } else {
                                                                                                            addressList.firstWhere((element) => element.id == 'drop').address =
                                                                                                                addAutoFill[i]['description'];
                                                                                                            addressList.firstWhere((element) => element.id == 'drop').latlng = val;
                                                                                                          }
                                                                                                        });
                                                                                                        if (addressList.length == 2) {
                                                                                                          navigate();
                                                                                                        }
                                                                                                      }
                                                                                                      setState(() {
                                                                                                        addAutoFill.clear();
                                                                                                        _dropaddress = false;

                                                                                                        if (_pickaddress == true) {
                                                                                                          center = val;
                                                                                                          _controller?.moveCamera(CameraUpdate.newLatLngZoom(val, 14.0));
                                                                                                        }
                                                                                                        _bottom = 0;
                                                                                                      });
                                                                                                    },
                                                                                                    child: SizedBox(
                                                                                                      width: media.width * 0.7,
                                                                                                      child: Text(addAutoFill[i]['description'],
                                                                                                          style: GoogleFonts.roboto(
                                                                                                            fontSize: media.width * twelve,
                                                                                                            color: textColor,
                                                                                                          ),
                                                                                                          maxLines: 2),
                                                                                                    ),
                                                                                                  ),
                                                                                                  (favAddress.length < 4)
                                                                                                      ? InkWell(
                                                                                                          onTap: () async {
                                                                                                            if (favAddress.where((e) => e['pick_address'] == addAutoFill[i]['description']).isEmpty) {
                                                                                                              var val = await geoCodingForLatLng(addAutoFill[i]['place_id']);
                                                                                                              setState(() {
                                                                                                                favSelectedAddress = addAutoFill[i]['description'];
                                                                                                                favLat = val.latitude;
                                                                                                                favLng = val.longitude;
                                                                                                                favAddressAdd = true;
                                                                                                              });
                                                                                                            }
                                                                                                          },
                                                                                                          child: Icon(
                                                                                                            Icons.favorite_outline,
                                                                                                            size: media.width * 0.05,
                                                                                                            color: favAddress
                                                                                                                    .where((element) => element['pick_address'] == addAutoFill[i]['description'])
                                                                                                                    .isNotEmpty
                                                                                                                ? buttonColor
                                                                                                                : (isDarkTheme == true)
                                                                                                                    ? textColor.withOpacity(0.4)
                                                                                                                    : Colors.black,
                                                                                                          ),
                                                                                                        )
                                                                                                      : Container()
                                                                                                ],
                                                                                              ),
                                                                                            )
                                                                                          : Container());
                                                                                })
                                                                                .values
                                                                                .toList(),
                                                                          )
                                                                        : Container(),
                                                                    if (_bottom == 1)
                                                                      SizedBox(
                                                                        height: media.width * 0.05,
                                                                      ),
                                                                    (favAddress.isNotEmpty && _bottom == 1)
                                                                        ? Column(
                                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                                            children: [
                                                                              SizedBox(
                                                                                width: media.width * 0.9,
                                                                                child: Text(
                                                                                  languages["en"][(_pickaddress == true) ? 'text_pick_suggestion' : 'text_drop_suggestion'],
                                                                                  style: GoogleFonts.roboto(
                                                                                    fontSize: media.width * sixteen,
                                                                                    color: textColor,
                                                                                    fontWeight: FontWeight.bold,
                                                                                  ),
                                                                                  textDirection: (languageDirection == 'rtl') ? TextDirection.rtl : TextDirection.ltr,
                                                                                ),
                                                                              ),
                                                                              Column(
                                                                                children: favAddress
                                                                                    .asMap()
                                                                                    .map((i, value) {
                                                                                      return MapEntry(
                                                                                          i,
                                                                                          InkWell(
                                                                                            onTap: () async {
                                                                                              if (_pickaddress == true) {
                                                                                                setState(() {
                                                                                                  addAutoFill.clear();
                                                                                                  if (addressList.where((element) => element.id == 'pickup').isEmpty) {
                                                                                                    addressList.add(AddressList(
                                                                                                        id: 'pickup',
                                                                                                        address: favAddress[i]['pick_address'],
                                                                                                        latlng: LatLng(favAddress[i]['pick_lat'], favAddress[i]['pick_lng'])));
                                                                                                  } else {
                                                                                                    addressList.firstWhere((element) => element.id == 'pickup').address = favAddress[i]['pick_address'];
                                                                                                    addressList.firstWhere((element) => element.id == 'pickup').latlng =
                                                                                                        LatLng(favAddress[i]['pick_lat'], favAddress[i]['pick_lng']);
                                                                                                  }
                                                                                                  _controller?.moveCamera(
                                                                                                      CameraUpdate.newLatLngZoom(LatLng(favAddress[i]['pick_lat'], favAddress[i]['pick_lng']), 14.0));

                                                                                                  _bottom = 0;
                                                                                                });
                                                                                              } else {
                                                                                                setState(() {
                                                                                                  if (addressList.where((element) => element.id == 'drop').isEmpty) {
                                                                                                    addressList.add(AddressList(
                                                                                                        id: 'drop',
                                                                                                        address: favAddress[i]['pick_address'],
                                                                                                        latlng: LatLng(favAddress[i]['pick_lat'], favAddress[i]['pick_lng'])));
                                                                                                  } else {
                                                                                                    addressList.firstWhere((element) => element.id == 'drop').address = favAddress[i]['pick_address'];
                                                                                                    addressList.firstWhere((element) => element.id == 'drop').latlng =
                                                                                                        LatLng(favAddress[i]['pick_lat'], favAddress[i]['pick_lng']);
                                                                                                  }
                                                                                                  addAutoFill.clear();
                                                                                                  _bottom = 0;
                                                                                                });
                                                                                                if (addressList.length == 2) {
                                                                                                  Navigator.push(context, MaterialPageRoute(builder: (context) => BookingConfirmation()));

                                                                                                  dropAddress = favAddress[i]['pick_address'];
                                                                                                }
                                                                                              }
                                                                                            },
                                                                                            child: Container(
                                                                                              width: media.width * 0.9,
                                                                                              padding: EdgeInsets.only(top: media.width * 0.03, bottom: media.width * 0.03),
                                                                                              child: Column(
                                                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                                                children: [
                                                                                                  Text(
                                                                                                    favAddress[i]['address_name'],
                                                                                                    style: GoogleFonts.roboto(fontSize: media.width * fourteen, color: textColor),
                                                                                                  ),
                                                                                                  SizedBox(
                                                                                                    height: media.width * 0.03,
                                                                                                  ),
                                                                                                  Row(
                                                                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                                    children: [
                                                                                                      (favAddress[i]['address_name'] == 'Home')
                                                                                                          ? Image.asset(
                                                                                                              'assets/images/home.png',
                                                                                                              color: textColor,
                                                                                                              width: media.width * 0.075,
                                                                                                            )
                                                                                                          : (favAddress[i]['address_name'] == 'Work')
                                                                                                              ? Image.asset(
                                                                                                                  'assets/images/briefcase.png',
                                                                                                                  color: textColor,
                                                                                                                  width: media.width * 0.075,
                                                                                                                )
                                                                                                              : Image.asset(
                                                                                                                  'assets/images/navigation.png',
                                                                                                                  color: textColor,
                                                                                                                  width: media.width * 0.075,
                                                                                                                ),
                                                                                                      SizedBox(
                                                                                                        width: media.width * 0.8,
                                                                                                        child: Text(
                                                                                                          favAddress[i]['pick_address'],
                                                                                                          style: GoogleFonts.roboto(
                                                                                                            fontSize: media.width * twelve,
                                                                                                            color: textColor,
                                                                                                          ),
                                                                                                        ),
                                                                                                      ),
                                                                                                    ],
                                                                                                  ),
                                                                                                ],
                                                                                              ),
                                                                                            ),
                                                                                          ));
                                                                                    })
                                                                                    .values
                                                                                    .toList(),
                                                                              ),
                                                                            ],
                                                                          )
                                                                        : Container(),
                                                                    if (_bottom == 1)
                                                                      SizedBox(
                                                                        height: media.width * 0.05,
                                                                      ),
                                                                    (_bottom == 1)
                                                                        ? InkWell(
                                                                            onTap: () async {
                                                                              setState(() {
                                                                                addAutoFill.clear();

                                                                                _bottom = 0;
                                                                              });
                                                                              if (_dropaddress == true && addressList.where((element) => element.id == 'pickup').isNotEmpty) {
                                                                                var navigate = await Navigator.push(context, MaterialPageRoute(builder: (context) => const DropLocation()));
                                                                                if (navigate != null) {
                                                                                  if (navigate) {
                                                                                    setState(() {
                                                                                      addressList.removeWhere((element) => element.id == 'drop');
                                                                                    });
                                                                                  }
                                                                                }
                                                                              }
                                                                            },
                                                                            child: Row(
                                                                              mainAxisAlignment: MainAxisAlignment.center,
                                                                              children: [
                                                                                SizedBox(
                                                                                  width: media.width * 0.04,
                                                                                  child: Image.asset(
                                                                                    (_dropaddress == true) ? 'assets/images/dropmarker.png' : 'assets/images/pickupmarker.png',
                                                                                    fit: BoxFit.contain,
                                                                                  ),
                                                                                ),
                                                                                SizedBox(
                                                                                  width: media.width * 0.025,
                                                                                ),
                                                                                Text(
                                                                                  languages["en"]['text_chooseonmap'],
                                                                                  style: GoogleFonts.roboto(
                                                                                    fontSize: media.width * fourteen,
                                                                                    color: const Color(0xff169dc5),
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                            ),
                                                                          )
                                                                        : Container(),
                                                                    SizedBox(
                                                                      height: media.width * 0.15,
                                                                    ),

                                                                    Stack(
                                                                      children: [
                                                                       /* Container(
                                                                          margin: const EdgeInsets.only(top: 100),
                                                                          child: SizedBox(
                                                                            width: media.width,
                                                                            height: media.height * 0.5,
                                                                            child: Opacity(
                                                                              opacity: 0.1,
                                                                              child: Image.asset(
                                                                                'assets/images/ride_for_you_logo.png',
                                                                                fit: BoxFit.contain,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),*/
                                                                        /// --- banner carousel --- ///
                                                                        Container(
                                                                          margin: EdgeInsets.only(bottom: media.width * 0.05),
                                                                          child: bannerUrls.isEmpty
                                                                              ? const SizedBox.shrink()
                                                                              : CarouselSlider(
                                                                            options: CarouselOptions(
                                                                              height: 220,
                                                                              autoPlay: true,
                                                                              enlargeCenterPage: true,
                                                                              viewportFraction: 1.0,
                                                                              autoPlayInterval: const Duration(seconds: 3),
                                                                              autoPlayAnimationDuration: const Duration(milliseconds: 800),
                                                                            ),
                                                                            items: bannerUrls.map((url) {
                                                                              return Builder(
                                                                                builder: (BuildContext context) {
                                                                                  return Container(
                                                                                    margin: EdgeInsets.symmetric(horizontal: media.width * 0.01),
                                                                                    decoration: BoxDecoration(
                                                                                      borderRadius: BorderRadius.circular(10),
                                                                                      boxShadow: [
                                                                                        BoxShadow(
                                                                                          color: Colors.black.withOpacity(0.1),
                                                                                          blurRadius: 5,
                                                                                          spreadRadius: 1,
                                                                                        ),
                                                                                      ],
                                                                                    ),
                                                                                    child: ClipRRect(
                                                                                      borderRadius: BorderRadius.circular(10),
                                                                                      child: Image.network(
                                                                                        url,
                                                                                        fit: BoxFit.cover,
                                                                                        width: double.infinity,
                                                                                        errorBuilder: (context, error, stackTrace) {
                                                                                          return Container(
                                                                                            decoration: BoxDecoration(
                                                                                              color: Colors.grey[300],
                                                                                              borderRadius: BorderRadius.circular(10),
                                                                                            ),
                                                                                            child: Icon(
                                                                                              Icons.image_not_supported,
                                                                                              color: Colors.grey[600],
                                                                                              size: 50,
                                                                                            ),
                                                                                          );
                                                                                        },
                                                                                        loadingBuilder: (context, child, loadingProgress) {
                                                                                          if (loadingProgress == null) return child;
                                                                                          return Container(
                                                                                            decoration: BoxDecoration(
                                                                                              color: Colors.grey[300],
                                                                                              borderRadius: BorderRadius.circular(10),
                                                                                            ),
                                                                                            child: Center(
                                                                                              child: CircularProgressIndicator(
                                                                                                value: loadingProgress.expectedTotalBytes != null
                                                                                                    ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                                                                                    : null,
                                                                                              ),
                                                                                            ),
                                                                                          );
                                                                                        },
                                                                                      ),
                                                                                    ),
                                                                                  );
                                                                                },
                                                                              );
                                                                            }).toList(),
                                                                          ),
                                                                        ),
                                                                        /*Positioned(
                                                                          bottom: media.height * 0.2, // Adjust this value to position the text as needed
                                                                          left: 10, // You can adjust the position based on your preference
                                                                          child: const Text(
                                                                            "#URideforU",
                                                                            style: TextStyle(
                                                                              fontSize: 26,
                                                                              fontWeight: FontWeight.bold,
                                                                              fontStyle: FontStyle.italic,
                                                                              color: Colors.black, // You can change the color to contrast with the image
                                                                            ),
                                                                          ),
                                                                        ),*/
                                                                      ],
                                                                    )

                                                                    // if (userDetails['show_ride_without_destination'].toString() ==
                                                                    //     '1')
                                                                    // Button(
                                                                    //     onTap: () {
                                                                    //       Navigator.push(
                                                                    //           context,
                                                                    //           MaterialPageRoute(
                                                                    //               builder: (context) => BookingConfirmation(
                                                                    //                     type: 2,
                                                                    //                   )));
                                                                    //     },
                                                                    //     text: languages["en"]['text_ridewithout_destination']),
                                                                  ],
                                                                ))),
                                                      ],
                                                    ),
                                                  ),
                                                )),
                                          ],
                                        )
                                      : Container(),
                        ]),
                      ),

                      //add fav address
                      (favAddressAdd == true)
                          ? Positioned(
                              top: 0,
                              child: Container(
                                height: media.height * 1,
                                width: media.width * 1,
                                // color: Colors.transparent.withOpacity(0.6),
                                color: (isDarkTheme == true) ? textColor.withOpacity(0.2) : Colors.transparent.withOpacity(0.6),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: media.width * 0.9,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          Container(
                                            height: media.width * 0.1,
                                            width: media.width * 0.1,
                                            decoration: BoxDecoration(shape: BoxShape.circle, color: page),
                                            child: InkWell(
                                              onTap: () {
                                                setState(() {
                                                  favName = '';
                                                  favAddressAdd = false;
                                                });
                                              },
                                              child: Icon(
                                                Icons.cancel_outlined,
                                                color: textColor,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      height: media.width * 0.05,
                                    ),
                                    Container(
                                      padding: EdgeInsets.all(media.width * 0.05),
                                      width: media.width * 0.9,
                                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: page),
                                      child: Column(
                                        children: [
                                          Text(
                                            languages["en"]['text_saveaddressas'],
                                            style: GoogleFonts.roboto(fontSize: media.width * sixteen, color: textColor, fontWeight: FontWeight.w600),
                                          ),
                                          SizedBox(
                                            height: media.width * 0.025,
                                          ),
                                          Text(
                                            favSelectedAddress,
                                            style: GoogleFonts.roboto(fontSize: media.width * twelve, color: textColor),
                                          ),
                                          SizedBox(
                                            height: media.width * 0.025,
                                          ),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              InkWell(
                                                onTap: () {
                                                  FocusManager.instance.primaryFocus?.unfocus();
                                                  setState(() {
                                                    favName = 'Home';
                                                  });
                                                },
                                                child: Container(
                                                  padding: EdgeInsets.all(media.width * 0.01),
                                                  child: Row(
                                                    children: [
                                                      Container(
                                                        height: media.height * 0.05,
                                                        width: media.width * 0.05,
                                                        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: textColor, width: 1.2)),
                                                        alignment: Alignment.center,
                                                        child: (favName == 'Home')
                                                            ? Container(
                                                                height: media.width * 0.03,
                                                                width: media.width * 0.03,
                                                                decoration: BoxDecoration(
                                                                  shape: BoxShape.circle,
                                                                  color: textColor,
                                                                ),
                                                              )
                                                            : Container(),
                                                      ),
                                                      SizedBox(
                                                        width: media.width * 0.01,
                                                      ),
                                                      Text(
                                                        languages[choosenLanguage]['text_home'],
                                                        style: TextStyle(color: textColor),
                                                      )
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              InkWell(
                                                onTap: () {
                                                  FocusManager.instance.primaryFocus?.unfocus();
                                                  setState(() {
                                                    favName = 'Work';
                                                  });
                                                },
                                                child: Container(
                                                  padding: EdgeInsets.all(media.width * 0.01),
                                                  child: Row(
                                                    children: [
                                                      Container(
                                                        height: media.height * 0.05,
                                                        width: media.width * 0.05,
                                                        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: textColor, width: 1.2)),
                                                        alignment: Alignment.center,
                                                        child: (favName == 'Work')
                                                            ? Container(
                                                                height: media.width * 0.03,
                                                                width: media.width * 0.03,
                                                                decoration: BoxDecoration(
                                                                  shape: BoxShape.circle,
                                                                  color: textColor,
                                                                ),
                                                              )
                                                            : Container(),
                                                      ),
                                                      SizedBox(
                                                        width: media.width * 0.01,
                                                      ),
                                                      Text(
                                                        languages[choosenLanguage]['text_work'],
                                                        style: TextStyle(color: textColor),
                                                      )
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              InkWell(
                                                onTap: () {
                                                  FocusManager.instance.primaryFocus?.unfocus();
                                                  setState(() {
                                                    favName = 'Others';
                                                  });
                                                },
                                                child: Container(
                                                  padding: EdgeInsets.all(media.width * 0.01),
                                                  child: Row(
                                                    children: [
                                                      Container(
                                                        height: media.height * 0.05,
                                                        width: media.width * 0.05,
                                                        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: textColor, width: 1.2)),
                                                        alignment: Alignment.center,
                                                        child: (favName == 'Others')
                                                            ? Container(
                                                                height: media.width * 0.03,
                                                                width: media.width * 0.03,
                                                                decoration: BoxDecoration(
                                                                  shape: BoxShape.circle,
                                                                  color: textColor,
                                                                ),
                                                              )
                                                            : Container(),
                                                      ),
                                                      SizedBox(
                                                        width: media.width * 0.01,
                                                      ),
                                                      Text(
                                                        languages[choosenLanguage]['text_others'],
                                                        style: TextStyle(color: textColor),
                                                      )
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          (favName == 'Others')
                                              ? Container(
                                                  padding: EdgeInsets.all(media.width * 0.025),
                                                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: borderLines, width: 1.2)),
                                                  child: TextField(
                                                    decoration: InputDecoration(
                                                        border: InputBorder.none,
                                                        hintText: languages[choosenLanguage]['text_enterfavname'],
                                                        hintStyle: GoogleFonts.roboto(fontSize: media.width * twelve, color: (isDarkTheme == true) ? textColor.withOpacity(0.4) : hintColor)),
                                                    style: GoogleFonts.roboto(color: textColor),
                                                    maxLines: 1,
                                                    onChanged: (val) {
                                                      setState(() {
                                                        favNameText = val;
                                                      });
                                                    },
                                                  ),
                                                )
                                              : Container(),
                                          SizedBox(
                                            height: media.width * 0.05,
                                          ),
                                          Button(
                                              onTap: () async {
                                                if (favName == 'Others' && favNameText != '') {
                                                  setState(() {
                                                    _loading = true;
                                                  });
                                                  var val = await addFavLocation(favLat, favLng, favSelectedAddress, favNameText);
                                                  if (val == 'logout') {
                                                    navigateLogout();
                                                  }
                                                  setState(() {
                                                    _loading = false;
                                                    if (val == true) {
                                                      favLat = '';
                                                      favLng = '';
                                                      favSelectedAddress = '';
                                                      favName = 'Home';
                                                      favNameText = '';
                                                      favAddressAdd = false;
                                                    }
                                                  });
                                                } else if (favName == 'Home' || favName == 'Work') {
                                                  setState(() {
                                                    _loading = true;
                                                  });
                                                  var val = await addFavLocation(favLat, favLng, favSelectedAddress, favName);
                                                  if (val == 'logout') {
                                                    navigateLogout();
                                                  }
                                                  setState(() {
                                                    _loading = false;
                                                    if (val == true) {
                                                      favLat = '';
                                                      favLng = '';
                                                      favName = 'Home';
                                                      favSelectedAddress = '';
                                                      favNameText = '';
                                                      favAddressAdd = false;
                                                    }
                                                  });
                                                }
                                              },
                                              text: languages["en"]['text_confirm'])
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ))
                          : Container(),

                      //driver cancelled request
                      (requestCancelledByDriver == true)
                          ? Positioned(
                              top: 0,
                              child: Container(
                                height: media.height * 1,
                                width: media.width * 1,
                                color: Colors.transparent.withOpacity(0.6),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: media.width * 0.9,
                                      padding: EdgeInsets.all(media.width * 0.05),
                                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: page),
                                      child: Column(
                                        children: [
                                          Text(
                                            languages["en"]['text_drivercancelled'],
                                            style: GoogleFonts.roboto(fontSize: media.width * fourteen, fontWeight: FontWeight.w600, color: textColor),
                                          ),
                                          SizedBox(
                                            height: media.width * 0.05,
                                          ),
                                          Button(
                                              onTap: () {
                                                setState(() {
                                                  requestCancelledByDriver = false;
                                                  userRequestData = {};
                                                });
                                              },
                                              text: languages["en"]['text_ok'])
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ))
                          : Container(),

                      //user cancelled request
                      (cancelRequestByUser == true)
                          ? Positioned(
                              top: 0,
                              child: Container(
                                height: media.height * 1,
                                width: media.width * 1,
                                color: Colors.transparent.withOpacity(0.6),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: media.width * 0.9,
                                      padding: EdgeInsets.all(media.width * 0.05),
                                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: page),
                                      child: Column(
                                        children: [
                                          Text(
                                            languages["en"]['text_cancelsuccess'],
                                            style: GoogleFonts.roboto(fontSize: media.width * fourteen, fontWeight: FontWeight.w600, color: textColor),
                                          ),
                                          SizedBox(
                                            height: media.width * 0.05,
                                          ),
                                          Button(
                                              onTap: () {
                                                setState(() {
                                                  cancelRequestByUser = false;
                                                  userRequestData = {};
                                                });
                                              },
                                              text: languages["en"]['text_ok'])
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ))
                          : Container(),

                      //delete account
                      (deleteAccount == true)
                          ? Positioned(
                              top: 0,
                              child: Container(
                                height: media.height * 1,
                                width: media.width * 1,
                                color: (isDarkTheme == true) ? textColor.withOpacity(0.2) : Colors.transparent.withOpacity(0.6),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: media.width * 0.9,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          Container(
                                              height: media.height * 0.1,
                                              width: media.width * 0.1,
                                              decoration: BoxDecoration(shape: BoxShape.circle, color: page),
                                              child: InkWell(
                                                  onTap: () {
                                                    setState(() {
                                                      deleteAccount = false;
                                                    });
                                                  },
                                                  child: Icon(
                                                    Icons.cancel_outlined,
                                                    color: textColor,
                                                  ))),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: EdgeInsets.all(media.width * 0.05),
                                      width: media.width * 0.9,
                                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: page),
                                      child: Column(
                                        children: [
                                          Text(
                                            languages["en"]['text_delete_confirm'],
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.roboto(fontSize: media.width * sixteen, color: textColor, fontWeight: FontWeight.w600),
                                          ),
                                          SizedBox(
                                            height: media.width * 0.05,
                                          ),
                                          Button(
                                              onTap: () async {
                                                setState(() {
                                                  deleteAccount = false;
                                                  _loading = true;
                                                });
                                                var result = await userDelete();
                                                if (result == 'success') {
                                                  setState(() {
                                                    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const Login()), (route) => false);
                                                    userDetails.clear();
                                                  });
                                                } else if (result == 'logout') {
                                                  navigateLogout();
                                                } else {
                                                  setState(() {
                                                    _loading = false;
                                                    deleteAccount = true;
                                                  });
                                                }
                                                setState(() {
                                                  _loading = false;
                                                });
                                              },
                                              text: languages["en"]['text_confirm'])
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ))
                          : Container(),

                      //logout
                      (logout == true)
                          ? Positioned(
                              top: 0,
                              child: Container(
                                height: media.height * 1,
                                width: media.width * 1,
                                // color: Colors.transparent.withOpacity(0.6),
                                color: (isDarkTheme == true) ? textColor.withOpacity(0.2) : Colors.transparent.withOpacity(0.6),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: media.width * 0.9,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          Container(
                                              height: media.height * 0.1,
                                              width: media.width * 0.1,
                                              decoration: BoxDecoration(shape: BoxShape.circle, color: page),
                                              child: InkWell(
                                                  onTap: () {
                                                    setState(() {
                                                      logout = false;
                                                    });
                                                  },
                                                  child: Icon(
                                                    Icons.cancel_outlined,
                                                    color: textColor,
                                                  ))),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: EdgeInsets.all(media.width * 0.05),
                                      width: media.width * 0.9,
                                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: page),
                                      child: Column(
                                        children: [
                                          Text(
                                            languages["en"]['text_confirmlogout'],
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.roboto(fontSize: media.width * sixteen, color: textColor, fontWeight: FontWeight.w600),
                                          ),
                                          SizedBox(
                                            height: media.width * 0.05,
                                          ),
                                          Button(
                                              onTap: () async {
                                                setState(() {
                                                  logout = false;
                                                  _loading = true;
                                                });
                                                var result = await userLogout();
                                                if (result == 'success') {
                                                  setState(() {
                                                    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const Login()), (route) => false);
                                                    userDetails.clear();
                                                  });
                                                } else {
                                                  setState(() {
                                                    _loading = false;
                                                    logout = true;
                                                  });
                                                }
                                                setState(() {
                                                  _loading = false;
                                                });
                                              },
                                              text: languages["en"]['text_confirm'])
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ))
                          : Container(),
                      (_locationDenied == true)
                          ? Positioned(
                              child: Container(
                              height: media.height * 1,
                              width: media.width * 1,
                              color: Colors.transparent.withOpacity(0.6),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: media.width * 0.9,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        InkWell(
                                          onTap: () {
                                            setState(() {
                                              _locationDenied = false;
                                            });
                                          },
                                          child: Container(
                                            height: media.height * 0.05,
                                            width: media.height * 0.05,
                                            decoration: BoxDecoration(
                                              color: page,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(Icons.cancel, color: buttonColor),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: media.width * 0.025),
                                  Container(
                                    padding: EdgeInsets.all(media.width * 0.05),
                                    width: media.width * 0.9,
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12), color: page, boxShadow: [BoxShadow(blurRadius: 2.0, spreadRadius: 2.0, color: Colors.black.withOpacity(0.2))]),
                                    child: Column(
                                      children: [
                                        SizedBox(
                                            width: media.width * 0.8,
                                            child: Text(
                                              languages["en"]['text_open_loc_settings'],
                                              style: GoogleFonts.roboto(fontSize: media.width * sixteen, color: textColor, fontWeight: FontWeight.w600),
                                            )),
                                        SizedBox(height: media.width * 0.05),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            InkWell(
                                                onTap: () async {
                                                  await perm.openAppSettings();
                                                },
                                                child: Text(
                                                  languages["en"]['text_open_settings'],
                                                  style: GoogleFonts.roboto(fontSize: media.width * sixteen, color: buttonColor, fontWeight: FontWeight.w600),
                                                )),
                                            InkWell(
                                                onTap: () async {
                                                  setState(() {
                                                    _locationDenied = false;
                                                    _loading = true;
                                                  });

                                                  getLocs();
                                                },
                                                child: Text(
                                                  languages["en"]['text_done'],
                                                  style: GoogleFonts.roboto(fontSize: media.width * sixteen, color: buttonColor, fontWeight: FontWeight.w600),
                                                ))
                                          ],
                                        )
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ))
                          : Container(),

                      (updateAvailable == true)
                          ? Positioned(
                              top: 0,
                              child: Container(
                                height: media.height * 1,
                                width: media.width * 1,
                                color: Colors.transparent.withOpacity(0.6),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                        width: media.width * 0.9,
                                        padding: EdgeInsets.all(media.width * 0.05),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(12),
                                          color: page,
                                        ),
                                        child: Column(
                                          children: [
                                            SizedBox(
                                                width: media.width * 0.8,
                                                child: Text(
                                                  languages["en"]['text_update_available'],
                                                  style: GoogleFonts.roboto(fontSize: media.width * sixteen, fontWeight: FontWeight.w600),
                                                )),
                                            SizedBox(
                                              height: media.width * 0.05,
                                            ),
                                            Button(
                                                onTap: () async {
                                                  if (platform == TargetPlatform.android) {
                                                    openBrowser('https://play.google.com/store/apps/details?id=${package.packageName}');
                                                  } else {
                                                    setState(() {
                                                      _loading = true;
                                                    });
                                                    var response = await http.get(Uri.parse('http://itunes.apple.com/lookup?bundleId=${package.packageName}'));
                                                    if (response.statusCode == 200) {
                                                      openBrowser(jsonDecode(response.body)['results'][0]['trackViewUrl']);

                                                      // printWrapped(jsonDecode(response.body)['results'][0]['trackViewUrl']);
                                                    }

                                                    setState(() {
                                                      _loading = false;
                                                    });
                                                  }
                                                },
                                                text: 'Update')
                                          ],
                                        ))
                                  ],
                                ),
                              ))
                          : Container(),

                      //loader
                      (_loading == true || state == '') ? const Positioned(top: 0, child: Loading()) : Container(),
                      (internet == false)
                          ? Positioned(
                              top: 0,
                              child: NoInternet(
                                onTap: () {
                                  setState(() {
                                    internetTrue();
                                    getUserDetails();
                                  });
                                },
                              ))
                          : Container()
                    ],
                  ),
                ),
              );
            }),
      ),
    );
  }

  double getBearing(LatLng begin, LatLng end) {
    double lat = (begin.latitude - end.latitude).abs();

    double lng = (begin.longitude - end.longitude).abs();

    if (begin.latitude < end.latitude && begin.longitude < end.longitude) {
      return vector.degrees(atan(lng / lat));
    } else if (begin.latitude >= end.latitude && begin.longitude < end.longitude) {
      return (90 - vector.degrees(atan(lng / lat))) + 90;
    } else if (begin.latitude >= end.latitude && begin.longitude >= end.longitude) {
      return vector.degrees(atan(lng / lat)) + 180;
    } else if (begin.latitude < end.latitude && begin.longitude >= end.longitude) {
      return (90 - vector.degrees(atan(lng / lat))) + 270;
    }

    return -1;
  }

  animateCar(
      double fromLat, //Starting latitude

      double fromLong, //Starting longitude

      double toLat, //Ending latitude

      double toLong, //Ending longitude

      StreamSink<List<Marker>> mapMarkerSink, //Stream build of map to update the UI

      TickerProvider provider, //Ticker provider of the widget. This is used for animation

      GoogleMapController controller, //Google map controller of our widget

      markerid,
      markerBearing,
      icon) async {
    // Calculate velocity for smoother prediction
    double latVelocity = (toLat - fromLat) / 0.5; // velocity in lat/second
    double lngVelocity = (toLong - fromLong) / 0.5; // velocity in lng/second
    final double bearing = getBearing(LatLng(fromLat, fromLong), LatLng(toLat, toLong));

    myBearings[markerBearing.toString()] = bearing;

    var carMarker = Marker(markerId: MarkerId(markerid), position: LatLng(fromLat, fromLong), icon: icon, anchor: const Offset(0.5, 0.5), flat: true, draggable: false);

    myMarkers.add(carMarker);

    mapMarkerSink.add(Set<Marker>.from(myMarkers).toList());

    Tween<double> tween = Tween(begin: 0, end: 1);

    _animation = tween.animate(CurvedAnimation(
      parent: animationController,
      curve: Curves.easeInOut,
    ))
      ..addListener(() async {
        myMarkers.removeWhere((element) => element.markerId == MarkerId(markerid));

        final v = _animation!.value;

        double lng = v * toLong + (1 - v) * fromLong;

        double lat = v * toLat + (1 - v) * fromLat;

        LatLng newPos = LatLng(lat, lng);

        //New marker location

        carMarker = Marker(markerId: MarkerId(markerid), position: newPos, icon: icon, anchor: const Offset(0.5, 0.5), flat: true, rotation: bearing, draggable: false);

        //Adding new marker to our list and updating the google map UI.

        myMarkers.add(carMarker);

        mapMarkerSink.add(Set<Marker>.from(myMarkers).toList());
      });

    //Starting the animation

    animationController.forward();
  }
}

class Debouncer {
  final int milliseconds;
  dynamic action;
  dynamic _timer;

  Debouncer({required this.milliseconds});

  run(VoidCallback action) {
    if (null != _timer) {
      _timer.cancel();
    }
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }
}
