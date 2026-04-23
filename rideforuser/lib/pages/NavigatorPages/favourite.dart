import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ride_for_u_user/functions/functions.dart';
import 'package:ride_for_u_user/pages/loadingPage/loading.dart';
import 'package:ride_for_u_user/pages/login/login.dart';
import 'package:ride_for_u_user/pages/noInternet/nointernet.dart';
import 'package:ride_for_u_user/styles/styles.dart';
import 'package:ride_for_u_user/translations/translation.dart';
import 'package:ride_for_u_user/widgets/widgets.dart';

class Favorite extends StatefulWidget {
  const Favorite({Key? key}) : super(key: key);

  @override
  State<Favorite> createState() => _FavoriteState();
}

class _FavoriteState extends State<Favorite> {
  bool _isLoading = false;
  bool _deletingAddress = false;
  dynamic _deletingId;
  Map<String, List<Map<String, dynamic>>> expandableCategories = {};
  List<Map<String, dynamic>> standaloneCategories = [];
  Map<String, bool> expandedStates = {};

  void navigateLogout() {
    Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const Login()),
        (route) => false);
  }

  // Build address item widget
  Widget _buildAddressItem(Map<String, dynamic> address, {bool isInExpansion = false}) {
    var media = MediaQuery.of(context).size;
    return Container(
      width: media.width * 0.9,
      padding: EdgeInsets.only(
          top: media.width * 0.03,
          bottom: media.width * 0.03),
      margin: isInExpansion ? const EdgeInsets.only(left: 20, right: 0, top: 5, bottom: 5) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            address['address_name'],
            style: GoogleFonts.roboto(
                fontSize: media.width * sixteen,
                color: textColor,
                fontWeight: FontWeight.w600),
          ),
          SizedBox(
            height: media.width * 0.03,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              (address['address_name'] == 'Home')
                  ? Image.asset(
                      'assets/images/home.png',
                      color: textColor,
                      width: media.width * 0.075,
                    )
                  : (address['address_name'] == 'Work')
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
                width: media.width * 0.02,
              ),
              SizedBox(
                width: media.width * 0.6,
                child: Text(
                  address['pick_address'],
                  style: GoogleFonts.roboto(
                    fontSize: media.width * twelve,
                    color: textColor,
                  ),
                ),
              ),
              Expanded(
                  child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  InkWell(
                      onTap: () async {
                        setState(() {
                          _deletingId = address['id'];
                          _deletingAddress = true;
                        });
                      },
                      child: Icon(
                        Icons.remove_circle_outline,
                        color: textColor,
                      )),
                ],
              ))
            ],
          ),
        ],
      ),
    );
  }

  // Group favorite addresses by category
  void _groupFavAddresses() {
    expandableCategories.clear();
    standaloneCategories.clear();
    expandedStates.clear();

    Map<String, List<Map<String, dynamic>>> tempGroups = {};

    for (var address in favAddress) {
      String category = address['address_name'].toString();
      if (!tempGroups.containsKey(category)) {
        tempGroups[category] = [];
      }
      tempGroups[category]!.add(address);
    }

    // Separate into expandable and standalone categories
    tempGroups.forEach((category, addresses) {
      if (addresses.length > 1) {
        // Has subcategories - make expandable
        expandableCategories[category] = addresses;
        expandedStates[category] = false; // Start collapsed
      } else {
        // Standalone category
        standaloneCategories.addAll(addresses);
      }
    });

    // Sort categories and their items
    var sortedExpandableKeys = expandableCategories.keys.toList()..sort();
    Map<String, List<Map<String, dynamic>>> sortedExpandable = {};
    for (var key in sortedExpandableKeys) {
      sortedExpandable[key] = expandableCategories[key]!;
      // Sort items within each category
      sortedExpandable[key]!.sort((a, b) => a['pick_address'].toString().compareTo(b['pick_address'].toString()));
    }
    expandableCategories = sortedExpandable;

    // Sort standalone categories
    standaloneCategories.sort((a, b) => a['pick_address'].toString().compareTo(b['pick_address'].toString()));
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    // Group addresses by category
    _groupFavAddresses();
    return Material(
      child: ValueListenableBuilder(
          valueListenable: valueNotifierBook.value,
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
                              width: media.width * 1,
                              alignment: Alignment.center,
                              child: Text(
                                languages["en"]['text_favourites'],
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
                                    child: Icon(
                                      Icons.arrow_back,
                                      color: textColor,
                                    )))
                          ],
                        ),
                        SizedBox(
                          height: media.width * 0.05,
                        ),
                        SizedBox(
                          width: media.width * 0.9,
                          height: media.height * 0.16,
                          child: Image.asset(
                            'assets/images/favpage.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                        SizedBox(
                          height: media.width * 0.1,
                        ),
                        (expandableCategories.isNotEmpty || standaloneCategories.isNotEmpty)
                            ? Expanded(
                                child: SingleChildScrollView(
                                  physics: const BouncingScrollPhysics(),
                                  child: Column(
                                    children: [
                                      // Expandable Categories with Subcategories
                                      ...expandableCategories.entries.map((entry) {
                                        String categoryName = entry.key;
                                        List<Map<String, dynamic>> addresses = entry.value;

                                        return ExpansionTile(
                                          key: Key(categoryName),
                                          title: Text(
                                            categoryName,
                                            style: GoogleFonts.roboto(
                                              fontSize: media.width * sixteen,
                                              color: textColor,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          leading: (categoryName == 'Home')
                                              ? Image.asset(
                                                  'assets/images/home.png',
                                                  color: textColor,
                                                  width: media.width * 0.075,
                                                )
                                              : (categoryName == 'Work')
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
                                          initiallyExpanded: expandedStates[categoryName] ?? false,
                                          onExpansionChanged: (expanded) {
                                            setState(() {
                                              expandedStates[categoryName] = expanded;
                                            });
                                          },
                                          children: addresses.map((address) => _buildAddressItem(address, isInExpansion: true)).toList(),
                                        );
                                      }),

                                      // Standalone Categories (no subcategories)
                                      ...standaloneCategories.map((address) => _buildAddressItem(address)),
                                    ],
                                  ),
                                ),
                              )
                            : Text(
                                languages["en"]['text_noDataFound'],
                                style: GoogleFonts.roboto(
                                    fontSize: media.width * eighteen,
                                    fontWeight: FontWeight.w600,
                                    color: textColor),
                              )
                      ],
                    ),
                  ),

                  //popup for delete address
                  (_deletingAddress == true)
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
                              SizedBox(
                                width: media.width * 0.9,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Container(
                                        height: media.height * 0.1,
                                        width: media.width * 0.1,
                                        decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: page),
                                        child: InkWell(
                                            onTap: () {
                                              setState(() {
                                                _deletingAddress = false;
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
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    // border: Border.all(color: topBar),
                                    color: page),
                                child: Column(
                                  children: [
                                    Text(
                                      languages["en"]
                                          ['text_removeFav'],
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
                                            _isLoading = true;
                                          });
                                          var result = await removeFavAddress(
                                              _deletingId);
                                          if (result == 'success') {
                                            setState(() {
                                              _deletingAddress = false;
                                            });
                                          } else if (result == 'logout') {
                                            navigateLogout();
                                          }
                                          setState(() {
                                            _isLoading = false;
                                          });
                                        },
                                        text: languages["en"]
                                            ['text_confirm'])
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
                          child: NoInternet(onTap: () {
                            setState(() {
                              internetTrue();
                            });
                          }))
                      : Container(),

                  //loader
                  (_isLoading == true)
                      ? const Positioned(child: Loading())
                      : Container()
                ],
              ),
            );
          }),
    );
  }
}
