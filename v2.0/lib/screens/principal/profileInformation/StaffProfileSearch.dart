// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:flutter_cupertino_date_picker_fork/flutter_cupertino_date_picker_fork.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/custom_widgets/CustomRadioButton/AllColors.dart';
import 'package:infixedu/utils/model/DailyAttendanceReportModel.dart';
import 'package:infixedu/utils/widget/DailyStaffAttendanceReportRow.dart';
import 'package:infixedu/utils/widget/StaffInfoRow.dart';

import '../../../utils/model/StaffProfileInfo.dart';

class StaffProfileSearch extends StatefulWidget {
  @override
  _StaffProfileSearchState createState() => _StaffProfileSearchState();
}

class _StaffProfileSearchState extends State<StaffProfileSearch> {
  String? _id;

  String? messageToaster;
  String? _token;
  String? _schoolId;
  bool showLoader = true;
  bool _onlyAbsent = false;
  Future<StaffProfileList>? staffProfileList;
  TextEditingController searchController = new TextEditingController(text: '');
  String _searchString = '';
  List<String> staffType = ['Teaching', 'Non-Teaching'];
  String? _selectedStaffType = 'Teaching';
  @override
  void initState() {
    super.initState();

    Utils.getStringValue('token').then((value) {
      setState(() {
        _token = value;
      });
      Utils.getStringValue('id').then((value) {
        _id = value;
        Utils.getStringValue('schoolId').then((value) {
          setState(() {
            _schoolId = value;
            staffProfileList = getAllStaff(_schoolId);

          });
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
      statusBarColor:
          AllColors.mainColor, //or set color with: Color(0xFF0000FF)
    ));

    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
        appBar: CustomAppBarWidget(
          title: 'Staff List',
        ),
        backgroundColor: Colors.white,
        body: Padding(
          padding: const EdgeInsets.all(5.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              getStaffTypeDropDown(staffType),
              Container(
                height: 60,
                child: Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: TextFormField(
                    onChanged: (text) {
                      setState(() {
                        _searchString = text;
                      });
                    },
                    keyboardType: TextInputType.text,
                    style: Theme.of(context).textTheme.headlineMedium,
                    controller: searchController,
                    decoration: InputDecoration(
                        hintText: "Search By Name",
                        labelText: "Search By Name",
                        labelStyle:
                            Theme.of(context).textTheme.headlineMedium,
                        errorStyle: TextStyle(
                            color: Colors.pinkAccent, fontSize: 15.0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5.0),
                        )),
                  ),
                ),
              ),
              _schoolId != null
                  ? Expanded(
                      child: Padding(
                          padding: EdgeInsets.only(top: 8.0),
                          child:
                              FutureBuilder<StaffProfileList>(
                            future: staffProfileList,
                            builder: ((context, snapshot) {
                              if (snapshot.hasData && showLoader == false) {
                                return ListView.builder(
                                  itemCount: snapshot
                                      .data!.staffList.length,
                                  itemBuilder: (context, index) {
                                    if (_selectedStaffType == 'Teaching') {
                                      return snapshot
                                                      .data!
                                                      .staffList[
                                                          index]
                                                      .roleId ==
                                                  4 ||
                                              snapshot
                                                      .data!
                                                      .staffList[
                                                          index]
                                                      .roleId ==
                                                  9
                                          ? snapshot
                                                  .data!
                                                  .staffList[
                                                      index]
                                                  .name!
                                                  .toLowerCase()
                                                  .contains(_searchString
                                                      .toLowerCase())
                                              ? StaffInfoRow(
                                                  snapshot.data!.staffList[index],
                                                  _token,
                                                  _schoolId)
                                              : Container()
                                          : Container();
                                    } else {
                                      return snapshot
                                                      .data!
                                                      .staffList[
                                                          index]
                                                      .roleId !=
                                                  4 &&
                                              snapshot
                                                      .data!
                                                      .staffList[
                                                          index]
                                                      .roleId !=
                                                  9
                                          ? snapshot
                                                  .data!
                                                  .staffList[
                                                      index]
                                                  .name!
                                                  .toLowerCase()
                                                  .contains(_searchString
                                                      .toLowerCase())
                                              ? StaffInfoRow(
                                                  snapshot.data!
                                                          .staffList[
                                                      index],
                                                  _token,
                                                  _schoolId)
                                              : Container()
                                          : Container();
                                    }
                                  },
                                );
                              } else {
                                return Center(
                                    child: CupertinoActivityIndicator());
                              }
                            }),
                          )),
                    )
                  : Expanded(
                      child: Center(child: CupertinoActivityIndicator()))
            ],
          ),
        ),
      ),
    );
  }

  Widget getStaffTypeDropDown(List<String> staffType) {
    return Builder(builder: (context) {
      return Container(
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.symmetric(horizontal: 10.0),
        child: DropdownButton(
          elevation: 0,
          isExpanded: true,
          items: staffType.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(
                  item,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            );
          }).toList(),
          style: Theme.of(context)
              .textTheme
              .headlineMedium!
              .copyWith(fontSize: ScreenUtil().setSp(15)),
          onChanged: (dynamic value) {
            setState(() {
              _selectedStaffType = value;
            });
          },
          value: _selectedStaffType,
        ),
      );
    });
  }

  Future<StaffProfileList> getAllStaff(
      dynamic schoolId) async {
    print(InfixApi.getAllStaffAPI(schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getAllStaffAPI(schoolId)),
        headers: Utils.setHeader(_token.toString()));

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      showLoader = false;
      // messageToaster = jsonData['message'];
      // Utils.showToast(messageToaster!);
      return StaffProfileList.fromJson(jsonData['data']);
    } else {
      Utils.showToast('Something Went Wrong');
      return StaffProfileList([]);

    }
  }
}
