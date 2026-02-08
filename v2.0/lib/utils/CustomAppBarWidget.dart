// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:infixedu/config/app_config.dart';
import 'package:infixedu/screens/principal/noticeBoard/ViewNoticeScreen.dart';
import 'package:infixedu/screens/student/notice/NoticeScreen.dart';
import 'package:timeago/timeago.dart' as timeago;

// Project imports:
import 'package:infixedu/main.dart';
import 'package:infixedu/screens/ChangePassword.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/UserNotifications.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';

// ignore: must_be_immutable
class CustomAppBarWidget extends StatefulWidget implements PreferredSizeWidget {
  final GlobalKey<ScaffoldState>? scaffoldKey;
  int? homeIndicator = 1;

  CustomAppBarWidget({this.title, this.scaffoldKey, this.homeIndicator});

  String? title;

  @override
  _CustomAppBarWidgetState createState() =>
      _CustomAppBarWidgetState(scaffoldKey, homeIndicator);

  @override
  Size get preferredSize => Size.fromHeight(120);
}

class _CustomAppBarWidgetState extends State<CustomAppBarWidget> {
  int i = 0;
  Future? notificationCount;
  Future? noticeCount;

  int? rtlValue;
  String? _email;
  String? _password;
  String? _rule;
  String? _id;
  String? schoolId;
  String? isAdministrator;
  String? _token;
  String? schoolName = "";
  int? _homeIndicator = 1;
  final GlobalKey<ScaffoldState>? scaffoldKey;
  _CustomAppBarWidgetState(this.scaffoldKey, this._homeIndicator);
  void navigateToPreviousPage(BuildContext context) {
    Navigator.pop(context);
  }

