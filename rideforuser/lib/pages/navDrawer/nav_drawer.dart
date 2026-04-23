import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ride_for_u_user/functions/functions.dart';
import 'package:ride_for_u_user/pages/NavigatorPages/about.dart';
import 'package:ride_for_u_user/pages/NavigatorPages/editprofile.dart';
import 'package:ride_for_u_user/pages/NavigatorPages/faq.dart';
import 'package:ride_for_u_user/pages/NavigatorPages/history.dart';
import 'package:ride_for_u_user/pages/NavigatorPages/makecomplaint.dart';
import 'package:ride_for_u_user/pages/NavigatorPages/referral.dart';
import 'package:ride_for_u_user/pages/NavigatorPages/selectlanguage.dart';
import 'package:ride_for_u_user/pages/NavigatorPages/settings.dart';
import 'package:ride_for_u_user/pages/NavigatorPages/sos.dart';
import 'package:ride_for_u_user/pages/NavigatorPages/walletpage.dart';
import 'package:ride_for_u_user/styles/styles.dart';
import 'package:ride_for_u_user/translations/translation.dart';


class NavDrawer extends StatefulWidget {
  const NavDrawer({Key? key}) : super(key: key);
  @override
  State<NavDrawer> createState() => _NavDrawerState();
}

class _NavDrawerState extends State<NavDrawer> {
  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    return ValueListenableBuilder(
        valueListenable: valueNotifierHome.value,
        builder: (context, value, child) {
          return SizedBox(
            width: media.width * 0.8,
            child: Directionality(
              textDirection: (languageDirection == 'rtl')
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: Drawer(
                  shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.only(
                          topRight: Radius.circular(0),
                          bottomRight: Radius.circular(0))),
                  backgroundColor: page,
                  child: SizedBox(
                    width: media.width * 0.7,
                    child: SingleChildScrollView(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: media.width * 0.05 +
                                  MediaQuery.of(context).padding.top,
                            ),
                            Card(
                              surfaceTintColor: Colors.blueGrey,
                              elevation: 5,
                              child: Container(
                                padding: EdgeInsets.all(media.width * 0.020),
                                width: media.width * 0.7,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Container(
                                        height: media.width * 0.2,
                                        width: media.width * 0.2,
                                        decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            image: DecorationImage(
                                                // image: NetworkImage(userDetails['profile_picture']),
                                                image: NetworkImage(userDetails[
                                                    'profile_picture']),
                                                fit: BoxFit.cover)),
                                      ),
                                    ),
                                    SizedBox(
                                      width: media.width * 0.020,
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          width: media.width * 0.45,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                  child: Text(
                                                "${userDetails['name']}",
                                                // 'name',
                                                style: GoogleFonts.roboto(
                                                    fontSize:
                                                        media.width * eighteen,
                                                    color: Colors.black,
                                                    fontWeight:
                                                        FontWeight.w600),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              )),
                                              InkWell(
                                                onTap: () async {
                                                  var val = await Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                          builder: (context) =>
                                                              const EditProfile()));
                                                  if (val != null) {
                                                    if (val) {
                                                      setState(() {});
                                                    }
                                                  }
                                                },
                                                child: Icon(
                                                  Icons.edit,
                                                  size: media.width * eighteen,
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        // SizedBox(
                                        //   height: media.width * 0.01,
                                        // ),
                                        // SizedBox(
                                        //   width: media.width * 0.45,
                                        //   child: Text(
                                        //     userDetails['email'],
                                        //     // 'email',
                                        //     style: GoogleFonts.roboto(
                                        //         fontSize:
                                        //             media.width * fourteen,
                                        //         color: Colors.black),
                                        //     maxLines: 1,
                                        //   ),
                                        // )
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.only(top: media.width * 0.05),
                              width: media.width * 0.7,
                              child: Column(
                                children: [

                                  //history
                                  InkWell(
                                    onTap: () {
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  const History()));
                                    },
                                    child: Container(
                                      padding:
                                          EdgeInsets.all(media.width * 0.025),
                                      child: Row(
                                        children: [
                                          Image.asset(
                                            'assets/images/history.png',
                                            fit: BoxFit.contain,
                                            width: media.width * 0.075,
                                            color: textColor,
                                          ),
                                          SizedBox(
                                            width: media.width * 0.025,
                                          ),
                                          SizedBox(
                                            width: media.width * 0.55,
                                            child: Text(
                                              languages["en"]
                                                  ['text_enable_history'],
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.roboto(
                                                  fontSize:
                                                      media.width * sixteen,
                                                  color: textColor),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                  const Divider(
                                    thickness: 0.7,
                                  ),

                                  //wallet page
                                  userDetails['show_bank_info_feature_on_mobile_app'] == "1" ?
                                  InkWell(
                                      onTap: () {
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) =>
                                                    const WalletPage()));
                                      },
                                      child: Container(
                                        padding:
                                            EdgeInsets.all(media.width * 0.025),
                                        child: Row(
                                          children: [
                                            Image.asset(
                                              'assets/images/walletIcon.png',
                                              fit: BoxFit.contain,
                                              width: media.width * 0.075,
                                              color: textColor,
                                            ),
                                            SizedBox(
                                              width: media.width * 0.025,
                                            ),
                                            SizedBox(
                                              width: media.width * 0.55,
                                              child: Text(
                                                languages["en"]
                                                    ['text_enable_wallet'],
                                                overflow: TextOverflow.ellipsis,
                                                style: GoogleFonts.roboto(
                                                    fontSize:
                                                        media.width * sixteen,
                                                    color: textColor),
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                    ) : const SizedBox(),
                                  userDetails['show_bank_info_feature_on_mobile_app'] == "1" ?
                                  const Divider(
                                    thickness: 0.7,
                                  ) : const SizedBox(),

                                  //referral page
                                  InkWell(
                                    onTap: () {
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  const ReferralPage()));
                                    },
                                    child: Container(
                                      padding:
                                          EdgeInsets.all(media.width * 0.025),
                                      child: Row(
                                        children: [
                                          Image.asset(
                                            'assets/images/referral.png',
                                            fit: BoxFit.contain,
                                            width: media.width * 0.075,
                                            color: textColor,
                                          ),
                                          SizedBox(
                                            width: media.width * 0.025,
                                          ),
                                          SizedBox(
                                            width: media.width * 0.55,
                                            child: Text(
                                              languages["en"]
                                                  ['text_enable_referal'],
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.roboto(
                                                  fontSize:
                                                      media.width * sixteen,
                                                  color: textColor),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                  const Divider(
                                    thickness: 0.7,
                                  ),

                                  //faq
                                  InkWell(
                                    onTap: () {
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  const Faq()));
                                    },
                                    child: Container(
                                      padding:
                                          EdgeInsets.all(media.width * 0.025),
                                      child: Row(
                                        children: [
                                          Image.asset(
                                            'assets/images/faq.png',
                                            fit: BoxFit.contain,
                                            width: media.width * 0.075,
                                            color: textColor,
                                          ),
                                          SizedBox(
                                            width: media.width * 0.025,
                                          ),
                                          SizedBox(
                                            width: media.width * 0.55,
                                            child: Text(
                                              languages["en"]
                                                  ['text_faq'],
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.roboto(
                                                  fontSize:
                                                      media.width * sixteen,
                                                  color: textColor),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                  const Divider(
                                    thickness: 0.7,
                                  ),

                                  //sos
                                  InkWell(
                                    onTap: () async {
                                      var nav = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  const Sos()));
                                      if (nav) {
                                        setState(() {});
                                      }
                                    },
                                    child: Container(
                                      padding:
                                          EdgeInsets.all(media.width * 0.025),
                                      child: Row(
                                        children: [
                                          Image.asset(
                                            'assets/images/sos.png',
                                            fit: BoxFit.contain,
                                            width: media.width * 0.075,
                                            color: textColor,
                                          ),
                                          SizedBox(
                                            width: media.width * 0.025,
                                          ),
                                          SizedBox(
                                            width: media.width * 0.55,
                                            child: Text(
                                              languages["en"]
                                                  ['text_sos'],
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.roboto(
                                                  fontSize:
                                                      media.width * sixteen,
                                                  color: textColor),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                  const Divider(
                                    thickness: 0.7,
                                  ),

                                  //select language
                                  InkWell(
                                    onTap: () async {
                                      var nav = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  const SelectLanguage()));
                                      if (nav) {
                                        setState(() {});
                                      }
                                    },
                                    child: Container(
                                      padding:
                                          EdgeInsets.all(media.width * 0.025),
                                      child: Row(
                                        children: [
                                          Image.asset(
                                            'assets/images/changeLanguage.png',
                                            fit: BoxFit.contain,
                                            width: media.width * 0.075,
                                          ),
                                          SizedBox(
                                            width: media.width * 0.025,
                                          ),
                                          SizedBox(
                                            width: media.width * 0.55,
                                            child: Text(
                                              languages["en"]
                                                  ['text_change_language'],
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.roboto(
                                                  fontSize:
                                                      media.width * sixteen,
                                                  color: textColor),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                  const Divider(
                                    thickness: 0.7,
                                  ),

                                  //make complaints
                                  InkWell(
                                    onTap: () async {
                                      var nav = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  MakeComplaint(
                                                    fromPage: 0,
                                                  )));
                                      if (nav) {
                                        setState(() {});
                                      }
                                    },
                                    child: Container(
                                      padding:
                                          EdgeInsets.all(media.width * 0.025),
                                      child: Row(
                                        children: [
                                          Image.asset(
                                            'assets/images/makecomplaint.png',
                                            fit: BoxFit.contain,
                                            width: media.width * 0.075,
                                            color: textColor,
                                          ),
                                          SizedBox(
                                            width: media.width * 0.025,
                                          ),
                                          SizedBox(
                                            width: media.width * 0.55,
                                            child: Text(
                                              "Support",
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.roboto(
                                                  fontSize:
                                                      media.width * sixteen,
                                                  color: textColor),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                  const Divider(
                                    thickness: 0.7,
                                  ),

                                  //about
                                  InkWell(
                                    onTap: () {
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  const About()));
                                    },
                                    child: Container(
                                      padding:
                                          EdgeInsets.all(media.width * 0.025),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.info_outline,
                                            size: media.width * 0.075,
                                            color: textColor,
                                          ),
                                          SizedBox(
                                            width: media.width * 0.025,
                                          ),
                                          SizedBox(
                                            width: media.width * 0.55,
                                            child: Text(
                                              languages["en"]
                                                  ['text_about'],
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.roboto(
                                                  fontSize:
                                                      media.width * sixteen,
                                                  color: textColor),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                  const Divider(
                                    thickness: 0.7,
                                  ),

                                  //settings
                                  InkWell(
                                    onTap: () {
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                              const SettingsPage()));
                                    },
                                    child: Container(
                                      padding:
                                      EdgeInsets.all(media.width * 0.025),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.settings,
                                            size: media.width * 0.075,
                                            color: textColor,
                                          ),
                                          SizedBox(
                                            width: media.width * 0.025,
                                          ),
                                          SizedBox(
                                            width: media.width * 0.55,
                                            child: Text(
                                              "Settings",
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.roboto(
                                                  fontSize:
                                                  media.width * sixteen,
                                                  color: textColor),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ]),
                    ),
                  )),
            ),
          );
        });
  }
}
