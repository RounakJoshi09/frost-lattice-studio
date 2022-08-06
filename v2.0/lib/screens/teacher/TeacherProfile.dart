// Dart imports:
import 'dart:async';
import 'dart:convert';
// import 'dart:developer';
import 'dart:io';

// Flutter imports:
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:dio/dio.dart';
import 'package:file_utils/file_utils.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:infixedu/utils/server/ProfileServiceTeacher.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permissions_plugin/permissions_plugin.dart';
import 'package:url_launcher/url_launcher.dart';

// Project imports:
import 'package:infixedu/screens/student/studyMaterials/StudyMaterialViewer.dart';
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/FunctinsData.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/InfixMap.dart';
import 'package:infixedu/utils/model/UserDetails.dart';
import 'package:infixedu/utils/server/ProfileService.dart';
import 'package:infixedu/utils/widget/ProfileListRow.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';
import 'package:infixedu/utils/widget/ShimmerListWidget.dart';

// ignore: must_be_immutable
class TeacherProfile extends StatefulWidget {
  @override
  _TeacherProfileState createState() => _TeacherProfileState();
}

class _TeacherProfileState extends State<TeacherProfile> {
  bool isPersonal = false;
  bool isParents = false;
  bool isTransport = false;
  bool isOthers = false;
  String section = 'personal';
  String _email;
  String _password;
  String id;
  String image;
  String schoolId;
  String _token;
  ProfileServiceTeacher profileService;
  UserDetails userDetails;
  var progress = "";
  var received;
  static List<Tab> tabs = <Tab>[
    Tab(
      text: 'Personal'.toUpperCase(),
    ),
  ];

  @override
  void initState() {
    print("Profile $schoolId");
    Utils.getStringValue('token').then((value) {
      _token = value;
    });
    super.initState();
  }

