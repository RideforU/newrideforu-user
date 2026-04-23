import 'dart:convert';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ride_for_u_user/functions/functions.dart';
import 'package:ride_for_u_user/pages/loadingPage/loading.dart';
import 'package:ride_for_u_user/pages/login/login.dart';
import 'package:ride_for_u_user/pages/noInternet/nointernet.dart';
import 'package:ride_for_u_user/styles/styles.dart';
import 'package:ride_for_u_user/translations/translation.dart';
import 'package:ride_for_u_user/widgets/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';

class ReferralPage extends StatefulWidget {
  const ReferralPage({Key? key}) : super(key: key);

  @override
  State<ReferralPage> createState() => _ReferralPageState();
}

class _ReferralPageState extends State<ReferralPage> {
  bool _isLoading = true;
  bool _showToast = false;

  @override
  void initState() {
    getBanner();
    _getReferral();
    super.initState();
  }

//get referral code
  Future<void> _getReferral() async {
    var val = await getReferral();
    if (val == 'logout') {
      navigateLogout();
    }
    await getUrls();
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void navigateLogout() {
    Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const Login()),
        (route) => false);
  }

  var android = '';
  var ios = '';
  String androidPackage = '';
  String iOSBundle = '';

  Future<void> getUrls() async {
    var packageName =
        await FirebaseDatabase.instance.ref().child('user_package_name').get();
    if (packageName.value != null) {
      androidPackage = packageName.value.toString();
      android = 'https://play.google.com/store/apps/details?id=$androidPackage';
    }
    var bundleId =
        await FirebaseDatabase.instance.ref().child('user_bundle_id').get();
    if (bundleId.value != null) {
      iOSBundle = bundleId.value.toString();
      var response = await http
          .get(Uri.parse('http://itunes.apple.com/lookup?bundleId=$iOSBundle'));
      if (response.statusCode == 200) {
        if (jsonDecode(response.body)['results'].isNotEmpty) {
          ios = jsonDecode(response.body)['results'][0]['trackViewUrl'];
        }
        // printWrapped(jsonDecode(response.body)['results'][0]['trackViewUrl']);
      }
    }
  }

