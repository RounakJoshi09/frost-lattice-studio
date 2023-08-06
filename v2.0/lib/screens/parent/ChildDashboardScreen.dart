//Dart Import
import 'dart:convert';
// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:infixedu/config/app_config.dart';
// Package imports:
import 'package:http/http.dart' as http;
// Project imports:
import 'package:infixedu/utils/CardItem.dart';
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/FunctinsData.dart';
import 'package:infixedu/utils/model/Child.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';

// ignore: must_be_immutable
class ChildHome extends StatefulWidget {
  var _titles;
  var _images;
  dynamic id;
  String profileImage;
  String? token;
  String? name;
  String? schoolId;
  String? parentId;
  ChildHome(this._titles, this._images, this.id, this.profileImage, this.token,
      this.name, this.schoolId, this.parentId);

  @override
  _ChildHomeState createState() =>
      _ChildHomeState(id, _titles, _images, token, name, schoolId, parentId);
}

class _ChildHomeState extends State<ChildHome> {
  bool? isTapped;
  dynamic currentSelectedIndex;
  var _titles;
  var _images;
  String? _token;
  String? _name;
  String? _schoolId;
  dynamic _id;
  String? _parentId;
  Future<ChildList>? childs;
  _ChildHomeState(this._id, this._titles, this._images, this._token, this._name,
      this._schoolId, this._parentId);

  @override
  void initState() {
    super.initState();
    childs = getAllStudent(_parentId.toString());
    isTapped = false;
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Color.fromARGB(
          255, 255, 190, 0), //or set color with: Color(0xFF0000FF)
    ));
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    systemNavigationBarColor: Color.fromARGB(255, 255, 213, 88),
  ));
    final scaffoldKey = GlobalKey<ScaffoldState>();
    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
        key: scaffoldKey,
        //  appBar: AppBar(title: Text('Navreet Sharma')),
        drawer: childListDrawer(),
        appBar: CustomAppBarWidget(
            title: _name, scaffoldKey: scaffoldKey, homeIndicator: 0),

        body: Container(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: GridView.builder(
            itemCount: _titles.length,
            gridDelegate:
                SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
            itemBuilder: (context, index) {
              return CustomWidget(
                index: index,
                isSelected: currentSelectedIndex == index,
                onSelect: () {
                  setState(() {
                    currentSelectedIndex = index;
                    print("widget.id.toString()");
                    print(widget.id.toString());
                    AppFunction.getDashboardPage(context, _titles[index],
                        id: widget.id.toString(),
                        image: widget.profileImage,
                        schoolId: _schoolId,
                        token: _token);
                  });
                },
                headline: _titles[index],
                icon: _images[index],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget childListDrawer() {
    return Drawer(
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                  height: (MediaQuery.of(context).size.height) / 4,
                  width: double.infinity,
                  decoration: BoxDecoration(
                      image: DecorationImage(
                    image: AssetImage(AppConfig.splashScreenBackground),
                    fit: BoxFit.cover,
                  ))),
              Container(
                child: Text(
                  "Child List",
                  style: TextStyle(
                      fontFamily: 'popins',
                      fontSize: 25,
                      fontWeight: FontWeight.w300,
                      color: Colors.black54),
                ),
              )
            ],
          ),
          SizedBox(
            height: 2,
          ),
          SingleChildScrollView(
            child: Container(
              height: ((MediaQuery.of(context).size.height)) / 4,
              width: double.infinity,
              child: FutureBuilder<ChildList>(
                future: childs,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    print(snapshot.data!.students);
                    return ListView.builder(
                      itemCount: snapshot.data!.students.length,
                      itemBuilder: (context, index) {
                        print("XYZ");
                        Child child = snapshot.data!.students[index];
                        String image = child.photo == "" || child.photo == null
                            ? "http://saskolhmg.com/images/studentprofile.png"
                            : InfixApi.root + child.photo!;
                        print(child.name);
                        return InkWell(
                          onTap: () {
                            print("Child User_id->");
                            print(child.user_id);
                            Route route = MaterialPageRoute(
                                builder: (context) => ChildHome(
                                    AppFunction.students,
                                    AppFunction.studentIcons,
                                    child.user_id,
                                    image,
                                    _token,
                                    child.name,
                                    _schoolId,
                                    _parentId));
                            Navigator.pushReplacement(context, route);
                          },
                          splashColor: Colors.purple.shade200,
                          child: Column(
                            children: [
                              Container(
                                height: 0.5,
                                margin: EdgeInsets.only(bottom: 5.0),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                      begin: Alignment.centerRight,
                                      end: Alignment.centerLeft,
                                      colors: [
                                        Colors.purple,
                                        Colors.deepPurple
                                      ]),
                                ),
                              ),
                              ListTile(
                                leading: CircleAvatar(
                                  radius: 10.0,
                                  backgroundImage: NetworkImage(image),
                                  backgroundColor: Colors.red,
                                ),
                                title: Text(
                                  child.name!,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall!
                                      .copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xff415094),
                                      ),
                                ),
                              ),
                              Container(
                                height: 0.5,
                                margin: EdgeInsets.only(top: 5.0),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                      begin: Alignment.centerRight,
                                      end: Alignment.centerLeft,
                                      colors: [
                                        Colors.purple,
                                        Colors.deepPurple
                                      ]),
                                ),
                              )
                            ],
                          ),
                        );
                      },
                    );
                  } else {
                    return Center(child: CupertinoActivityIndicator());
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<ChildList> getAllStudent(String id) async {
    // print(_schoolId);
    print(InfixApi.getParentChildList(id, _schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getParentChildList(id, _schoolId)),
        headers: Utils.setHeader(_token.toString()));
    //print(id);
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);

      return ChildList.fromJson(jsonData['data']);
    } else {
      throw Exception('Failed to load');
    }
  }
}

//Future<String> getImageUrl(String email, String password, String rule) async {
//  var image = 'https://i.imgur.com/BoN9kdC.png';
//
//  var response = await http.get(InfixApi.login(email, password));
//
//  if (response.statusCode == 200) {
//    Map<String, dynamic> user = jsonDecode(response.body) as Map;
//
//    if (rule == '2')
//      image = InfixApi.root + user['data']['userDetails']['student_photo'];
//    else
//      image = InfixApi.root + user['data']['userDetails']['staff_photo'];
//  }
//  return '$image';
//}

void navigateToPreviousPage(BuildContext context) {
  Navigator.pop(context);
}
