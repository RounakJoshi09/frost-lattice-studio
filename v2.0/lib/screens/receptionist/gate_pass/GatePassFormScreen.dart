// Dart imports:
import 'dart:convert';
import 'dart:io';

// Flutter imports:

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:dio/dio.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:infixedu/utils/model/AdmissionEnquiry.dart';

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/model/AllClass.dart';
import 'package:infixedu/utils/model/ChildInfo.dart';
import 'package:infixedu/utils/model/GeneralSettings.dart';
import 'package:infixedu/utils/model/SetupAdmin.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class GatePassFormScreen extends StatefulWidget {
  @override
  String? schoolId;
  dynamic sid;
  String? token;
  GatePassFormScreen({this.schoolId, this.sid, this.token});
  _GatePassFormScreenState createState() => _GatePassFormScreenState();
}

class _GatePassFormScreenState extends State<GatePassFormScreen> {
  String? _id;
  TextEditingController recieverNameController = TextEditingController();
  TextEditingController reasonToLeaveController = TextEditingController();
  TextEditingController recieverContactNumber = TextEditingController();
  TextEditingController gaurdianRelationController = TextEditingController();
  TextEditingController leaveTypeController = TextEditingController();
  ImagePicker picker = ImagePicker();
  Future<ChildInfo>? childInfo;
  late ChildInfo child;
  bool isResponse = false;
  Response? response;
  Dio dio = new Dio();
  String? _token;
  late DateTime date;
  final _formKey = GlobalKey<FormState>();
  String? _schoolId;
  XFile? imageFile;
  Future<GeneralSettings>? generalSettings;
  String? logo;
  String? schoolName;
  String? schoolAddress;
  String? schoolEmail;
  String? schoolWeb;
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
            childInfo = fetchChildInfo(widget.sid, _schoolId);
            date = DateTime.now();
            // childInfo.then((value) {
            //   print(value.full_name);

