import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:ride_for_u_user/functions/functions.dart';
import 'package:ride_for_u_user/pages/loadingPage/loading.dart';
import 'package:ride_for_u_user/pages/login/login.dart';
import 'package:ride_for_u_user/pages/noInternet/nointernet.dart';
import 'package:ride_for_u_user/styles/styles.dart';
import 'package:ride_for_u_user/translations/translation.dart';
import 'package:ride_for_u_user/widgets/widgets.dart';

class PickContact extends StatefulWidget {
  const PickContact({Key? key}) : super(key: key);

  @override
  State<PickContact> createState() => _PickContactState();
}

List<Map<String, String>> contacts = [];

class _PickContactState extends State<PickContact> {
  bool _isLoading = false;
  bool _contactDenied = false;

  String pickedName = '';
  String pickedNumber = '';

  @override
  void initState() {
    super.initState();
    getContact();
  }

  // permission
  Future<bool> getContactPermission() async {
    return await FlutterContacts.requestPermission();
  }

  // fetch contacts
  Future<void> getContact() async {
    if (contacts.isNotEmpty) return;

    bool permissionGranted = await getContactPermission();

    if (!permissionGranted) {
      setState(() {
        _contactDenied = true;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    List<Contact> contactList = await FlutterContacts.getContacts(
      withProperties: true,
    );

    contacts.clear();

    for (var contact in contactList) {
      for (var phone in contact.phones) {
        contacts.add({
          'name': contact.displayName,
          'phone': phone.number,
        });
      }
    }

    setState(() {
      _isLoading = false;
    });
  }

  void pop() {
    Navigator.pop(context, true);
  }

  void navigateLogout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const Login()),
          (route) => false,
    );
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
          textDirection:
          (languageDirection == 'rtl') ? TextDirection.rtl : TextDirection.ltr,
          child: Stack(
            children: [
              Container(
                height: media.height,
                width: media.width,
                color: page,
                padding: EdgeInsets.symmetric(horizontal: media.width * 0.05),
                child: Column(
                  children: [
                    SizedBox(
                      height: MediaQuery.of(context).padding.top +
                          media.width * 0.05,
                    ),

                    /// Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: () => Navigator.pop(context, false),
                          child: Icon(Icons.arrow_back, color: textColor),
                        ),
                        Text(
                          languages["en"]['text_sos'],
                          style: GoogleFonts.roboto(
                            fontSize: media.width * twenty,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            setState(() {
                              contacts.clear();
                            });
                            getContact();
                          },
                          child: Icon(Icons.replay_outlined, color: textColor),
                        ),
                      ],
                    ),

                    SizedBox(height: media.width * 0.05),

                    /// Contact List
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          children: contacts.map((contact) {
                            bool alreadyAdded = sosData
                                .map((e) => e['number'])
                                .toString()
                                .replaceAll(' ', '')
                                .contains(
                              contact['phone']!
                                  .replaceAll(' ', ''),
                            );

                            if (alreadyAdded) return Container();

                            return InkWell(
                              onTap: () {
                                setState(() {
                                  pickedName = contact['name']!;
                                  pickedNumber = contact['phone']!;
                                });
                              },
                              child: Container(
                                padding:
                                EdgeInsets.all(media.width * 0.025),
                                child: Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    SizedBox(
                                      width: media.width * 0.7,
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            contact['name']!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.roboto(
                                              fontSize:
                                              media.width * fourteen,
                                              fontWeight: FontWeight.w600,
                                              color: textColor,
                                            ),
                                          ),
                                          SizedBox(
                                              height: media.width * 0.01),
                                          Text(
                                            contact['phone']!,
                                            style: GoogleFonts.roboto(
                                              fontSize:
                                              media.width * twelve,
                                              color: textColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      height: media.width * 0.05,
                                      width: media.width * 0.05,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: textColor,
                                          width: 1.2,
                                        ),
                                      ),
                                      child: pickedName == contact['name']
                                          ? Center(
                                        child: Container(
                                          height: media.width * 0.03,
                                          width: media.width * 0.03,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: textColor,
                                          ),
                                        ),
                                      )
                                          : null,
                                    )
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),

                    /// Confirm Button
                    if (pickedName.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(
                            vertical: media.width * 0.05),
                        child: Button(
                          text: languages["en"]['text_confirm'],
                          onTap: () async {
                            setState(() {
                              _isLoading = true;
                            });

                            var val =
                            await addSos(pickedName, pickedNumber);

                            if (val == 'success') {
                              pop();
                            } else if (val == 'logout') {
                              navigateLogout();
                            }

                            setState(() {
                              _isLoading = false;
                            });
                          },
                        ),
                      ),
                  ],
                ),
              ),

              /// Loader
              if (_isLoading) const Positioned(top: 0, child: Loading()),

              /// No Internet
              if (!internet)
                Positioned(
                  top: 0,
                  child: NoInternet(onTap: internetTrue),
                ),
            ],
          ),
        ),
      ),
    );
  }
}