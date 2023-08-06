import 'dart:convert';

// Flutter imports:

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/model/Fee.dart';
import 'package:infixedu/utils/server/FeesService.dart';
import 'package:infixedu/utils/widget/Fees_row_layout.dart';
import 'package:infixedu/utils/widget/ShimmerListWidget.dart';
import '../../utils/apis/Apis.dart';
import '../../utils/model/AcademicYear.dart';

// ignore: must_be_immutable
class FeeScreen extends StatefulWidget {
  String? id;
  String? schoolId;
  String? token;
  FeeScreen({this.id, this.schoolId, this.token});

  @override
  _FeeScreenState createState() => _FeeScreenState(token, schoolId);
}

class _FeeScreenState extends State<FeeScreen> {
  String? _token;
  String? _schoolId;
  Future<AcademicYearList>? acad;
  int? acadId = 3;
  int? currentAcadId;
  bool acadAvailable = false;
  String? acadValue;

  _FeeScreenState(_token, schoolId);
  @override
  void initState() {
    print("Init State");
    Utils.getStringValue('academicId').then((value) {
      acadId = int.parse(value!);
      currentAcadId = acadId;
    });
    Utils.getStringValue('schoolId').then((value1) {
      _schoolId = value1;
      Utils.getStringValue('token').then((value) {
        setState(() {
          _token = value;
          setState(() {
            acad = getAllAcadYear(_schoolId);

            acad!.then((value) {
              setState(() {
                if (value.academicYear.length > 0) {
                  acadValue = getAcadValue(value.academicYear, acadId);

                  acadAvailable = true;
                }
              });
            });
          });
        });
      });
    });
    super.initState();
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
    print("SchoolIdxxx");
    print(_schoolId);
    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
        // appBar: CustomAppBarWidget(title: 'Fees'),
        appBar: CustomAppBarWidget(
          title: 'Fees',
        ),
        backgroundColor: Colors.white,
        body: Column(
          children: <Widget>[
            Container(
                child: FutureBuilder<AcademicYearList>(
                    future: acad,
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return acadAvailable
                            ? getAcadDropdown(snapshot.data!.academicYear)
                            : ShimmerList(
                                itemCount: 1,
                                height: 5.0,
                              );
                      } else
                        return Center(child: CupertinoActivityIndicator());
                    })),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Grand Total',
                      style: Theme.of(context).textTheme.headlineSmall!.copyWith(),
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Container(
                child: FutureBuilder(
                  future: Utils.getStringValue('id'),
                  builder: (context, id) {
                    if (id.hasData) {
                      return Container(
                        child: StreamBuilder<List<double>>(
                            stream: Stream.periodic(Duration(seconds: 5))
                                .asyncMap((i) => FeeService(
                                        int.parse(widget.id != null
                                            ? widget.id!
                                            : id.data.toString()),
                                        _token,
                                        _schoolId)
                                    .fetchTotalFee(acadId)),
                            builder: (context, totalSnapshot) {
                              if (totalSnapshot.hasData) {
                                return Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            'Amount',
                                            maxLines: 1,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium!
                                                .copyWith(
                                                    fontWeight:
                                                        FontWeight.w500),
                                          ),
                                          SizedBox(
                                            height: 10.0,
                                          ),
                                          Text(
                                            totalSnapshot.data![0].toString(),
                                            maxLines: 1,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            'Discount',
                                            maxLines: 1,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium!
                                                .copyWith(
                                                    fontWeight:
                                                        FontWeight.w500),
                                          ),
                                          SizedBox(
                                            height: 10.0,
                                          ),
                                          Text(
                                            totalSnapshot.data![1].toString(),
                                            maxLines: 1,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            'Fine',
                                            maxLines: 1,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium!
                                                .copyWith(
                                                    fontWeight:
                                                        FontWeight.w500),
                                          ),
                                          SizedBox(
                                            height: 10.0,
                                          ),
                                          Text(
                                            totalSnapshot.data![2].toString(),
                                            maxLines: 1,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            'Paid',
                                            maxLines: 1,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium!
                                                .copyWith(
                                                    fontWeight:
                                                        FontWeight.w500),
                                          ),
                                          SizedBox(
                                            height: 10.0,
                                          ),
                                          Text(
                                            totalSnapshot.data![3].toString(),
                                            maxLines: 1,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            'Balance',
                                            maxLines: 1,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium!
                                                .copyWith(
                                                    fontWeight:
                                                        FontWeight.w500),
                                          ),
                                          SizedBox(
                                            height: 10.0,
                                          ),
                                          Text(
                                            totalSnapshot.data![4].toString(),
                                            textAlign: TextAlign.center,
                                            maxLines: 1,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              } else {
                                return ShimmerList(
                                  height: 40,
                                  itemCount: 1,
                                );
                              }
                            }),
                      );
                    } else {
                      return Container(
                        child: Text('...'),
                      );
                    }
                  },
                ),
              ),
            ),
            SizedBox(
              height: 10.h,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Previous Year Dues',
                      style: Theme.of(context).textTheme.headlineSmall!.copyWith(),
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Container(
                child: FutureBuilder(
                  future: Utils.getStringValue('id'),
                  builder: (context, id) {
                    if (id.hasData) {
                      return Container(
                        child: StreamBuilder<List<double>>(
                            stream: Stream.periodic(Duration(seconds: 5))
                                .asyncMap((i) => FeeService(
                                        int.parse(widget.id != null
                                            ? widget.id!
                                            : id.data.toString()),
                                        _token,
                                        _schoolId)
                                    .prevTotalFee(currentAcadId)),
                            builder: (context, totalSnapshot) {
                              if (totalSnapshot.hasData) {
                                return Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            'Amount',
                                            maxLines: 1,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium!
                                                .copyWith(
                                                    fontWeight:
                                                        FontWeight.w500),
                                          ),
                                          SizedBox(
                                            height: 10.0,
                                          ),
                                          Text(
                                            totalSnapshot.data![0].toString(),
                                            maxLines: 1,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            'Discount',
                                            maxLines: 1,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium!
                                                .copyWith(
                                                    fontWeight:
                                                        FontWeight.w500),
                                          ),
                                          SizedBox(
                                            height: 10.0,
                                          ),
                                          Text(
                                            totalSnapshot.data![1].toString(),
                                            maxLines: 1,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            'Fine',
                                            maxLines: 1,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium!
                                                .copyWith(
                                                    fontWeight:
                                                        FontWeight.w500),
                                          ),
                                          SizedBox(
                                            height: 10.0,
                                          ),
                                          Text(
                                            totalSnapshot.data![2].toString(),
                                            maxLines: 1,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            'Paid',
                                            maxLines: 1,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium!
                                                .copyWith(
                                                    fontWeight:
                                                        FontWeight.w500),
                                          ),
                                          SizedBox(
                                            height: 10.0,
                                          ),
                                          Text(
                                            totalSnapshot.data![3].toString(),
                                            maxLines: 1,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            'Balance',
                                            maxLines: 1,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium!
                                                .copyWith(
                                                    fontWeight:
                                                        FontWeight.w500),
                                          ),
                                          SizedBox(
                                            height: 10.0,
                                          ),
                                          Text(
                                            totalSnapshot.data![4].toString(),
                                            textAlign: TextAlign.center,
                                            maxLines: 1,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              } else {
                                return ShimmerList(
                                  height: 40,
                                  itemCount: 1,
                                );
                              }
                            }),
                      );
                    } else {
                      return Container(
                        child: Text('...'),
                      );
                    }
                  },
                ),
              ),
            ),
            SizedBox(
              height: 10.h,
            ),
            Container(
              height: 15.0,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xffd9c1f8).withOpacity(0.5), Colors.white]),
              ),
            ),
            SizedBox(
              height: 10.h,
            ),
            Expanded(
              child: Container(
                height: MediaQuery.of(context).size.height,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: FutureBuilder(
                  future: Utils.getStringValue('id'),
                  builder: (context, snapId) {
                    if (snapId.hasData) {
                      return Container(
                        child: StreamBuilder<List<FeeElement>>(
                            stream: Stream.periodic(Duration(seconds: 5))
                                .asyncMap((i) => FeeService(
                                        int.parse(widget.id != null
                                            ? widget.id!
                                            : snapId.data.toString()),
                                        _token,
                                        _schoolId)
                                    .fetchFee()),
                            builder: (context, snapshot) {
                              if (snapshot.hasData) {
                                return ListView.builder(
                                    itemCount: snapshot.data!.length,
                                    itemBuilder: (context, index) {
                                      if (snapshot.data![index].academic_id ==
                                          acadId) {
                                        return FeesRow(
                                            snapshot.data![index],
                                            widget.id != null
                                                ? widget.id
                                                : snapId.data.toString(),
                                            _schoolId);
                                      } else {
                                        return Container();
                                      }
                                    });
                              } else {
                                return ShimmerList(
                                  height: 40,
                                  itemCount: 1,
                                );
                              }
                            }),
                      );
                    } else {
                      return Container(
                        child: Center(
                          child: CupertinoActivityIndicator(),
                        ),
                      );
                    }
                  },
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget getAcadDropdown(List<AcademicYearElement> acad) {
    return Container(
      width: MediaQuery.of(context).size.width,
      child: DropdownButton(
        elevation: 0,
        isExpanded: true,
        alignment: AlignmentDirectional.topEnd,
        hint: Text("Select Academic Year"),
        items: acad.map((item) {
          return DropdownMenuItem<String>(
            child: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(
                  item.title,
                  style: Theme.of(context).textTheme.headlineMedium,
                )),
            value: item.title,
          );
        }).toList(),

        style: Theme.of(context)
            .textTheme
            .headlineMedium!
            .copyWith(fontSize: ScreenUtil().setSp(14)),
        onChanged: (dynamic value) {
          setState(() {
            // leaveType = value;
            print(value);
            acadValue = value;
            acadId = getAcadId(acad, value);
            //acadId = int.parse(value);
            debugPrint('User select $acadId');
          });
        },
        value: acadValue,
        // value: AcademicYearElement,
      ),
    );
  }

  int? getAcadId<T>(T t, String? type) {
    int? code;
    for (var s in t as Iterable<AcademicYearElement>) {
      if (s.title == type) {
        code = s.id;
      }
    }
    return code;
  }

  String? getAcadValue<T>(T t, int? acadId) {
    String? value;
    for (var s in t as Iterable<AcademicYearElement>) {
      if (s.id == acadId) {
        value = s.title;
      }
    }
    return value;
  }

  Future<AcademicYearList> getAllAcadYear(schoolId) async {
    print(InfixApi.getAcademicYear(schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getAcademicYear(_schoolId)),
        headers: Utils.setHeader(_token.toString()));

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return AcademicYearList.fromJson(jsonData['data']);
    } else {
      throw Exception('Failed to load');
    }
  }
}