  @override
  void didChangeDependencies() {
    Utils.getStringValue('email').then((value) {
      setState(() {
        _email = value;
      });
    });
    // Utils.getStringValue('schoolId').then((value) {
    //   setState(() {
    //     schoolId = value;
    //   });
    // });
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Colors.indigo, //or set color with: Color(0xFF0000FF)
    ));

    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
        appBar: CustomAppBarWidget(title: 'Profile'),
        backgroundColor: Colors.white,
        body: Column(
          children: <Widget>[
            Container(
              width: MediaQuery.of(context).size.width,
              padding:
                  EdgeInsets.only(left: 18, top: 40, right: 18, bottom: 30),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: <Widget>[
                  FutureBuilder(
                    future: Utils.getStringValue('image'),
                    builder:
                        (BuildContext context, AsyncSnapshot<String> snapshot) {
                      if (snapshot.hasData) {
                        return Container(
                          alignment: Alignment.center,
                          child: CircleAvatar(
                            radius: ScreenUtil().setSp(25),
                            child: CachedNetworkImage(
                              imageUrl: image == null
                                  ? InfixApi.root + snapshot.data
                                  : image,
                              imageBuilder: (context, imageProvider) =>
                                  Container(
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    image: imageProvider,
                                    fit: BoxFit.cover,
                                  ),
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(50)),
                                ),
                              ),
                              placeholder: (context, url) =>
                                  CupertinoActivityIndicator(),
                              errorWidget: (context, url, error) =>
                                  CachedNetworkImage(
                                imageUrl: InfixApi.root +
                                    'public/uploads/staff/demo/staff.jpg',
                                imageBuilder: (context, imageProvider) =>
                                    Container(
                                  decoration: BoxDecoration(
                                    image: DecorationImage(
                                      image: imageProvider,
                                      fit: BoxFit.cover,
                                    ),
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(50)),
                                  ),
                                ),
                                placeholder: (context, url) =>
                                    CupertinoActivityIndicator(),
                                errorWidget: (context, url, error) =>
                                    Icon(Icons.error),
                              ),
                            ),
                          ),
                        );
                        // return Align(
                        //   child: CircleAvatar(
                        //     radius: ScreenUtil().setSp(25.0),
                        //     backgroundImage: NetworkImage(image == null
                        //         ? InfixApi.root + snapshot.data
                        //         : image),
                        //     backgroundColor: Colors.transparent,
                        //   ),
                        // );
                      } else {
                        return Align(
                          alignment: Alignment.bottomRight,
                          child: CircleAvatar(
                            radius: 25.0,
                            backgroundImage: NetworkImage(
                                'http://saskolhmg.com/images/studentprofile.png'),
                            backgroundColor: Colors.transparent,
                          ),
                        );
                      }
                    },
                  ),
                  SizedBox(
                    width: 15.0,
                  ),
                  Expanded(child: getProfileHeader(schoolId)),
                ],
              ),
            ),
            Expanded(
              child: PreferredSize(
                preferredSize: Size.fromHeight(10),
                child: DefaultTabController(
                  length: tabs.length,
                  initialIndex: 0,
                  child: Builder(
                    builder: (context) {
                      final TabController tabController =
                          DefaultTabController.of(context);
                      tabController.addListener(() {
                        if (tabController.indexIsChanging) {
                          print(tabController.index);
                        }
                      });
                      return Scaffold(
                        backgroundColor: Colors.white,
                        appBar: AppBar(
                          automaticallyImplyLeading: false,
                          backgroundColor: Colors.white,
                          // shadowColor: Colors.purple,
                          elevation: 0,
                          title: TabBar(
                            labelColor: Color(0xff415094),
                            labelPadding: EdgeInsets.all(5),
                            indicatorColor: Colors.purple,
                            indicatorWeight: 3,
                            tabs: tabs,
                            labelStyle: Theme.of(context)
                                .textTheme
                                .headline6
                                .copyWith(
                                    color: Color(0xff415094),
                                    fontSize: ScreenUtil().setSp(11),
                                    fontWeight: FontWeight.bold),
                            unselectedLabelStyle: Theme.of(context)
                                .textTheme
                                .headline6
                                .copyWith(
                                    color: Color(0xff415094),
                                    fontSize: ScreenUtil().setSp(11),
                                    fontWeight: FontWeight.bold),
                            unselectedLabelColor: Color(0xff415094),
                          ),
                        ),
                        body: Column(
                          children: [
                            Container(
                              height: 15.0,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0xffe8d6fd).withOpacity(0.5),
                                      Colors.white
                                    ]),
                              ),
                            ),
                            Expanded(
                              child: TabBarView(
                                children: [
                                  getProfileList(0, schoolId),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ignore: missing_return
  String buildGuardianPhoto(UserDetails userDetails) {
    if (userDetails.relation == 'Father') {
      if (userDetails.fathersPhoto == null || userDetails.fathersPhoto == '') {
        return InfixApi.root + 'public/uploads/staff/demo/staff.jpg';
      } else {
        return InfixApi.root + userDetails.fathersPhoto;
      }
    } else if (userDetails.relation == 'Mother') {
      if (userDetails.mothersPhoto == null || userDetails.mothersPhoto == '') {
        return InfixApi.root + 'public/uploads/staff/demo/staff.jpg';
      } else {
        return InfixApi.root + userDetails.mothersPhoto;
      }
    } else {
      if (userDetails.guardiansPhoto == null ||
          userDetails.guardiansPhoto == '') {
        return InfixApi.root + 'public/uploads/staff/demo/staff.jpg';
      } else {
        return InfixApi.root + userDetails.guardiansPhoto;
      }
    }
  }

  Widget getProfileList(int index, String _schoolId) {
    print("Profile Header $_schoolId");
    return Container(
      height: MediaQuery.of(context).size.height,
      margin: EdgeInsets.symmetric(horizontal: 22),
      color: Colors.white,
      child: FutureBuilder(
        future: Utils.getStringValue('password'),
        builder: (context, snapshot) {
          _password = snapshot.data;
          profileService =
              ProfileServiceTeacher(email: _email, password: _password);

          return FutureBuilder(
            future: profileService.fetchPersonalServices(index),
            builder:
                (BuildContext context, AsyncSnapshot<List<InfixMap>> snapshot) {
              if (snapshot.hasData) {
                return ListView.builder(
                  itemCount: snapshot.data.length,
                  itemBuilder: (BuildContext context, int index) {
                    return ProfileRowList(
                        snapshot.data[index].key, snapshot.data[index].value);
                  },
                );
              } else {
                return ShimmerList(
                  itemCount: 4,
                  height: 30,
                );
              }
            },
          );
        },
      ),
    );
  }

  Widget getProfileHeader(String _schoolId) {
    print("Profile Header $_schoolId");
    return FutureBuilder(
        future: Utils.getStringValue('password'),
        builder: (context, snapshot) {
          _password = snapshot.data;
          profileService =
              ProfileServiceTeacher(email: _email, password: _password);

          return FutureBuilder(
            future: profileService.fetchPersonalServices(4),
            builder: (context, snapshot1) {
              if (snapshot1.hasData) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      snapshot1.data[0].value,
                      style: Theme.of(context).textTheme.headline5.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: ScreenUtil().setSp(14),
                          ),
                    ),
                    SizedBox(
                      height: 10.h,
                    ),
                    Text(
                      'Staff Number | ' + snapshot1.data[1].value,
                      style: Theme.of(context).textTheme.headline6.copyWith(
                            color: Color(0xFF727FC8),
                            fontWeight: FontWeight.normal,
                            fontSize: ScreenUtil().setSp(14),
                          ),
                    ),
                    SizedBox(
                      height: 10.h,
                    ),
                    // Text(
                    //   'Roll : ' +
                    //       snapshot1.data[3].value.toString() +
                    //       ' | Admission : ' +
                    //       snapshot1.data[4].value.toString(),
                    //   style: Theme.of(context).textTheme.headline6.copyWith(
                    //         color: Color(0xFF727FC8),
                    //         fontWeight: FontWeight.normal,
                    //         fontSize: ScreenUtil().setSp(12),
                    //       ),
                    // ),
                  ],
                );
              } else {
                return ShimmerList(
                  itemCount: 3,
                  height: 10,
                );
              }
            },
          );
        });
  }

  void navigateToPreviousPage(BuildContext context) {
    Navigator.pop(context);
  }

  Future<String> getImageUrl(String email, String password, String rule) async {
    var image = 'https://i.imgur.com/BoN9kdC.png';

    var response = await http.get(Uri.parse(InfixApi.login(email, password)));

    if (response.statusCode == 200) {
      Map<String, dynamic> user = jsonDecode(response.body) as Map;

      if (rule == '2')
        image = user['data']['userDetails']['student_photo'];
      else
        image = user['data']['userDetails']['staff_photo'];
    }
    return InfixApi.root + '$image';
  }

  showDownloadAlertDialog(BuildContext context, String title, String fileUrl) {
    // set up the buttons
    Widget cancelButton = TextButton(
      child: Text("No"),
      onPressed: () {
        Navigator.of(context, rootNavigator: true).pop('dialog');
      },
    );
    Widget yesButton = TextButton(
      child: Text("Download"),
      onPressed: () {
        downloadFile(fileUrl, context, title);
        Navigator.of(context, rootNavigator: true).pop('dialog');
      },
    );

    // set up the AlertDialog
    AlertDialog alert = AlertDialog(
      title: Text(
        "Download",
        style: Theme.of(context).textTheme.headline5,
      ),
      content: Text("Would you like to download the file?"),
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

  Future<void> downloadFile(
      String url, BuildContext context, String title) async {
    Dio dio = Dio();

    String dirloc = "";
    if (Platform.isAndroid) {
      dirloc = "/sdcard/download/";
    } else {
      dirloc = (await getApplicationDocumentsDirectory()).path;
    }
    Utils.showToast(dirloc);

    try {
      FileUtils.mkdir([dirloc]);
      Utils.showToast("Downloading...");

      await dio.download(
          InfixApi.root + url, dirloc + AppFunction.getExtention(url),
          options: Options(headers: {HttpHeaders.acceptEncodingHeader: "*"}),
          onReceiveProgress: (receivedBytes, totalBytes) async {
        received = ((receivedBytes / totalBytes) * 100);
        progress =
            ((receivedBytes / totalBytes) * 100).toStringAsFixed(0) + "%";
        if (received == 100.0) {
          if (url.contains('.pdf')) {
            Utils.showToast(
                "Download Completed. File is also available in your download folder.");
            Navigator.push(
                context,
                ScaleRoute(
                    page: DownloadViewer(
                        title: title, filePath: InfixApi.root + url)));
          } else {
            await canLaunch(InfixApi.root + url)
                ? await launch(InfixApi.root + url)
                : throw 'Could not launch ${InfixApi.root + url}';
          }
          Utils.showToast(
              "Download Completed. File is also available in your download folder.");
        }
      });
    } catch (e) {
      print(e);
    }
    progress = "Download Completed.Go to the download folder to find the file";
  }

  Future<void> checkPermissions(BuildContext context) async {
    Map<Permission, PermissionState> permission =
        await PermissionsPlugin.checkPermissions([
      Permission.WRITE_EXTERNAL_STORAGE,
    ]);

    if (permission[Permission.WRITE_EXTERNAL_STORAGE] !=
        PermissionState.GRANTED) {
      try {
        permission = await PermissionsPlugin.requestPermissions([
          Permission.WRITE_EXTERNAL_STORAGE,
        ]);
      } on Exception {
        debugPrint("Error");
      }

      if (permission[Permission.WRITE_EXTERNAL_STORAGE] ==
          PermissionState.GRANTED)
        print("write  permission ok");
      else
        permissionsDenied(context);
    } else {
      print("write permission ok");
    }
  }

  void permissionsDenied(BuildContext context) {
    showDialog(
        context: context,
        builder: (BuildContext _context) {
          return SimpleDialog(
            title: const Text("Permission denied"),
            children: <Widget>[
              Container(
                padding:
                    EdgeInsets.only(left: 30, right: 30, top: 15, bottom: 15),
                child: const Text(
                  "You must grant all permission to use this application",
                  style: TextStyle(fontSize: 18, color: Colors.black54),
                ),
              )
            ],
          );
        });
  }
}

class ProfileDetailsRow extends StatelessWidget {
  ProfileDetailsRow({this.title, this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title ?? "",
                  style: Theme.of(context).textTheme.subtitle2.copyWith(
                        color: Color(0xff727fc8),
                        fontWeight: FontWeight.normal,
                        fontSize: ScreenUtil().setSp(12),
                      ),
                ),
                SizedBox(
                  height: 12.0.h,
                ),
                Container(
                  height: 0.2.h,
                  decoration: BoxDecoration(
                    color: Color(0xFF828BB2),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 15.w,
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value ?? "",
                  textAlign: TextAlign.start,
                  style: Theme.of(context).textTheme.subtitle2.copyWith(
                        color: Color(0xff727fc8),
                        fontWeight: FontWeight.normal,
                        fontSize: ScreenUtil().setSp(12),
                      ),
                ),
                SizedBox(
                  height: 12.0.h,
                ),
                Container(
                  height: 0.2.h,
                  decoration: BoxDecoration(
                    color: Color(0xFF828BB2),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ParentsDetailsRow extends StatelessWidget {
  final String title;
  final String value;

  ParentsDetailsRow({this.title, this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title ?? "",
                  textAlign: TextAlign.start,
                  style: Theme.of(context).textTheme.subtitle2.copyWith(
                        color: Color(0xff727fc8),
                        fontWeight: FontWeight.normal,
                        fontSize: ScreenUtil().setSp(12),
                      ),
                ),
                SizedBox(
                  height: 12.0.h,
                ),
                Container(
                  height: 0.2.h,
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Color(0xFF828BB2),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 10.w,
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isNullOrEmpty(value) ? "" : value,
                  textAlign: TextAlign.start,
                  style: Theme.of(context).textTheme.subtitle2.copyWith(
                        color: Color(0xff727fc8),
                        fontWeight: FontWeight.normal,
                        fontSize: ScreenUtil().setSp(12),
                      ),
                ),
                SizedBox(
                  height: 12.0.h,
                ),
                Container(
                  height: 0.2.h,
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Color(0xFF828BB2),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

bool isNullOrEmpty(Object o) => o == null || o == "";
