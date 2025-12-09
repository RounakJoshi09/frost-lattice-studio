// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:infixedu/screens/parent/ChildDashboardScreen.dart';
import 'package:infixedu/utils/FunctinsData.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/Child.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ignore: must_be_immutable

Future<bool> saveStringValue(String key, String value) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  return prefs.setString(key, value);
}

class ChildRow extends StatefulWidget {
  Child child;
  String? token;
  String? schoolId;
  String? parentId;
  ChildRow(this.parentId, this.child, this.token, this.schoolId);

  @override
  _ChildRowState createState() =>
      _ChildRowState(parentId, child, token, schoolId);
}

class _ChildRowState extends State<ChildRow> {
  Child child;
  String? token;
  String? parentId;
  String? schoolId;
  _ChildRowState(this.parentId, this.child, this.token, this.schoolId);

  @override
  Widget build(BuildContext context) {
    String image = (child.photo == null || child.photo == "")
        ? "http://saskolhmg.com/images/studentprofile.png"
        : InfixApi.root + child.photo!;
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
                token,
                child.name,
                schoolId,
                parentId));
        Navigator.pushReplacement(context, route);
      },
      splashColor: Colors.purple.shade200,
      child: Column(
        children: <Widget>[
          ListTile(
            leading: CircleAvatar(
              radius: 25.0,
              backgroundImage: NetworkImage(image),
              backgroundColor: Colors.grey,
            ),
            title: Text(
              child.name!,
              style: Theme.of(context).textTheme.titleSmall!.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Color(0xff415094),
                  ),
            ),
            subtitle: Text(
                'Class : ${child.className} | Section : ${child.sectionName}',
                style: Theme.of(context).textTheme.headlineMedium),
          ),
          Container(
            height: 0.5,
            margin: EdgeInsets.only(top: 10.0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.centerRight,
                  end: Alignment.centerLeft,
                  colors: [Colors.purple, Colors.deepPurple]),
            ),
          )
        ],
      ),
    );
  }
}
