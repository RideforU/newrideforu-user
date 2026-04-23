import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ride_for_u_user/functions/functions.dart';
import 'package:ride_for_u_user/pages/loadingPage/loading.dart';
import 'package:ride_for_u_user/pages/login/login.dart';
import 'package:ride_for_u_user/pages/noInternet/nointernet.dart';
import 'package:ride_for_u_user/styles/styles.dart';
import 'package:ride_for_u_user/translations/translation.dart';
import 'package:ride_for_u_user/widgets/widgets.dart';

// ignore: must_be_immutable
class MakeComplaint extends StatefulWidget {
  int fromPage;
  // ignore: use_key_in_widget_constructors
  MakeComplaint({required this.fromPage});

  @override
  State<MakeComplaint> createState() => _MakeComplaintState();
}

int complaintType = 0;
String complaintDesc = '';

class _MakeComplaintState extends State<MakeComplaint> {
  bool _isLoading = true;
  bool _showOptions = false;
  TextEditingController complaintText = TextEditingController();
  bool _success = false;

  void navigateLogout() {
    Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const Login()),
        (route) => false);
  }

  @override
  void initState() {
    getData();
    super.initState();
  }

  Future<void> getData() async {
    dynamic result;
    if (mounted) {
      setState(() {
        complaintType = 0;
        complaintDesc = '';
        generalComplaintList = [];
      });
    }
    if (widget.fromPage == 1) {
      result = await getGeneralComplaint("request");
    } else {
      result = await getGeneralComplaint("general");
    }
    if (mounted) {
      if (result == 'logout') {
        navigateLogout();
      }
      setState(() {
        _isLoading = false;
        if (generalComplaintList.isNotEmpty) {
          complaintType = 0;
        }
      });
    }
  }

  List<Map<String, String>> subtitles = []; // List to store subtitles
  String? selectedSubtitleId; // Store selected subtitle ID
  String? selectedSubtitle; // Store selected subtitle name
  bool selectedTitle = false;

  Future<void> getSubTitles(String id) async {
    var response = await http.post(
      Uri.parse('${url}api/v1/getcomplaintsubtitle'),
      body: {'title_id': id},
    );

    var responseData = jsonDecode(response.body);
      print(response.body);
      List<dynamic> subtitleList = responseData['ComplaintSubTitle'];
      setState(() {
        subtitles = subtitleList
            .map((item) => {
          'id': item['id'].toString(),
          'subtitle': item['subtitle'].toString(),
        })
            .toList();
      });
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, false);
        return true;
      },
      child: Material(
        child: Directionality(
          textDirection: (languageDirection == 'rtl')
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: Stack(
            children: [
              Container(
                height: media.height * 1,
                width: media.width * 1,
                color: page,
                padding: EdgeInsets.only(
                    left: media.width * 0.05, right: media.width * 0.05),
                child: Column(
                  children: [
                    SizedBox(
                        height: MediaQuery.of(context).padding.top +
                            media.width * 0.05),
                    Stack(
                      children: [
                        Container(
                          padding: EdgeInsets.only(bottom: media.width * 0.05),
                          width: media.width * 1,
                          alignment: Alignment.center,
                          child: Text(
                            "Support",
                            style: GoogleFonts.roboto(
                                fontSize: media.width * twenty,
                                fontWeight: FontWeight.w600,
                                color: textColor),
                          ),
                        ),
                        Positioned(
                            child: InkWell(
                                onTap: () {
                                  Navigator.pop(context, false);
                                },
                                child: Icon(
                                  Icons.arrow_back,
                                  color: textColor,
                                )))
                      ],
                    ),
                    SizedBox(
                      height: media.width * 0.05,
                    ),
                    (generalComplaintList.isNotEmpty)
                        ? Expanded(
                            child: Column(children: [
                            InkWell(
                              onTap: () {
                                setState(() {
                                  if (_showOptions == false) {
                                    _showOptions = true;
                                  } else {
                                    _showOptions = false;
                                  }
                                });
                              },
                              child: Container(
                                padding: EdgeInsets.only(
                                    left: media.width * 0.05,
                                    right: media.width * 0.05),
                                height: media.width * 0.12,
                                width: media.width * 0.8,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: borderLines, width: 1.2)),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      generalComplaintList[complaintType]
                                          ['title'],
                                      style: TextStyle(color: textColor),
                                    ),
                                    RotatedBox(
                                      quarterTurns:
                                          (_showOptions == true) ? 2 : 0,
                                      child: Container(
                                        height: media.width * 0.08,
                                        width: media.width * 0.08,
                                        decoration: const BoxDecoration(
                                            image: DecorationImage(
                                                image: AssetImage(
                                                    'assets/images/chevron-down.png'),
                                                fit: BoxFit.contain)),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(
                              height: media.width * 0.04,
                            ),
                              selectedTitle  ? Container(
                                padding: EdgeInsets.symmetric(horizontal: media.width * 0.05),
                                height: media.width * 0.12,
                                width: media.width * 0.8,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: borderLines, width: 1.2),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: selectedSubtitle,
                                    hint: Text("Select Subtitle", style: TextStyle(color: textColor)),
                                    isExpanded: true,
                                    items: subtitles.map((subtitle) {
                                      return DropdownMenuItem<String>(
                                        value: subtitle['subtitle'],
                                        child: Text(subtitle['subtitle']!, style: TextStyle(color: textColor)),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        selectedSubtitle = value;
                                        selectedSubtitleId = subtitles
                                            .firstWhere((element) => element['subtitle'] == value)['id'];
                                        debugPrint("Selected ID: $selectedSubtitleId");
                                      });
                                    },
                                    icon: RotatedBox(
                                      quarterTurns: 0,
                                      child: Icon(Icons.keyboard_arrow_down, color: textColor, size: media.width * 0.08),
                                    ),
                                  ),
                                ),
                              ) : SizedBox(),
                            SizedBox(
                              height: media.width * 0.08,
                            ),
                            Container(
                              padding: EdgeInsets.all(media.width * 0.025),
                              width: media.width * 0.8,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: borderLines, width: 1.2)),
                              child: TextField(
                                controller: complaintText,
                                minLines: 5,
                                maxLines: 5,
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintStyle: GoogleFonts.roboto(
                                      color: textColor.withOpacity(0.6),
                                      fontSize: media.width * fourteen),
                                  hintText: languages["en"]
                                          ['text_complaint_2'] +
                                      ' (' +
                                      languages["en"]
                                          ['text_complaint_3'] +
                                      ')',
                                ),
                                style: GoogleFonts.roboto(
                                  color: textColor,
                                ),
                              ),
                            ),
                          ]))
                        : Container(),
                    (generalComplaintList.isNotEmpty)
                        ? Container(
                            padding: EdgeInsets.all(media.width * 0.05),
                            child: Button(
                                onTap: () async {
                                  if (complaintText.text.length >= 10) {
                                    setState(() {
                                      _isLoading = true;
                                    });
                                    complaintDesc = complaintText.text;
                                    dynamic result;
                                    if (widget.fromPage == 1) {
                                      result = await makeRequestComplaint(selectedSubtitleId??"");
                                    } else {
                                      result = await makeGeneralComplaint(selectedSubtitleId??"");
                                    }
                                    if (result == 'logout') {
                                      navigateLogout();
                                    }
                                    setState(() {
                                      if (result == 'success') {
                                        _success = true;
                                      }

                                      _isLoading = false;
                                    });
                                  }
                                },
                                text: languages["en"]
                                    ['text_submit']),
                          )
                        : Container()
                  ],
                ),
              ),

              //choose complaint option
              (_showOptions == true)
                  ? Positioned(
                      top: media.width * 0.35 +
                          MediaQuery.of(context).padding.top,
                      child: Container(
                        padding: EdgeInsets.all(media.width * 0.025),
                        margin: EdgeInsets.only(
                            left: media.width * 0.1, right: media.width * 0.05),
                        height: media.width * 0.3,
                        width: media.width * 0.8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(width: 1.2, color: borderLines),
                          color: page,
                        ),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            children: generalComplaintList
                                .asMap()
                                .map((i, value) {
                                  return MapEntry(
                                      i,
                                      InkWell(
                                        onTap: () {
                                          setState(() {
                                            complaintType = i;
                                            _showOptions = false;
                                            selectedTitle = true;
                                            getSubTitles(generalComplaintList[i]['id']);
                                          });
                                        },
                                        child: Container(
                                          width: media.width * 0.7,
                                          padding: EdgeInsets.only(
                                              top: media.width * 0.025,
                                              bottom: media.width * 0.025),
                                          decoration: BoxDecoration(
                                              border: Border(
                                                  bottom: BorderSide(
                                                      width: 1.1,
                                                      color: (i ==
                                                              generalComplaintList
                                                                      .length -
                                                                  1)
                                                          ? Colors.transparent
                                                          : borderLines))),
                                          child: Text(
                                            generalComplaintList[i]['title'],
                                            style: TextStyle(color: textColor),
                                          ),
                                        ),
                                      ));
                                })
                                .values
                                .toList(),
                          ),
                        ),
                      ))
                  : Container(),
              (_success == true)
                  ? Positioned(
                      child: Container(
                      height: media.height * 1,
                      width: media.width * 1,
                      // color: Colors.transparent.withOpacity(0.6),
                      color: (isDarkTheme == true)
                          ? textColor.withOpacity(0.2)
                          : Colors.transparent.withOpacity(0.6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: EdgeInsets.all(media.width * 0.05),
                            width: media.width * 0.9,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              // border:
                              //     Border.all(width: 1.2, color: borderLines),
                              color: page,
                            ),
                            child: Column(
                              children: [
                                Container(
                                  alignment: Alignment.center,
                                  width: media.width * 0.7,
                                  child: Text(
                                    languages["en"]
                                        ['text_complaint_success'],
                                    style: GoogleFonts.roboto(
                                        fontSize: media.width * sixteen,
                                        fontWeight: FontWeight.w600,
                                        color: textColor),
                                  ),
                                ),
                                SizedBox(
                                  height: media.width * 0.025,
                                ),
                                Container(
                                  alignment: Alignment.center,
                                  width: media.width * 0.7,
                                  child: Text(
                                    languages["en"]
                                        ['text_complaint_success_2'],
                                    style: GoogleFonts.roboto(
                                        fontSize: media.width * sixteen,
                                        fontWeight: FontWeight.w600,
                                        color: textColor),
                                  ),
                                ),
                                SizedBox(
                                  height: media.width * 0.05,
                                ),
                                Button(
                                    onTap: () {
                                      Navigator.pop(context, true);
                                    },
                                    text: languages["en"]
                                        ['text_thankyou'])
                              ],
                            ),
                          )
                        ],
                      ),
                    ))
                  : Container(),
              //loader
              (_isLoading == true)
                  ? const Positioned(top: 0, child: Loading())
                  : Container(),

              //no internet
              (internet == false)
                  ? Positioned(
                      top: 0,
                      child: NoInternet(
                        onTap: () {
                          internetTrue();
                        },
                      ))
                  : Container(),
            ],
          ),
        ),
      ),
    );
  }
}
