import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ride_for_u_user/pages/NavigatorPages/notification.dart';

import '../../functions/functions.dart';
import '../../styles/styles.dart';
import '../../translations/translation.dart';
import '../onTripPage/map_page.dart';
import 'favourite.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    return Material(
        child: ValueListenableBuilder(
            valueListenable: valueNotifierHome.value,
            builder: (context, value, child) {
              return Stack(children: [
                Container(
                  height: media.height * 1,
                  width: media.width * 1,
                  color: page,
                  padding: EdgeInsets.fromLTRB(media.width * 0.05,
                      media.width * 0.05, media.width * 0.05, 0),
                  child: Column(
                    children: [
                      SizedBox(height: MediaQuery.of(context).padding.top),
                      Stack(
                        children: [
                          Container(
                            padding:
                            EdgeInsets.only(bottom: media.width * 0.05),
                            width: media.width * 1,
                            alignment: Alignment.center,
                            child: Text(
                              "Settings",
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
                      Expanded(
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: Column(
                              children: [
                                // theme
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding:
                                      EdgeInsets.all(media.width * 0.025),
                                      child: Row(
                                        children: [
                                          Icon(
                                            isDarkTheme
                                                ? Icons.brightness_4_outlined
                                                : Icons.brightness_3_rounded,
                                            size: media.width * 0.075,
                                            color: textColor,
                                          ),
                                          SizedBox(
                                            width: media.width * 0.025,
                                          ),
                                          SizedBox(
                                            width: media.width * 0.35,
                                            child: Text(
                                              languages["en"]
                                              ['text_select_theme'],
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
                                    Switch(
                                        value: isDarkTheme,
                                        onChanged: (toggle) async {
                                          isDarkTheme = toggle;
                                          await getDetailsOfDevice();
                                          if (toggle == true) {
                                            page = Colors.black;
                                            textColor = Colors.white;
                                            buttonColor = Colors.white;
                                            loaderColor = Colors.white;
                                          } else {
                                            page = Colors.white;
                                            textColor = Colors.black;
                                            buttonColor =
                                            const Color(0xff0BB9E3);
                                            loaderColor =
                                            const Color(0xff0BB9E3);
                                          }
                                          pref.setBool(
                                              'isDarkTheme', isDarkTheme);
                                          valueNotifierHome
                                              .incrementNotifier();
                                        }),
                                  ],
                                ),
                                const Divider(
                                  thickness: 0.7,
                                ),

                                //favorite
                                InkWell(
                                  onTap: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) =>
                                            const Favorite()));
                                  },
                                  child: Container(
                                    padding:
                                    EdgeInsets.all(media.width * 0.025),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.favorite_border,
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
                                            ['text_favourites'],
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

                                //notification
                                ValueListenableBuilder(
                                    valueListenable:
                                    valueNotifierNotification.value,
                                    builder: (context, value, child) {
                                      return InkWell(
                                        onTap: () {
                                          Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (context) =>
                                                  const NotificationPage()));
                                          setState(() {
                                            userDetails[
                                            'notifications_count'] = 0;
                                          });
                                        },
                                        child: Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                          children: [
                                            Container(
                                              padding: EdgeInsets.all(
                                                  media.width * 0.025),
                                              child: Row(
                                                children: [
                                                  Image.asset(
                                                    'assets/images/notification.png',
                                                    fit: BoxFit.contain,
                                                    width:
                                                    media.width * 0.075,
                                                    color: textColor,
                                                  ),
                                                  SizedBox(
                                                    width:
                                                    media.width * 0.025,
                                                  ),
                                                  SizedBox(
                                                    width: media.width * 0.49,
                                                    child: Text(
                                                      languages["en"]
                                                      [
                                                      'text_notification']
                                                          .toString(),
                                                      overflow: TextOverflow
                                                          .ellipsis,
                                                      style: GoogleFonts
                                                          .roboto(
                                                          fontSize: media
                                                              .width *
                                                              sixteen,
                                                          color:
                                                          textColor),
                                                    ),
                                                  )
                                                ],
                                              ),
                                            ),
                                            (userDetails[
                                            'notifications_count'] ==
                                                0)
                                                ? Container()
                                                : Container(
                                              height: 20,
                                              width: 20,
                                              alignment:
                                              Alignment.center,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: buttonColor,
                                              ),
                                              child: Text(
                                                userDetails[
                                                'notifications_count']
                                                    .toString(),
                                                style: GoogleFonts.roboto(
                                                    fontSize:
                                                    media.width *
                                                        fourteen,
                                                    color: (isDarkTheme ==
                                                        true)
                                                        ? Colors.black
                                                        : buttonText),
                                              ),
                                            )
                                          ],
                                        ),
                                      );
                                    }),
                                const Divider(
                                  thickness: 0.7,
                                ),

                                //delete account
                                InkWell(
                                  onTap: () {
                                    setState(() {
                                      deleteAccount = true;
                                    });
                                    valueNotifierHome.incrementNotifier();
                                    Navigator.pop(context);
                                  },
                                  child: Container(
                                    padding:
                                    EdgeInsets.all(media.width * 0.025),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.delete_forever,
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
                                            ['text_delete_account'],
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

                                //logout
                                InkWell(
                                  onTap: () {
                                    setState(() {
                                      logout = true;
                                    });
                                    valueNotifierHome.incrementNotifier();
                                    Navigator.pop(context);
                                  },
                                  child: Container(
                                    padding:
                                    EdgeInsets.all(media.width * 0.025),
                                    child: Row(
                                      children: [
                                        Image.asset(
                                          'assets/images/logout.png',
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
                                            ['text_logout'],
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
                                )
                              ],
                            ),
                          )),
                    ],
                  ),
                ),
              ]);
            }));
  }
}