//show toast for copied
  void showToast() {
    setState(() {
      _showToast = true;
    });
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _showToast = false;
      });
    });
  }

  List<String> bannerUrls = [];

  Future<void> getBanner() async {
    try {
      var response = await http.get(
        Uri.parse('${url}api/v1/getSearchBanner'),
        headers: {
          'Authorization': 'Bearer ${bearerToken[0].token}',
          'Content-Type': 'application/json'
        },
      );
      var urls = jsonDecode(response.body)['SearchBanner']['url'];
      bannerUrls = urls.map<String>((url) => "https://rideforu.net/rideforu/public/storage/uploads/system-admin/logo/$url").toList();

      // Debug: Print banner URLs to check validity
      print("Banner URLs:");
      for (int i = 0; i < bannerUrls.length; i++) {
        print("${i + 1}. ${bannerUrls[i]}");
      }

      setState(() {});
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    return Material(
      child: ValueListenableBuilder(
          valueListenable: valueNotifierHome.value,
          builder: (context, value, child) {
            return Directionality(
              textDirection: (languageDirection == 'rtl')
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(media.width * 0.05),
                    height: media.height * 1,
                    width: media.width * 1,
                    color: page,
                    child: (myReferralCode.isNotEmpty)
                        ? Column(
                            children: [
                              Expanded(
                                child: SingleChildScrollView(
                                  child: Column(
                                    children: [
                                    SizedBox(
                                        height:
                                            MediaQuery.of(context).padding.top),
                                    Stack(
                                      children: [
                                        Container(
                                          padding: EdgeInsets.only(
                                              bottom: media.width * 0.05),
                                          width: media.width * 1,
                                          alignment: Alignment.center,
                                          child: Text(
                                            languages["en"]
                                                ['text_enable_referal'],
                                            style: GoogleFonts.roboto(
                                                fontSize: media.width * twenty,
                                                fontWeight: FontWeight.w600,
                                                color: textColor),
                                          ),
                                        ),
                                        Positioned(
                                            child: InkWell(
                                                onTap: () {
                                                  Navigator.pop(context);
                                                },
                                                child: Icon(Icons.arrow_back,
                                                    color: textColor)))
                                      ],
                                    ),
                                    SizedBox(
                                      height: media.width * 0.05,
                                    ),
                                    SizedBox(
                                      width: media.width * 0.9,
                                      height: media.height * 0.16,
                                      child: Image.asset(
                                        'assets/images/referralpage.png',
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                    SizedBox(
                                      height: media.width * 0.1,
                                    ),
                                    Text(
                                      // myReferralCode[
                                      //     'referral_comission_string'],
                                      "Receive a free ticket to the newest movie when you recommend 30 friends.",
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.roboto(
                                          fontSize: media.width * sixteen,
                                          color: textColor,
                                          fontWeight: FontWeight.w600),
                                    ),
                                    SizedBox(
                                      height: media.width * 0.05,
                                    ),
                                    Text(
                                      // myReferralCode[
                                      //     'referral_comission_string'],
                                      "My referrals: ${userDetails["referral_count"]}",
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.roboto(
                                          fontSize: media.width * sixteen,
                                          color: textColor,
                                          fontWeight: FontWeight.w600),
                                    ),
                                    SizedBox(
                                      height: media.width * 0.05,
                                    ),
                                    Container(
                                        width: media.width * 0.9,
                                        padding:
                                            EdgeInsets.all(media.width * 0.05),
                                        decoration: BoxDecoration(
                                            border: Border.all(
                                                color: borderLines, width: 1.2),
                                            borderRadius:
                                                BorderRadius.circular(12)),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              myReferralCode['refferal_code'],
                                              style: GoogleFonts.roboto(
                                                  fontSize:
                                                      media.width * sixteen,
                                                  color: textColor,
                                                  fontWeight: FontWeight.w600),
                                            ),
                                            InkWell(
                                                onTap: () {
                                                  setState(() {
                                                    Clipboard.setData(ClipboardData(
                                                        text: myReferralCode[
                                                            'refferal_code']));
                                                  });
                                                  showToast();
                                                },
                                                child: Icon(
                                                  Icons.copy,
                                                  color: textColor,
                                                ))
                                          ],
                                        )),
                                    SizedBox(
                                      height: media.width * 0.06,
                                    ),
                                    bannerUrls.isEmpty
                                        ? const Center(child: CircularProgressIndicator())
                                        : CarouselSlider(
                                      options: CarouselOptions(
                                        height: 150,
                                        autoPlay: true,
                                        enlargeCenterPage: true,
                                        viewportFraction: 1.0,
                                      ),
                                      items: bannerUrls.map((url) {
                                        return Builder(
                                          builder: (BuildContext context) {
                                            return Image.network(
                                              url,
                                              fit: BoxFit.fill,
                                              width: double.infinity,
                                            );
                                          },
                                        );
                                      }).toList(),
                                    ),
                                    ],
                                  ),
                                ),
                              ),
                            //  INVITE BUTTON
                              Container(
                                padding: EdgeInsets.only(
                                    top: media.width * 0.05,
                                    bottom: media.width * 0.05),
                                child: Button(
                                    onTap: () async {
                                      if (android != '' && ios != '') {
                                        await Share.share(
                                            // ignore: prefer_interpolation_to_compose_strings
                                            languages["en"]
                                                        ['text_invitation_1']
                                                    .toString()
                                                    .replaceAll(
                                                        '55', package.appName) +
                                                ' ' +
                                                myReferralCode[
                                                    'refferal_code'] +
                                                ' ' +
                                                languages["en"]
                                                    ['text_invitation_2'] +
                                                ' \n\nandroid\n\n' +
                                                android +
                                                '\n\niOS\n\n' +
                                                ios);
                                      } else if (android != '') {
                                        await Share.share(
                                            // ignore: prefer_interpolation_to_compose_strings
                                            languages["en"]
                                                        ['text_invitation_1']
                                                    .toString()
                                                    .replaceAll(
                                                        '55', package.appName) +
                                                ' ' +
                                                myReferralCode[
                                                    'refferal_code'] +
                                                ' ' +
                                                languages["en"]
                                                    ['text_invitation_2'] +
                                                ' \n\nandroid\n\n' +
                                                android);
                                      } else if (ios != '') {
                                        await Share.share(
                                            // ignore: prefer_interpolation_to_compose_strings
                                            languages["en"]
                                                        ['text_invitation_1']
                                                    .toString()
                                                    .replaceAll(
                                                        '55', package.appName) +
                                                ' ' +
                                                myReferralCode[
                                                    'refferal_code'] +
                                                ' ' +
                                                languages["en"]
                                                    ['text_invitation_2'] +
                                                '\n\niOS\n\n' +
                                                ios);
                                      }
                                    },
                                    text: languages["en"]
                                        ['text_invite']),
                              ),
                              Container(
                                padding: EdgeInsets.only(
                                    top: media.width * 0.05,
                                    bottom: media.width * 0.05),
                                child: Button(
                                    onTap: () async {
                                      var response = await http.post(
                                        Uri.parse('${url}api/v1/postRedeemOption'),
                                        body: {'user_id': userDetails['id'].toString()},

                                      );
                                      if (jsonDecode(response.body)['success']!=null && jsonDecode(response.body)['success'] == true) {
                                        debugPrint(response.body);
                                        const snackBar = SnackBar(
                                          content: Text('Redeem Request Sent!'),
                                        );
                                        ScaffoldMessenger.of(context).showSnackBar(snackBar);
                                        showDialog(
                                          context: context,
                                          builder: (BuildContext context) {
                                            return AlertDialog(
                                              title: Text("Alert"),
                                              content: Text('Redeem Request Sent!'),
                                              actions: [
                                                TextButton(
                                                  onPressed: () {
                                                    Navigator.of(context).pop(); // Close the dialog
                                                  },
                                                  child: Text("OK"),
                                                ),
                                              ],
                                            );
                                          },
                                        );
                                      } else {
                                        debugPrint(response.body);
                                        print("asdfsdfsdfsdfsdf");
                                        showDialog(
                                          context: context,
                                          builder: (BuildContext context) {
                                            return AlertDialog(
                                              title: Text("Alert"),
                                              content: Text(jsonDecode(response.body)['massage']),
                                              actions: [
                                                TextButton(
                                                  onPressed: () {
                                                    Navigator.of(context).pop(); // Close the dialog
                                                  },
                                                  child: Text("OK"),
                                                ),
                                              ],
                                            );
                                          },
                                        );

                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              jsonDecode(response.body)['massage'],
                                              style: TextStyle(color: Colors.black), // Set text color to black
                                            ),
                                            backgroundColor: Colors.white, // Change background to white for contrast
                                          ),
                                        );

                                      }
                                    },
                                    text: "Redeem"),
                              )
                            ],
                          )
                        : Container(),
                  ),
                  (internet == false)
                      ? Positioned(
                          top: 0,
                          child: NoInternet(
                            onTap: () {
                              setState(() {
                                internetTrue();
                                _isLoading = true;
                                getReferral();
                              });
                            },
                          ))
                      : Container(),

                  //loader
                  (_isLoading == true)
                      ? const Positioned(top: 0, child: Loading())
                      : Container(),

                  //display toast
                  (_showToast == true)
                      ? Positioned(
                          bottom: media.height * 0.2,
                          child: Container(
                            padding: EdgeInsets.all(media.width * 0.025),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: (isDarkTheme == true)
                                    ? textColor.withOpacity(0.4)
                                    : Colors.transparent.withOpacity(0.6)),
                            child: Text(
                              languages["en"]['text_code_copied'],
                              style: GoogleFonts.roboto(
                                  fontSize: media.width * twelve,
                                  color: Colors.white),
                            ),
                          ))
                      : Container()
                ],
              ),
            );
          }),
    );
  }
}
