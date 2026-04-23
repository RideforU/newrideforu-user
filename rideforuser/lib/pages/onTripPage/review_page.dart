import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ride_for_u_user/functions/functions.dart';
import 'package:ride_for_u_user/pages/loadingPage/loading.dart';
import 'package:ride_for_u_user/pages/onTripPage/map_page.dart';
import 'package:ride_for_u_user/styles/styles.dart';
import 'package:ride_for_u_user/translations/translation.dart';

class Review extends StatefulWidget {
  const Review({Key? key}) : super(key: key);

  @override
  State<Review> createState() => _ReviewState();
}

double review = 0.0;
String feedback = '';

class _ReviewState extends State<Review> {
  bool _loading = false;

  @override
  void initState() {
    review = 0.0;
    super.initState();
  }

  //navigate
  void navigate() {
    Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const Maps()),
        (route) => false);
  }

  final TextEditingController _textEditingController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    return Material(
      child: Directionality(
        textDirection: (languageDirection == 'rtl')
            ? TextDirection.rtl
            : TextDirection.ltr,
        child: Stack(
          children: [
            Container(
              height: media.height * 1,
              width: media.width * 1,
              padding: EdgeInsets.all(media.width * 0.05),
              color: page,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: media.height * 0.05,
                    ),
                    Container(
                      height: media.width * 0.3,
                      width: media.width * 0.3,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xff0BB9E3),
                            width: 1.2,
                          ),
                          image: DecorationImage(
                              image: NetworkImage(
                                  userRequestData['driverDetail']['data']
                                      ['profile_picture']),
                              fit: BoxFit.cover)),
                    ),
                    SizedBox(
                      height: media.height * 0.02,
                    ),
                    Text(
                      userRequestData['driverDetail']['data']['name'],
                      style: GoogleFonts.roboto(
                          fontSize: media.width * twenty, color: textColor),
                    ),
                    SizedBox(
                      height: media.height * 0.02,
                    ),
                    //stars
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        InkWell(
                            onTap: () {
                              setState(() {
                                review = 1.0;
                              });
                            },
                            child: Icon(
                              Icons.star,
                              size: media.width * 0.1,
                              color: (review >= 1) ? buttonColor : Colors.grey,
                            )),
                        SizedBox(
                          width: media.width * 0.02,
                        ),
                        InkWell(
                            onTap: () {
                              setState(() {
                                review = 2.0;
                              });
                            },
                            child: Icon(
                              Icons.star,
                              size: media.width * 0.1,
                              color: (review >= 2) ? buttonColor : Colors.grey,
                            )),
                        SizedBox(
                          width: media.width * 0.02,
                        ),
                        InkWell(
                            onTap: () {
                              setState(() {
                                review = 3.0;
                              });
                            },
                            child: Icon(
                              Icons.star,
                              size: media.width * 0.1,
                              color: (review >= 3) ? buttonColor : Colors.grey,
                            )),
                        SizedBox(
                          width: media.width * 0.02,
                        ),
                        InkWell(
                            onTap: () {
                              setState(() {
                                review = 4.0;
                              });
                            },
                            child: Icon(
                              Icons.star,
                              size: media.width * 0.1,
                              color: (review >= 4) ? buttonColor : Colors.grey,
                            )),
                        SizedBox(
                          width: media.width * 0.02,
                        ),
                        InkWell(
                            onTap: () {
                              setState(() {
                                review = 5.0;
                              });
                            },
                            child: Icon(
                              Icons.star,
                              size: media.width * 0.1,
                              color: (review == 5) ? buttonColor : Colors.grey,
                            ))
                      ],
                    ),
                    SizedBox(
                      height: media.height * 0.05,
                    ),
                    // OPTION 1
                    InkWell(
                      onTap: () async {
                        setState(() {
                          feedback = "Quick trip, no hassle!";
                        });
                        if (review >= 1.0) {
                          setState(() {
                            _loading = true;
                          });
                          var result = await userRating();

                          if (result == true) {
                            navigate();
                            _loading = false;
                          } else {
                            setState(() {
                              _loading = false;
                            });
                          }
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: const Color(0xff0BB9E3),
                            width: 2.0,
                          ),
                        ),
                        child: Center(
                          child: TextField(
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.black,
                            ),
                            readOnly: true,
                            enabled: false,
                            textDirection: (choosenLanguage == 'iw' ||
                                    choosenLanguage == 'ur' ||
                                    choosenLanguage == 'ar')
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                            decoration: InputDecoration(
                                alignLabelWithHint: true,
                                labelText: "Quick trip, no hassle!",
                                labelStyle: TextStyle(
                                    color: Colors.black,
                                    fontSize: media.width * sixteen),
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(30),
                                    gapPadding: 1),
                                isDense: true),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: media.width * 0.02,
                    ),
                    // OPTION 2
                    InkWell(
                      onTap: () async {
                        setState(() {
                          feedback = "Friendly driver, seamless ride.";
                        });
                        if (review >= 1.0) {
                          setState(() {
                            _loading = true;
                          });
                          var result = await userRating();

                          if (result == true) {
                            navigate();
                            _loading = false;
                          } else {
                            setState(() {
                              _loading = false;
                            });
                          }
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: const Color(0xff0BB9E3),
                            width: 2.0,
                          ),
                        ),
                        child: TextField(
                          style: const TextStyle(
                            color: Colors.black,
                          ),
                          readOnly: true,
                          enabled: false,
                          textDirection: (choosenLanguage == 'iw' ||
                                  choosenLanguage == 'ur' ||
                                  choosenLanguage == 'ar')
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                          decoration: InputDecoration(
                              labelStyle: TextStyle(
                                  color: Colors.black,
                                  fontSize: media.width * sixteen),
                              labelText: "Friendly driver, seamless ride.",
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  gapPadding: 1),
                              isDense: true),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: media.width * 0.02,
                    ),
                    // OPTION 3
                    InkWell(
                      onTap: () async {
                        setState(() {
                          feedback = "On time and professional.";
                        });
                        if (review >= 1.0) {
                          setState(() {
                            _loading = true;
                          });
                          var result = await userRating();

                          if (result == true) {
                            navigate();
                            _loading = false;
                          } else {
                            setState(() {
                              _loading = false;
                            });
                          }
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: const Color(0xff0BB9E3),
                            width: 2.0,
                          ),
                        ),
                        child: TextField(
                          style: const TextStyle(
                            color: Colors.black,
                          ),
                          readOnly: true,
                          enabled: false,
                          textDirection: (choosenLanguage == 'iw' ||
                                  choosenLanguage == 'ur' ||
                                  choosenLanguage == 'ar')
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                          decoration: InputDecoration(
                              labelStyle: TextStyle(
                                  color: Colors.black,
                                  fontSize: media.width * sixteen),
                              labelText: "On time and professional",
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  gapPadding: 1),
                              isDense: true),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: media.width * 0.02,
                    ),
                    // OPTION 4
                    InkWell(
                      onTap: () async {
                        setState(() {
                          feedback = "Great value for money!";
                        });
                        if (review >= 1.0) {
                          setState(() {
                            _loading = true;
                          });
                          var result = await userRating();

                          if (result == true) {
                            navigate();
                            _loading = false;
                          } else {
                            setState(() {
                              _loading = false;
                            });
                          }
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: const Color(0xff0BB9E3),
                            width: 2.0,
                          ),
                        ),
                        child: TextField(
                          style: const TextStyle(
                            color: Colors.black,
                          ),
                          readOnly: true,
                          enabled: false,
                          textDirection: (choosenLanguage == 'iw' ||
                                  choosenLanguage == 'ur' ||
                                  choosenLanguage == 'ar')
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                          decoration: InputDecoration(
                              labelStyle: TextStyle(
                                  color: Colors.black,
                                  fontSize: media.width * sixteen),
                              labelText: "Great value for money!",
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  gapPadding: 1),
                              isDense: true),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: media.width * 0.02,
                    ),
                    // OPTION 5
                    InkWell(
                      onTap: () async {
                        setState(() {
                          feedback = "Comfortable and clean ride.";
                        });
                        if (review >= 1.0) {
                          setState(() {
                            _loading = true;
                          });
                          var result = await userRating();

                          if (result == true) {
                            navigate();
                            _loading = false;
                          } else {
                            setState(() {
                              _loading = false;
                            });
                          }
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: const Color(0xff0BB9E3),
                            width: 2.0,
                          ),
                        ),
                        child: TextField(
                          style: const TextStyle(
                            color: Colors.black,
                          ),
                          readOnly: true,
                          enabled: false,
                          textDirection: (choosenLanguage == 'iw' ||
                                  choosenLanguage == 'ur' ||
                                  choosenLanguage == 'ar')
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                          decoration: InputDecoration(
                              labelStyle: TextStyle(
                                  color: Colors.black,
                                  fontSize: media.width * sixteen),
                              labelText: "Comfortable and clean ride.",
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30),
                                  gapPadding: 1),
                              isDense: true),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: media.width * 0.02,
                    ),
                    // OTHER
                    InkWell(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: const Text('Feedback'),
                              content: TextField(
                                maxLines: 5,
                                controller: _textEditingController,
                                decoration: const InputDecoration(
                                    hintText: 'Enter your feedback'),
                              ),
                              actions: [
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xff0BB9E3),
                                  ),
                                  child: const Text('Cancel'),
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xff0BB9E3),
                                  ),
                                  child: const Text('OK'),
                                  onPressed: () async {
                                    String enteredText =
                                        _textEditingController.text;
                                    Navigator.of(context).pop(enteredText);
                                    if (review >= 1.0) {
                                      setState(() {
                                        _loading = true;
                                      });
                                      var result = await userRating();

                                      if (result == true) {
                                        navigate();
                                        _loading = false;
                                      } else {
                                        setState(() {
                                          _loading = false;
                                        });
                                      }
                                    }
                                  },
                                ),
                              ],
                            );
                          },
                        ).then((enteredText) {
                          if (enteredText != null) {
                            // Process the entered text here
                            setState(() {
                              feedback = enteredText;
                            });
                          }
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: const Color(0xff0BB9E3),
                            width: 2.0,
                          ),
                        ),
                        child: TextField(
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.black,
                          ),
                          readOnly: true,
                          enabled: false,
                          textDirection: (choosenLanguage == 'iw' ||
                                  choosenLanguage == 'ur' ||
                                  choosenLanguage == 'ar')
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                          decoration: InputDecoration(
                            labelStyle: TextStyle(
                                color: Colors.black,
                                fontSize: media.width * sixteen),
                            labelText: languages["en"]
                                ['text_others'],
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                gapPadding: 1),
                            isDense: true,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: media.height * 0.05,
                    ),

                    // Button(
                    //     onTap: () async {
                    //       if (review >= 1.0) {
                    //         setState(() {
                    //           _loading = true;
                    //         });
                    //         var result = await userRating();
                    //
                    //         if (result == true) {
                    //           navigate();
                    //           _loading = false;
                    //         } else {
                    //           setState(() {
                    //             _loading = false;
                    //           });
                    //         }
                    //       }
                    //     },
                    //     text: languages["en"]['text_submit'])
                  ],
                ),
              ),
            ),
            //loader
            (_loading == true)
                ? const Positioned(child: Loading())
                : Container()
          ],
        ),
      ),
    );
  }
}
