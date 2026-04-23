import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:ride_for_u_user/functions/functions.dart';
import 'package:ride_for_u_user/pages/NavigatorPages/walletpage.dart';
import 'package:ride_for_u_user/pages/loadingPage/loading.dart';
import 'package:ride_for_u_user/pages/login/login.dart';
import 'package:ride_for_u_user/pages/noInternet/noInternet.dart';
import 'package:ride_for_u_user/styles/styles.dart';
import 'package:ride_for_u_user/translations/translation.dart';
import 'package:ride_for_u_user/widgets/widgets.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

// ignore: must_be_immutable
class RazorPayPage extends StatefulWidget {
  dynamic from;
  RazorPayPage({this.from, Key? key}) : super(key: key);

  @override
  State<RazorPayPage> createState() => _RazorPayPageState();
}

class _RazorPayPageState extends State<RazorPayPage> {
  bool _isLoading = true;
  bool _success = false;
  bool _failed = false;
  dynamic _razorpay;

  @override
  void initState() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    payMoney();
    super.initState();
  }

  void navigateLogout() {
    Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const Login()),
        (route) => false);
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    dynamic val;
    if (widget.from == '1') {
      val = await payMoneyStripe(response.paymentId);
      if (val == 'logout') {
        navigateLogout();
      }
    } else {
      val = await addMoneyRazorpay(addMoney, response.paymentId);
      if (val == 'logout') {
        navigateLogout();
      }
    }
    if (val == 'success') {
      if (mounted) {
        setState(() {
          _success = true;
          _isLoading = false;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _failed = true;
          _isLoading = false;
        });
      }
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    setState(() {
      _failed = true;
      _isLoading = false;
    });
  }

  void _handleExternalWallet(ExternalWalletResponse response) {}

  //payment gateway code
  Future<void> payMoney() async {
    // The URL to which you are sending the request
    final url = Uri.parse('https://api.razorpay.com/v1/orders');

    // Your Razorpay Key ID and Key Secret
    final String keyId = 'rzp_live_w7PReeNoGHcNo4';
    final String keySecret = 'Rp0rEGQjm4ZLVLIwjpxqzT01';

    // Encode credentials to base64 for Basic Authentication
    String basicAuth = 'Basic ${base64Encode(utf8.encode('$keyId:$keySecret'))}';

    // The JSON body you want to send
    final body = jsonEncode({
      'currency': 'INR',
      'amount': addMoney * 100,
      'receipt': 'RideForU',
      'notes': {
        'payment': 'RideForU Payment',
      },
    });

    // Making the POST request
    final response = await http.post(
      url,
      headers: {
        'Authorization': basicAuth,
        'Content-Type': 'application/json',
      },
      body: body,
    );

    // Checking the response status
    if (response.statusCode == 200) {
      print('Order created successfully');
      print('Response body: ${response.body}');
      print('Response body id: ${jsonDecode(response.body)["id"]}');
      var options = {
        'key': keyId,
        'amount': addMoney * 100,
        'name': userDetails['name'],
        'order_id': jsonDecode(response.body)["id"], // Generated order_id using Orders API
        'description': 'desc',
        'prefill': {
          'contact': userDetails['mobile'],
          'email': userDetails['email']
        }
      };
      await _razorpay.open(options);
    } else {
      print('Failed to create order. Status: ${response.statusCode}');
      print('Response body: ${response.body}');
    }

  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: Material(
        child: ValueListenableBuilder(
            valueListenable: valueNotifierHome.value,
            builder: (context, value, child) {
              return Directionality(
                textDirection: (languageDirection == 'rtl')
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: Stack(
                  children: [
                    Container(
                      padding: EdgeInsets.fromLTRB(media.width * 0.05,
                          media.width * 0.05, media.width * 0.05, 0),
                      height: media.height * 1,
                      width: media.width * 1,
                      color: page,
                      child: Column(
                        children: [
                          SizedBox(height: MediaQuery.of(context).padding.top),
                          Stack(
                            children: [
                              Container(
                                padding:
                                    EdgeInsets.only(bottom: media.width * 0.05),
                                width: media.width * 0.9,
                                alignment: Alignment.center,
                                child: Text(
                                  languages["en"]['text_addmoney'],
                                  style: GoogleFonts.roboto(
                                      color: textColor,
                                      fontSize: media.width * sixteen,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              Positioned(
                                  child: InkWell(
                                      onTap: () {
                                        Navigator.pop(context, true);
                                      },
                                      child: Icon(Icons.arrow_back,
                                          color: textColor)))
                            ],
                          ),
                          SizedBox(
                            height: media.width * 0.05,
                          ),
                        ],
                      ),
                    ),
                    //payment failed
                    (_failed == true)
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
                                    padding: EdgeInsets.all(media.width * 0.05),
                                    width: media.width * 0.9,
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        color: page),
                                    child: Column(
                                      children: [
                                        Text(
                                          languages["en"]
                                              ['text_somethingwentwrong'],
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.roboto(
                                              fontSize: media.width * sixteen,
                                              color: textColor,
                                              fontWeight: FontWeight.w600),
                                        ),
                                        SizedBox(
                                          height: media.width * 0.05,
                                        ),
                                        Button(
                                            onTap: () async {
                                              setState(() {
                                                _failed = false;
                                              });
                                              Navigator.pop(context, true);
                                            },
                                            text: languages["en"]
                                                ['text_ok'])
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ))
                        : Container(),

                    //payment success
                    (_success == true)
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
                                    padding: EdgeInsets.all(media.width * 0.05),
                                    width: media.width * 0.9,
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        color: page),
                                    child: Column(
                                      children: [
                                        Text(
                                          languages["en"]
                                              ['text_paymentsuccess'],
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.roboto(
                                              fontSize: media.width * sixteen,
                                              color: textColor,
                                              fontWeight: FontWeight.w600),
                                        ),
                                        SizedBox(
                                          height: media.width * 0.05,
                                        ),
                                        Button(
                                            onTap: () async {
                                              setState(() {
                                                _success = false;

                                                Navigator.pop(context, true);
                                              });
                                            },
                                            text: languages["en"]
                                                ['text_ok'])
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ))
                        : Container(),

                    //no internet
                    (internet == false)
                        ? Positioned(
                            top: 0,
                            child: NoInternet(
                              onTap: () {
                                setState(() {
                                  internetTrue();
                                  _isLoading = true;
                                });
                              },
                            ))
                        : Container(),

                    //loader
                    (_isLoading == true)
                        ? const Positioned(top: 0, child: Loading())
                        : Container()
                  ],
                ),
              );
            }),
      ),
    );
  }
}