            // });
            childInfo!.then((value) {
              setState(() {
                child = value;
              });
            });
            generalSettings = fetchGeneralSettings(widget.schoolId);
            generalSettings!.then((value) {
              logo = value.logo;
              schoolAddress = value.address;
              schoolEmail = value.email;
              schoolName = value.school_name;
              schoolWeb = value.website;
              print(logo);
              print(schoolName);
              print(schoolAddress);
              print(schoolEmail);
              print(schoolWeb);
            });
          });
        });
      });
    });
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
    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
        appBar: CustomAppBarWidget(
          title: 'Gate Pass',
        ),
        backgroundColor: Colors.white,
        body: Container(
          child: getContent(context),
        ),
        bottomNavigationBar: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
                child: Padding(
                  padding: EdgeInsets.all(10.0),
                  child: Container(
                    alignment: Alignment.center,
                    width: MediaQuery.of(context).size.width,
                    height: 50.0,
                    decoration: Utils.gradientBtnDecoration,
                    child: Text(
                      "Proceed",
                      style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                          color: Colors.white,
                          fontSize: ScreenUtil().setSp(14)),
                    ),
                  ),
                ),
                onTap: () {
                  if (imageFile == null) {
                    Utils.showToast('Please Take Guardian Photo');
                  } else {
                    _createPDF();
                  }
                }),
            isResponse == true
                ? LinearProgressIndicator(
                    backgroundColor: Colors.transparent,
                  )
                : Text(''),
          ],
        ),
      ),
    );
  }

  Widget getContent(BuildContext context) {
    return FutureBuilder<GeneralSettings>(
        future: generalSettings,
        builder: (context, snapshotGS) {
          if (snapshotGS.hasData) {
            return FutureBuilder<ChildInfo>(
                future: childInfo,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    return Form(
                      key: _formKey,
                      child: ListView(
                        children: <Widget>[
                          SizedBox(
                            height: 8.0,
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Text(
                              "Admission Number",
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(fontSize: ScreenUtil().setSp(16)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: TextFormField(
                              readOnly: true,
                              keyboardType: TextInputType.text,
                              maxLines: 1,
                              style: Theme.of(context).textTheme.headlineMedium,
                              decoration: InputDecoration(
                                  hintText: snapshot.data!.admissionNumber,
                                  labelText: snapshot.data!.admissionNumber,
                                  labelStyle:
                                      Theme.of(context).textTheme.headlineMedium,
                                  errorStyle: TextStyle(
                                      color: Colors.pinkAccent, fontSize: 15.0),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey, width: 1.0),
                                  ),
                                  disabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey.shade300, width: 1.0),
                                  )),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Text(
                              "Student Name",
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(fontSize: ScreenUtil().setSp(16)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: TextFormField(
                              readOnly: true,
                              maxLines: 1,
                              keyboardType: TextInputType.phone,
                              style: Theme.of(context).textTheme.headlineMedium,
                              decoration: InputDecoration(
                                  hintText: snapshot.data!.full_name,
                                  labelText: snapshot.data!.full_name,
                                  labelStyle:
                                      Theme.of(context).textTheme.headlineMedium,
                                  errorStyle: TextStyle(
                                      color: Colors.pinkAccent, fontSize: 15.0),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey, width: 1.0),
                                  ),
                                  disabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey.shade300, width: 1.0),
                                  )),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Text(
                              "Class",
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(fontSize: ScreenUtil().setSp(16)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: TextFormField(
                              readOnly: true,
                              maxLines: 1,
                              keyboardType: TextInputType.emailAddress,
                              style: Theme.of(context).textTheme.headlineMedium,
                              decoration: InputDecoration(
                                  hintText: snapshot.data!.className,
                                  labelText: snapshot.data!.className,
                                  labelStyle:
                                      Theme.of(context).textTheme.headlineMedium,
                                  errorStyle: TextStyle(
                                      color: Colors.pinkAccent, fontSize: 15.0),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey, width: 1.0),
                                  ),
                                  disabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey.shade300, width: 1.0),
                                  )),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Text(
                              "Father's Name",
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(fontSize: ScreenUtil().setSp(16)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: TextFormField(
                              readOnly: true,
                              maxLines: 1,
                              keyboardType: TextInputType.streetAddress,
                              style: Theme.of(context).textTheme.headlineMedium,
                              decoration: InputDecoration(
                                  hintText: snapshot.data!.fatherName,
                                  labelText: snapshot.data!.fatherName,
                                  labelStyle:
                                      Theme.of(context).textTheme.headlineMedium,
                                  errorStyle: TextStyle(
                                      color: Colors.pinkAccent, fontSize: 15.0),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey, width: 1.0),
                                  ),
                                  disabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey.shade300, width: 1.0),
                                  )),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Text(
                              "Mother's Name",
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(fontSize: ScreenUtil().setSp(16)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: TextFormField(
                              readOnly: true,
                              maxLines: 1,
                              keyboardType: TextInputType.text,
                              style: Theme.of(context).textTheme.headlineMedium,
                              decoration: InputDecoration(
                                  hintText: snapshot.data!.motherName,
                                  labelText: snapshot.data!.motherName,
                                  labelStyle:
                                      Theme.of(context).textTheme.headlineMedium,
                                  errorStyle: TextStyle(
                                      color: Colors.pinkAccent, fontSize: 15.0),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey, width: 1.0),
                                  ),
                                  disabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey.shade300, width: 1.0),
                                  )),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Text(
                              "Contact",
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(fontSize: ScreenUtil().setSp(16)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: TextFormField(
                              readOnly: true,
                              maxLines: 1,
                              keyboardType: TextInputType.text,
                              style: Theme.of(context).textTheme.headlineMedium,
                              decoration: InputDecoration(
                                  hintText: snapshot.data!.studentMobile,
                                  labelText: snapshot.data!.studentMobile,
                                  labelStyle:
                                      Theme.of(context).textTheme.headlineMedium,
                                  errorStyle: TextStyle(
                                      color: Colors.pinkAccent, fontSize: 15.0),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey, width: 1.0),
                                  ),
                                  disabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey.shade300, width: 1.0),
                                  )),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Text(
                              "Roll No",
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(fontSize: ScreenUtil().setSp(16)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: TextFormField(
                              readOnly: true,
                              maxLines: 1,
                              keyboardType: TextInputType.number,
                              style: Theme.of(context).textTheme.headlineMedium,
                              decoration: InputDecoration(
                                  hintText: snapshot.data!.rollNo,
                                  labelText: snapshot.data!.rollNo,
                                  labelStyle:
                                      Theme.of(context).textTheme.headlineMedium,
                                  errorStyle: TextStyle(
                                      color: Colors.pinkAccent, fontSize: 15.0),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey, width: 1.0),
                                  ),
                                  disabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey.shade300, width: 1.0),
                                  )),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Text(
                              "Caste",
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(fontSize: ScreenUtil().setSp(16)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: TextFormField(
                              readOnly: true,
                              maxLines: 1,
                              keyboardType: TextInputType.number,
                              style: Theme.of(context).textTheme.headlineMedium,
                              decoration: InputDecoration(
                                  hintText: snapshot.data!.caste,
                                  labelText: snapshot.data!.caste,
                                  labelStyle:
                                      Theme.of(context).textTheme.headlineMedium,
                                  errorStyle: TextStyle(
                                      color: Colors.pinkAccent, fontSize: 15.0),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey, width: 1.0),
                                  ),
                                  disabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey.shade300, width: 1.0),
                                  )),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Text(
                              "Reciever's Name",
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(fontSize: ScreenUtil().setSp(16)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: TextFormField(
                              maxLines: 1,
                              keyboardType: TextInputType.text,
                              style: Theme.of(context).textTheme.headlineMedium,
                              controller: recieverNameController,
                              decoration: InputDecoration(
                                  hintText: "Edit Reciever's Name",
                                  labelText: "Edit Reciever's Name",
                                  labelStyle:
                                      Theme.of(context).textTheme.headlineMedium,
                                  errorStyle: TextStyle(
                                      color: Colors.pinkAccent, fontSize: 15.0),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey, width: 1.0),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2.0),
                                  )),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Text(
                              "Contact Number",
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(fontSize: ScreenUtil().setSp(16)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: TextFormField(
                              maxLines: 1,
                              keyboardType: TextInputType.phone,
                              style: Theme.of(context).textTheme.headlineMedium,
                              controller: recieverContactNumber,
                              decoration: InputDecoration(
                                  hintText: "Edit Contact Number",
                                  labelText: "Edit Contact Number",
                                  labelStyle:
                                      Theme.of(context).textTheme.headlineMedium,
                                  errorStyle: TextStyle(
                                      color: Colors.pinkAccent, fontSize: 15.0),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey, width: 1.0),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2.0),
                                  )),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Text(
                              "Reason To Leave",
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(fontSize: ScreenUtil().setSp(16)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: TextFormField(
                              maxLines: 1,
                              keyboardType: TextInputType.text,
                              style: Theme.of(context).textTheme.headlineMedium,
                              controller: reasonToLeaveController,
                              decoration: InputDecoration(
                                  hintText: "Edit Reason To Leave",
                                  labelText: "Edit Reason To Leave",
                                  labelStyle:
                                      Theme.of(context).textTheme.headlineMedium,
                                  errorStyle: TextStyle(
                                      color: Colors.pinkAccent, fontSize: 15.0),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey, width: 1.0),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2.0),
                                  )),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Text(
                              "Gaurdian Relation",
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(fontSize: ScreenUtil().setSp(16)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: TextFormField(
                              maxLines: 1,
                              keyboardType: TextInputType.text,
                              style: Theme.of(context).textTheme.headlineMedium,
                              controller: gaurdianRelationController,
                              decoration: InputDecoration(
                                  hintText: "Edit Gaurdian Relation",
                                  labelText: "Edit Gaurdian Relation",
                                  labelStyle:
                                      Theme.of(context).textTheme.headlineMedium,
                                  errorStyle: TextStyle(
                                      color: Colors.pinkAccent, fontSize: 15.0),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey, width: 1.0),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2.0),
                                  )),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Text(
                              "Leave Type",
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(fontSize: ScreenUtil().setSp(16)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: TextFormField(
                              maxLines: 1,
                              keyboardType: TextInputType.text,
                              style: Theme.of(context).textTheme.headlineMedium,
                              controller: leaveTypeController,
                              decoration: InputDecoration(
                                  hintText: "Edit Leave Type",
                                  labelText: "Edit Leave Type",
                                  labelStyle:
                                      Theme.of(context).textTheme.headlineMedium,
                                  errorStyle: TextStyle(
                                      color: Colors.pinkAccent, fontSize: 15.0),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Colors.grey, width: 1.0),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(5.0),
                                    borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2.0),
                                  )),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(10.0),
                            child: Container(
                              height: 1,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                              ),
                            ),
                          ),
                          Container(
                              width: MediaQuery.of(context).size.width * 0.35,
                              height: MediaQuery.of(context).size.height * 0.2,
                              margin: EdgeInsets.only(top: 20),
                              decoration: BoxDecoration(
                                  color: Colors.grey,
                                  shape: BoxShape.circle,
                                  image: DecorationImage(
                                      image: (imageFile == null
                                          ? AssetImage(
                                              'assets/images/child.png')
                                          : FileImage(File(imageFile!.path))) as ImageProvider<Object>,
                                      fit: BoxFit.cover))),
                          SizedBox(
                            height: 10.0,
                          ),
                          ElevatedButton(
                              onPressed: () {
                                _settingModalBottomSheet(context);
                              },
                              child: Text("Take Photo")),
                          SizedBox(
                            height: 5,
                          ),
                        ],
                      ),
                    );
                  } else {
                    return Center(child: CupertinoActivityIndicator());
                  }
                });
          } else {
            return Center(child: CupertinoActivityIndicator());
          }
        });
  }

  Future<void> _createPDF() async {
    setState(() {
      isResponse = true;
    });

    try {
      final pdf = pw.Document();
      
      pw.MemoryImage? imageLogo;
      try {
        var url = InfixApi.root + logo!;
        print('Loading logo from: $url');
        var response = await http.get(Uri.parse(url));
        var data = response.bodyBytes;
        imageLogo = pw.MemoryImage(data);
        print('Logo loaded successfully');
      } catch (logoError) {
        print('Error loading logo: $logoError');
        imageLogo = null;
      }
      
      final imageGaurdian =
          pw.MemoryImage(File(imageFile!.path).readAsBytesSync());

    pdf.addPage(pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context contex) {
          return pw.Column(children: [
            pw.Row(children: [
              pw.Column(children: [
                pw.Container(
                    padding: pw.EdgeInsets.only(
                        left: 50, bottom: 0, right: 0, top: 10),
                    child: pw.Text("$schoolName",
                        style: pw.TextStyle(fontSize: 26))),
                pw.Container(
                    padding: pw.EdgeInsets.only(
                        left: 30, bottom: 0, right: 0, top: 0),
                    child: pw.Text("$schoolAddress",
                        style: pw.TextStyle(fontSize: 12))),
                pw.Container(
                    padding: pw.EdgeInsets.only(
                        left: 30, bottom: 0, right: 0, top: 0),
                    child: pw.Text("Email: $schoolEmail ,Web:$schoolWeb",
                        style: pw.TextStyle(fontSize: 12))),
              ]),
              if (imageLogo != null)
                pw.Container(
                  padding:
                      pw.EdgeInsets.only(left: 10, bottom: 0, right: 0, top: 10),
                  child: pw.Image(imageLogo,
                      width: 120, height: 120, fit: pw.BoxFit.fitHeight),
                )
            ]),
            pw.Container(
                padding:
                    pw.EdgeInsets.only(left: 20, bottom: 0, right: 0, top: 10),
                child: pw.Text("Gate Pass",
                    style: pw.TextStyle(
                        fontSize: 18, fontWeight: pw.FontWeight.bold))),
            pw.Container(
              height: 0.5,
              margin: pw.EdgeInsets.only(top: 10.0),
              decoration: pw.BoxDecoration(
                gradient: pw.LinearGradient(
                    begin: pw.Alignment.centerRight,
                    end: pw.Alignment.centerLeft,
                    colors: [PdfColors.grey900]),
              ),
            ),
            pw.Row(children: [
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Text("Student Name",
                          style: pw.TextStyle(
                              fontSize: 12, fontWeight: pw.FontWeight.bold)))),
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Text(":${child.full_name}",
                          style: pw.TextStyle(fontSize: 12)))),
              pw.Expanded(
                  child: pw.Container(
                      padding: pw.EdgeInsets.all(8.0),
                      child: pw.Text("Gaurdian Photo:",
                          style: pw.TextStyle(
                              fontSize: 12, fontWeight: pw.FontWeight.bold)))),
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Image(imageGaurdian,
                          width: 70, height: 70, fit: pw.BoxFit.fitWidth)))
            ]),
            pw.Row(children: [
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Text("Class",
                          style: pw.TextStyle(
                              fontSize: 12, fontWeight: pw.FontWeight.bold)))),
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Text(":${child.className}",
                          style: pw.TextStyle(
                              fontSize: 12,
                              fontWeight: pw.FontWeight.normal)))),
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Text("Leave Date Time",
                          style: pw.TextStyle(
                              fontSize: 12, fontWeight: pw.FontWeight.bold)))),
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Text(
                          ":${date.day}-${date.month}-${date.year} ${date.hour}:${date.minute}",
                          style: pw.TextStyle(fontSize: 12)))),
            ]),
            pw.Row(children: [
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Text("Section",
                          style: pw.TextStyle(
                              fontSize: 12, fontWeight: pw.FontWeight.bold)))),
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Text(":${child.sectionName}",
                          style: pw.TextStyle(fontSize: 12)))),
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Text("Leave Type",
                          style: pw.TextStyle(
                              fontSize: 12, fontWeight: pw.FontWeight.bold)))),
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Text(":${leaveTypeController.text}",
                          style: pw.TextStyle(fontSize: 12)))),
            ]),
            pw.Row(children: [
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Text("Roll No",
                          style: pw.TextStyle(
                              fontSize: 12, fontWeight: pw.FontWeight.bold)))),
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Text(":${child.rollNo}",
                          style: pw.TextStyle(fontSize: 12)))),
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Text("Leave Reason",
                          style: pw.TextStyle(
                              fontSize: 12, fontWeight: pw.FontWeight.bold)))),
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Text(":${reasonToLeaveController.text}",
                          style: pw.TextStyle(fontSize: 12)))),
            ]),
            pw.Row(children: [
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Text("Gaurdian Name",
                          style: pw.TextStyle(
                              fontSize: 12, fontWeight: pw.FontWeight.bold)))),
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Text(":${recieverNameController.text}",
                          style: pw.TextStyle(fontSize: 12)))),
              pw.Expanded(child: pw.Container()),
              pw.Expanded(child: pw.Container()),
            ]),
            pw.Row(children: [
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Text("Gaurdian Contact",
                          style: pw.TextStyle(
                              fontSize: 12, fontWeight: pw.FontWeight.bold)))),
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Text(":${recieverContactNumber.text}",
                          style: pw.TextStyle(fontSize: 12)))),
              pw.Expanded(child: pw.Container()),
              pw.Expanded(child: pw.Container()),
            ]),
            pw.Row(children: [
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Text("Gaurdian Relation",
                          style: pw.TextStyle(
                              fontSize: 12, fontWeight: pw.FontWeight.bold)))),
              pw.Expanded(
                  child: pw.Container(
                      child: pw.Text(":${gaurdianRelationController.text}",
                          style: pw.TextStyle(fontSize: 12)))),
              pw.Expanded(child: pw.Container()),
              pw.Expanded(child: pw.Container()),
            ]),
            pw.Container(
              height: 0.5,
              margin: pw.EdgeInsets.only(top: 10.0),
              decoration: pw.BoxDecoration(
                gradient: pw.LinearGradient(
                    begin: pw.Alignment.centerRight,
                    end: pw.Alignment.centerLeft,
                    colors: [PdfColors.grey900]),
              ),
            ),
            pw.SizedBox(
              height: 16.0,
            ),
            pw.Row(children: [
              pw.Column(children: [
                pw.Padding(
                    padding: pw.EdgeInsets.all(2.0),
                    child: pw.Text("PREPARED BY",
                        style: pw.TextStyle(
                            fontSize: 12, fontWeight: pw.FontWeight.bold))),
                pw.Padding(
                    padding: pw.EdgeInsets.all(2.0),
                    child: pw.Text("(NAME AND DESIGNATION)",
                        style: pw.TextStyle(
                            fontSize: 12, fontWeight: pw.FontWeight.bold)))
              ]),
              pw.Column(children: [
                pw.Padding(
                    padding: pw.EdgeInsets.all(2.0),
                    child: pw.Text("CHECKED BY",
                        style: pw.TextStyle(
                            fontSize: 12, fontWeight: pw.FontWeight.bold))),
                pw.Padding(
                    padding: pw.EdgeInsets.all(2.0),
                    child: pw.Text("(NAME AND DESIGNATION)",
                        style: pw.TextStyle(
                            fontSize: 12, fontWeight: pw.FontWeight.bold)))
              ]),
              pw.Column(children: [
                pw.Padding(
                    padding: pw.EdgeInsets.all(2.0),
                    child: pw.Text("PRINCIPAL'S",
                        style: pw.TextStyle(
                            fontSize: 12, fontWeight: pw.FontWeight.bold))),
                pw.Padding(
                    padding: pw.EdgeInsets.all(2.0),
                    child: pw.Text("(SEAL AND SIGNATURE)",
                        style: pw.TextStyle(
                            fontSize: 12, fontWeight: pw.FontWeight.bold)))
              ]),
            ])
          ]);
        }));

      final dir = (await getExternalStorageDirectory())!;
      final file = File('${dir.path}/filename.pdf');
      await file.writeAsBytes(await pdf.save());
      
      setState(() {
        isResponse = false;
      });
      
      await OpenFile.open('${dir.path}/filename.pdf');
      Utils.showToast('Gate Pass created successfully');
    } catch (e) {
      setState(() {
        isResponse = false;
      });
      print('error: ' + e.toString());
      Utils.showToast('Error creating Gate Pass: ${e.toString()}');
    }
  }

  String getAbsoluteDate(int date) {
    return date < 10 ? '0$date' : '$date';
  }

  Future<List<int>> _readImageData(String name) async {
    final directory = await getApplicationDocumentsDirectory();

    final ByteData data = await rootBundle.load(directory.path);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  Future imageSelector(BuildContext context, String pickerType) async {
    switch (pickerType) {
      case "gallery":

        /// GALLERY IMAGE PICKER
        imageFile = await ImagePicker()
            .pickImage(source: ImageSource.gallery, imageQuality: 90);
        break;

      case "camera": // CAMERA CAPTURE CODE
        imageFile = await picker.pickImage(
            source: ImageSource.camera, imageQuality: 90);
        break;
    }

    if (imageFile != null) {
      print("You selected  image : " + imageFile!.path);
      setState(() {
        debugPrint("SELECTED IMAGE PICK   $imageFile");
      });
    } else {
      print("You have not taken image");
    }
  }

  // Image picker
  void _settingModalBottomSheet(context) {
    showModalBottomSheet(
        context: context,
        builder: (BuildContext bc) {
          return Container(
            child: new Wrap(
              children: <Widget>[
                new ListTile(
                    title: new Text('Gallery'),
                    onTap: () => {
                          imageSelector(context, "gallery"),
                          Navigator.pop(context),
                        }),
                new ListTile(
                  title: new Text('Camera'),
                  onTap: () => {
                    imageSelector(context, "camera"),
                    Navigator.pop(context)
                  },
                ),
              ],
            ),
          );
        });
  }

  Future<GeneralSettings> fetchGeneralSettings(dynamic schoolId) async {
    print(InfixApi.generalSetting(schoolId.toString()));
    final response = await http.get(
        Uri.parse(InfixApi.generalSetting(schoolId.toString())),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return GeneralSettings.fromJson(jsonData['data']);
    } else {
      throw Exception('failed to load');
    }
  }

  Future<ChildInfo> fetchChildInfo(dynamic schoolId, dynamic sid) async {
    print(InfixApi.getChildren(schoolId.toString(), sid.toString()));
    final response = await http.get(
        Uri.parse(InfixApi.getChildren(schoolId.toString(), sid.toString())),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return ChildInfo.fromJson(jsonData['data']['userDetails']);
    } else {
      throw Exception('failed to load');
    }
  }

  Future<AdmissionEnquiry> fetchAdmissionQueryDetails(
      dynamic schoolId, dynamic admissionQueryId) async {
    print(InfixApi.getAdmissionQueryById(schoolId, admissionQueryId));
    final response = await http.get(
        Uri.parse(InfixApi.getAdmissionQueryById(schoolId, admissionQueryId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return AdmissionEnquiry.fromJson(jsonData['data']);
    } else {
      throw Exception('failed to load');
    }
  }

  Future<AdminSetupList> fetchSourceList(dynamic schoolId) async {
    print(InfixApi.getAdminSetup(schoolId));
    final response = await http.get(Uri.parse(InfixApi.getAdminSetup(schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return AdminSetupList.fromJson(jsonData['data']['admin_setups']['3']);
    } else {
      throw Exception('failed to load');
    }
  }

  Future<AllClassesList> fetchClassList(dynamic schoolId) async {
    print(InfixApi.getAllClasses(schoolId));
    final response = await http.get(Uri.parse(InfixApi.getAllClasses(schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return AllClassesList.fromJson(jsonData['data']['classes']);
    } else {
      throw Exception('failed to load');
    }
  }
}