  buildNotificationDialog(context, String? id) {
    showDialog<void>(
      barrierDismissible: true,
      context: context,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 80.0),
                child: Container(
                  height: MediaQuery.of(context).size.height / 3.5,
                  width: MediaQuery.of(context).size.width / 1.2,
                  decoration:
                      BoxDecoration(shape: BoxShape.rectangle, boxShadow: [
                    BoxShadow(
                      color: Color.fromARGB(255, 179, 7, 7),
                      blurRadius: 20.0,
                    ),
                  ]),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      color: Colors.white,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(
                          left: 10.0, top: 20.0, right: 15.0),
                      child: FutureBuilder<UserNotificationList>(
                          future: getNotifications(int.parse(id!)),
                          builder: (context, snapshot) {
                            if (snapshot.hasData && snapshot.data != null) {
                              if (snapshot.data!.userNotifications.length == 0) {
                                return Container(
                                  child: Text(
                                    "No new notifications",
                                    textAlign: TextAlign.end,
                                    style:
                                        Theme.of(context).textTheme.headlineSmall,
                                  ),
                                );
                              } else {
                                return Column(
                                  children: [
                                    Expanded(
                                      child: ListView.builder(
                                        shrinkWrap: false,
                                        itemCount: snapshot
                                            .data!.userNotifications.length,
                                        itemBuilder: (context, index) {
                                          final item = snapshot
                                              .data!.userNotifications[index];
                                          return Material(
                                            color: Colors.transparent,
                                            clipBehavior: Clip.antiAlias,
                                            child: InkWell(
                                              onTap: () {},
                                              child: Dismissible(
                                                key: Key(item.id.toString()),
                                                background: Container(
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                        begin:
                                                            Alignment.topCenter,
                                                        end: Alignment
                                                            .bottomCenter,
                                                        colors: [
                                                          Color.fromARGB(255,
                                                              218, 136, 136),
                                                          Color.fromARGB(
                                                              255, 179, 7, 7)
                                                        ]),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10.0),
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: Colors.grey
                                                            .withOpacity(0.3),
                                                        spreadRadius: 1,
                                                        blurRadius: 6,
                                                        offset: Offset(1,
                                                            1), // changes position of shadow
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                onDismissed: (direction) async {
                                                  var response = await http.get(
                                                      Uri.parse(InfixApi
                                                          .readMyNotifications(
                                                              int.parse(id),
                                                              snapshot
                                                                  .data!
                                                                  .userNotifications[
                                                                      index]
                                                                  .id)),
                                                      headers: Utils.setHeader(
                                                          _token.toString()));

                                                  if (response.statusCode ==
                                                      200) {
                                                    Map<String, dynamic>
                                                        notifications =
                                                        (jsonDecode(
                                                                response.body)
                                                            as Map) as Map<String, dynamic>;
                                                    bool? status =
                                                        notifications['data']
                                                            ['status'];
                                                    if (status == true) {
                                                      setState(() {
                                                        print("Index :$index");
                                                        snapshot.data!
                                                            .userNotifications
                                                            .removeAt(index);
                                                      });
                                                    }
                                                  } else {
                                                    print(
                                                        'Error retrieving from api');
                                                  }
                                                  setState(() {
                                                    notificationCount =
                                                        getNotificationCount(
                                                            int.parse(_id!));
                                                  });
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(SnackBar(
                                                          content: Text(
                                                              "${item.message} read")));
                                                },
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Icon(
                                                      FontAwesomeIcons
                                                          .solidBell,
                                                      color: Color.fromARGB(
                                                          255, 179, 7, 7),
                                                      size: ScreenUtil()
                                                          .setSp(15),
                                                    ),
                                                    Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          item.message!,
                                                          textAlign:
                                                              TextAlign.end,
                                                          style:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .headlineSmall!
                                                                  .copyWith(
                                                                    fontSize: ScreenUtil()
                                                                        .setSp(
                                                                            13),
                                                                  ),
                                                        ),
                                                        Text(
                                                          timeago.format(
                                                              item.createdAt!),
                                                          textAlign:
                                                              TextAlign.end,
                                                          style:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .headlineSmall!
                                                                  .copyWith(
                                                                    fontSize: ScreenUtil()
                                                                        .setSp(
                                                                            12),
                                                                  ),
                                                        ),
                                                        SizedBox(
                                                          height: 12,
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    ElevatedButton(
                                      onPressed: () async {
                                        snapshot.data!.userNotifications
                                            .forEach((element) async {
                                          var response = await http.get(
                                              Uri.parse(
                                                  InfixApi.readMyNotifications(
                                                      int.parse(id),
                                                      element.id)),
                                              headers: Utils.setHeader(
                                                  _token.toString()));
                                          if (response.statusCode == 200) {
                                            Map<String, dynamic> notifications =
                                                (jsonDecode(response.body)
                                                    as Map) as Map<String, dynamic>;
                                            bool? status =
                                                notifications['data']['status'];
                                            if (status == true) {
                                              setState(() {
                                                print("Index :${element.id}");
                                              });
                                            }
                                          } else {
                                            print('Error retrieving from api');
                                          }
                                        });
                                        setState(() {
                                          notificationCount =
                                              getNotificationCount(
                                                  int.parse(_id!));
                                          Navigator.of(context).pop();
                                        });
                                      },
                                      child: Text(
                                        'Mark all as read',
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineSmall!
                                            .copyWith(
                                              fontSize: ScreenUtil().setSp(12),
                                              color: Colors.white,
                                            ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            Color.fromARGB(255, 179, 7, 7),
                                      ),
                                    ),
                                  ],
                                );
                              }
                            } else {
                              return Center(
                                  child: CupertinoActivityIndicator());
                            }
                          }),
                    ),
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  showAlertDialog(BuildContext context) {
    // set up the buttons
    Widget cancelButton = TextButton(
      child: Text(
        "Cancel",
        style: Theme.of(context).textTheme.headlineSmall!.copyWith(
              fontSize: ScreenUtil().setSp(12),
              color: Colors.red,
            ),
      ),
      onPressed: () {
        Navigator.of(context).pop();
      },
    );
    Widget yesButton = TextButton(
      child: Text(
        "Yes",
        style: Theme.of(context).textTheme.headlineSmall!.copyWith(
              fontSize: ScreenUtil().setSp(12),
              color: Colors.blue,
            ),
      ),
      onPressed: () async {
        Utils.clearAllValue();
        Route route = MaterialPageRoute(builder: (context) => MyApp());
        Navigator.pushAndRemoveUntil(context, route, ModalRoute.withName('/'));

        var response = await http.post(Uri.parse(InfixApi.logout()),
            headers: Utils.setHeader(_token.toString()));
        if (response.statusCode == 200) {
        } else {
          Utils.showToast('Unable to logout');
        }
      },
    );

    // set up the AlertDialog
    AlertDialog alert = AlertDialog(
      title: Text(
        "Logout",
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      content: Text("Would you like to logout?"),
      actions: [
        cancelButton,
        yesButton,
      ],
    );

    // show the dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }

  showStudentProfileDialog(BuildContext context) {
    showDialog<void>(
      barrierDismissible: true,
      context: context,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 80.0),
                child: Container(
                  height: MediaQuery.of(context).size.height / 5,
                  width: MediaQuery.of(context).size.width / 1.2,
                  decoration: BoxDecoration(
                      shape: BoxShape
                          .rectangle, // BoxShape.circle or BoxShape.retangle
                      //color: const Color(0xFF66BB6A),
                      boxShadow: [
                        BoxShadow(
                          color: Color.fromARGB(255, 179, 7, 7),
                          blurRadius: 20.0,
                        ),
                      ]),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      color: Colors.white,
                    ),
                    child: Material(
                      borderRadius: BorderRadius.circular(10.0),
                      child: Padding(
                        padding: const EdgeInsets.only(
                            left: 10.0, top: 20.0, right: 15.0),
                        child: ListView(
                          children: <Widget>[
                            // InkWell(
                            //   child: SizedBox(
                            //     child: Text(
                            //       "Profile",
                            //       textAlign: TextAlign.end,
                            //       style: Theme.of(context).textTheme.headline5,
                            //     ),
                            //   ),
                            //   onTap: () {
                            //     Navigator.push(
                            //       context,
                            //       ScaleRoute(
                            //         page: Profile(
                            //           id: _id,
                            //         ),
                            //       ),
                            //     );
                            //   },
                            // ),
                            InkWell(
                              onTap: () {
                                Navigator.of(context)
                                    .push(ScaleRoute(page: ChangePassword()));
                              },
                              child: SizedBox(
                                child: Text(
                                  "Change Password",
                                  textAlign: TextAlign.end,
                                  style: Theme.of(context).textTheme.headlineSmall,
                                ),
                              ),
                            ),
                            InkWell(
                              child: SizedBox(
                                child: Text(
                                  "Logout",
                                  textAlign: TextAlign.end,
                                  style: Theme.of(context).textTheme.headlineSmall,
                                ),
                              ),
                              onTap: () {
                                showAlertDialog(context);
                              },
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  showOthersProfileDialog(BuildContext context) {
    showDialog<void>(
      barrierDismissible: true,
      context: context,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 80.0),
                child: Container(
                  height: MediaQuery.of(context).size.height / 6,
                  width: MediaQuery.of(context).size.width / 1.2,
                  decoration: BoxDecoration(
                      shape: BoxShape
                          .rectangle, // BoxShape.circle or BoxShape.retangle
                      //color: const Color(0xFF66BB6A),
                      boxShadow: [
                        BoxShadow(
                          color: Color.fromARGB(186, 179, 7, 7),
                          blurRadius: 20.0,
                        ),
                      ]),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      color: Colors.white,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(
                          left: 10.0, top: 20.0, right: 15.0),
                      child: ListView(
                        children: <Widget>[
                          GestureDetector(
                            onTap: () {
                              Navigator.of(context)
                                  .push(ScaleRoute(page: ChangePassword()));
                            },
                            child: Text(
                              "Change Password",
                              textAlign: TextAlign.end,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ),
                          SizedBox(
                            height: 10.0,
                          ),
                          GestureDetector(
                            child: Text(
                              "Logout",
                              textAlign: TextAlign.end,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            onTap: () {
                              showAlertDialog(context);
                            },
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  Widget getProfileImage(
      BuildContext context, String? email, String? password, String? rule) {
    return FutureBuilder(
      future: Utils.getStringValue('image'),
      builder: (BuildContext context, AsyncSnapshot<String?> snapshot) {
        if (snapshot.hasData) {
          // print('Profile Image: ${snapshot.data}');
          Utils.saveStringValue('image', snapshot.data!);
          return GestureDetector(
            onTap: () {
              rule == '2'
                  ? showStudentProfileDialog(context)
                  : showOthersProfileDialog(context);
            },
            child: Container(
              alignment: Alignment.center,
              child: CircleAvatar(
                radius: ScreenUtil().setSp(22),
                child: CachedNetworkImage(
                  imageUrl: InfixApi.root + snapshot.data!,
                  imageBuilder: (context, imageProvider) => Container(
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: imageProvider,
                        fit: BoxFit.cover,
                      ),
                      borderRadius: BorderRadius.all(Radius.circular(50)),
                    ),
                  ),
                  placeholder: (context, url) => CupertinoActivityIndicator(),
                  errorWidget: (context, url, error) => CachedNetworkImage(
                    imageUrl:
                        InfixApi.root + 'public/uploads/staff/demo/staff.jpg',
                    imageBuilder: (context, imageProvider) => Container(
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: imageProvider,
                          fit: BoxFit.cover,
                        ),
                        borderRadius: BorderRadius.all(Radius.circular(50)),
                      ),
                    ),
                    placeholder: (context, url) => CupertinoActivityIndicator(),
                    errorWidget: (context, url, error) => Icon(Icons.error),
                  ),
                ),
              ),
            ),
          );
        } else {
          return GestureDetector(
            onTap: () {
              rule == '2'
                  ? showStudentProfileDialog(context)
                  : showOthersProfileDialog(context);
            },
            child: Container(
              alignment: Alignment.center,
              child: CircleAvatar(
                radius: 22,
                child: CachedNetworkImage(
                  imageUrl: "https://i.imgur.com/7PqjiH7.jpeg",
                  imageBuilder: (context, imageProvider) => Container(
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: imageProvider,
                        fit: BoxFit.cover,
                      ),
                      borderRadius: BorderRadius.all(Radius.circular(50)),
                    ),
                  ),
                  placeholder: (context, url) => CupertinoActivityIndicator(),
                  errorWidget: (context, url, error) => Icon(Icons.error),
                ),
              ),
            ),
          );
        }
      },
    );
  }

  Future<String> getImageUrl(String email, String password, String rule) async {
    var image = 'http://saskolhmg.com/images/studentprofile.png';

    var response = await http.get(Uri.parse(InfixApi.login(email, password)),
        headers: Utils.setHeader(_token.toString()));

    if (response.statusCode == 200) {
      Map<String, dynamic>? user = (jsonDecode(response.body) as Map?) as Map<String, dynamic>?;
      if (rule == '2')
        image = InfixApi.root + user!['data']['userDetails']['student_photo'];
      else if (rule == '3')
        image = InfixApi.root + user!['data']['userDetails']['fathers_photo'];
      else
        image = InfixApi.root + user!['data']['userDetails']['staff_photo'];
    }
    return image == InfixApi.root
        ? 'http://saskolhmg.com/images/studentprofile.png'
        : '$image';
  }

  Future<int?> getNotificationCount(int id) async {
    int? count = 0;

    var response = await http.get(Uri.parse(InfixApi.getMyNotifications(id)),
        headers: Utils.setHeader(_token.toString()));

    if (response.statusCode == 200) {
      Map<String, dynamic> notifications = (jsonDecode(response.body) as Map) as Map<String, dynamic>;
      count = notifications['data']['unread_notification'];
      // count = 120;
    } else {
      print('Error retrieving from api');
      count = 0;
    }
    return count;
  }

  Future<int?> getNoticeCount(int id, int schoolId) async {
    int? count = 0;

    var response = await http.get(
        Uri.parse(InfixApi.getNoticeCount(id, schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(InfixApi.getNoticeCount(id, schoolId));
    if (response.statusCode == 200) {
      print(response.body);
      Map<String, dynamic> notifications = (jsonDecode(response.body) as Map) as Map<String, dynamic>;
      count = notifications['data'];

      // count = 120;
    } else {
      print('Error retrieving from api');
      count = 0;
    }
    return count;
  }

  Future<UserNotificationList> getNotifications(int id) async {
    final response = await http.get(Uri.parse(InfixApi.getMyNotifications(id)),
        headers: Utils.setHeader(_token.toString()));

    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      return UserNotificationList.fromJson(jsonData['data']['notifications']);
    } else {
      throw Exception('failed to load');
    }
  }

  @override
  void initState() {
    Utils.getStringValue('token').then((value) {
      _token = value;
    });
    Utils.getStringValue('email').then((value) {
      _email = value;
    });
    Utils.getStringValue('password').then((value) {
      _password = value;
    });
    Utils.getStringValue('schoolName').then((value) {
      schoolName = value;
    });
    Utils.getStringValue('schoolId').then((schoolId) {
      schoolId = schoolId;
      Utils.getStringValue('id').then((value) {
        _id = value;
        notificationCount = getNotificationCount(int.parse(_id!));
        noticeCount = getNoticeCount(int.parse(_id!), int.parse(schoolId!));
      });
    });
    Utils.getStringValue('rule').then((value) {
      _rule = value;
    });

    Utils.getStringValue('isAdministrator').then((value) {
      isAdministrator = value;
    });
    Utils.getIntValue('locale').then((value) {
      setState(() {
        rtlValue = value;
      });
    });
    super.initState();
  }

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Color.fromARGB(255, 255, 190, 0),
    ));
    
    return Container(
      height: 100.h,
      child: StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          if (i < 1) {
            //if you don't set any condition here setState call again and again
            Utils.getStringValue('lang').then((value) {
              if (value == null) {
                Utils.getTranslatedLanguage('en', widget.title).then((val) {
                  print(val);
                  setState(() => widget.title = val);
                  i++;
                });
              } else {
                Utils.getTranslatedLanguage(value, widget.title).then((val) {
                  print(val);
                  setState(() => widget.title = val);
                  i++;
                });
              }
            });
          }
          return PreferredSize(
            preferredSize: Size.fromHeight(100.h),
            child: AppBar(
              centerTitle: false,
              automaticallyImplyLeading: false,
              backgroundColor: Color.fromARGB(255, 255, 190, 0),
              elevation: 0.0,
              flexibleSpace: Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(AppConfig.appToolbarBackground),
                    //fit: BoxFit.fill,
                    opacity: 0.05,
                  ),
                  color: Color.fromARGB(255, 255, 190, 0),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            _homeIndicator == 0
                                ? Material(
                                    color: Colors.transparent,
                                    child: Container(
                                      height: 30.h,
                                      width: 50.w,
                                      child: IconButton(
                                          tooltip: 'Drawer',
                                          icon: Icon(
                                            Icons.list,
                                            size: ScreenUtil().setSp(30),
                                          ),
                                          onPressed: () {
                                            scaffoldKey!.currentState!.openDrawer();
                                          }),
                                    ),
                                  )
                                : Material(
                                    color: Colors.transparent,
                                    child: Container(
                                      height: 70.h,
                                      width: 70.w,
                                      child: IconButton(
                                          tooltip: 'Back',
                                          icon: Icon(
                                            Icons.arrow_back,
                                            size: ScreenUtil().setSp(20),
                                          ),
                                          onPressed: () {
                                            navigateToPreviousPage(context);
                                          }),
                                    ),
                                  ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(left: 0.0),
                                child: Text(
                                  widget.title!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium!
                                      .copyWith(
                                          fontSize: ScreenUtil().setSp(20),
                                          color: Colors.black),
                                ),
                              ),
                            ),
                            Container(
                              width: ScreenUtil().setWidth(50),
                              height: ScreenUtil().setHeight(50),
                              child: FutureBuilder<dynamic>(
                                  future: noticeCount,
                                  builder: (context, snapshot) {
                                    if (snapshot.hasData) {
                                      return InkWell(
                                        onTap: () {
                                          _rule != '2'
                                              ? Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                      builder: ((context) {
                                                  return ViewNoticeScreen();
                                                })))
                                              : Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                      builder: ((context) {
                                                  return StudentViewNoticeScreen(
                                                      _id);
                                                })));
                                        },
                                        customBorder: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(50),
                                        ),
                                        child: Stack(
                                          children: [
                                            Align(
                                              alignment: Alignment.center,
                                              child: Icon(
                                                FontAwesomeIcons.solidMessage,
                                                size: ScreenUtil().setSp(30),
                                              ),
                                            ),
                                            Positioned(
                                              top: 5,
                                              right: 5,
                                              child: Container(
                                                width: ScreenUtil().setWidth(20),
                                                height: ScreenUtil().setWidth(20),
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                    colors: [
                                                      Color.fromARGB(
                                                          255, 255, 249, 161),
                                                      Colors.white
                                                    ],
                                                  ),
                                                  borderRadius: BorderRadius.all(
                                                      Radius.circular(50)),
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    snapshot.data >= 99
                                                        ? "99+"
                                                        : snapshot.data
                                                            .toString(),
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .displaySmall!
                                                        .copyWith(
                                                          color: Colors.black,
                                                          fontSize: ScreenUtil()
                                                              .setSp(12),
                                                        ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    } else {
                                      return InkWell(
                                        onTap: () {
                                          _rule != '2'
                                              ? Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                      builder: ((context) {
                                                  return ViewNoticeScreen();
                                                })))
                                              : Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                      builder: ((context) {
                                                  return StudentViewNoticeScreen(
                                                      _id);
                                                })));
                                        },
                                        customBorder: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(50),
                                        ),
                                        child: Stack(
                                          children: [
                                            Align(
                                                alignment: Alignment.center,
                                                child: Icon(
                                                  FontAwesomeIcons.solidMessage,
                                                  size: ScreenUtil().setSp(30),
                                                )),
                                            Positioned(
                                              top: 5,
                                              right: 5,
                                              child: Container(
                                                width: ScreenUtil().setWidth(20),
                                                height: ScreenUtil().setWidth(20),
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                    colors: [
                                                      Color.fromARGB(
                                                          255, 255, 249, 161),
                                                      Colors.white
                                                    ],
                                                  ),
                                                  borderRadius: BorderRadius.all(
                                                      Radius.circular(50)),
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    "0",
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .displaySmall!
                                                        .copyWith(
                                                          color: Colors.black,
                                                          fontSize: ScreenUtil()
                                                              .setSp(12),
                                                        ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }
                                  }),
                            ),
                            Container(
                              width: ScreenUtil().setWidth(50),
                              height: ScreenUtil().setHeight(50),
                              child: FutureBuilder(
                                  future: notificationCount,
                                  builder: (context, countSnap) {
                                    if (countSnap.hasData) {
                                      return InkWell(
                                        onTap: () {
                                          setState(() {
                                            notificationCount =
                                                getNotificationCount(
                                                    int.parse(_id!));
                                          });
                                          buildNotificationDialog(context, _id);
                                        },
                                        customBorder: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(50),
                                        ),
                                        child: Stack(
                                          children: [
                                            Align(
                                                alignment: Alignment.center,
                                                child: Icon(
                                                  FontAwesomeIcons.solidBell,
                                                  size: ScreenUtil().setSp(30),
                                                )),
                                            Positioned(
                                              top: 5,
                                              right: 5,
                                              child: Container(
                                                width: ScreenUtil().setWidth(20),
                                                height: ScreenUtil().setWidth(20),
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                    colors: [
                                                      Color.fromARGB(
                                                          255, 255, 249, 161),
                                                      Colors.white
                                                    ],
                                                  ),
                                                  borderRadius: BorderRadius.all(
                                                      Radius.circular(50)),
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    int.parse(countSnap.data.toString()) >= 99
                                                        ? "99+"
                                                        : countSnap.data
                                                            .toString(),
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .displaySmall!
                                                        .copyWith(
                                                          color: Colors.black,
                                                          fontSize: ScreenUtil()
                                                              .setSp(12),
                                                        ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    } else {
                                      return InkWell(
                                        onTap: () {},
                                        customBorder: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(50),
                                        ),
                                        child: Stack(
                                          children: [
                                            Align(
                                                alignment: Alignment.center,
                                                child: Icon(
                                                  FontAwesomeIcons.solidBell,
                                                  size: ScreenUtil().setSp(30),
                                                )),
                                            Positioned(
                                              top: 5,
                                              right: 5,
                                              child: Container(
                                                width: ScreenUtil().setWidth(20),
                                                height: ScreenUtil().setWidth(20),
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                    colors: [
                                                      Color.fromARGB(
                                                          255, 255, 249, 161),
                                                      Colors.white
                                                    ],
                                                  ),
                                                  borderRadius: BorderRadius.all(
                                                      Radius.circular(50)),
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    "0",
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .displaySmall!
                                                        .copyWith(
                                                          color: Colors.white,
                                                          fontSize: ScreenUtil()
                                                              .setSp(12),
                                                        ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }
                                  }),
                            ),
                            SizedBox(
                              width: 5,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(right: 10.0),
                              child: FutureBuilder(
                                future: Utils.getStringValue('email'),
                                builder: (BuildContext context,
                                    AsyncSnapshot<String?> snapshot) {
                                  return getProfileImage(
                                      context, _email, _password, _rule);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
