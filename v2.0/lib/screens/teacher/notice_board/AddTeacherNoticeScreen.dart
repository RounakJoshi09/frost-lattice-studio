// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:flutter_cupertino_date_picker_fork/flutter_cupertino_date_picker_fork.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:html_editor_enhanced/html_editor.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

// Project imports:
import 'package:infixedu/utils/CustomAppBarWidget.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/custom_widgets/CustomRadioButton/AllColors.dart';
import 'package:infixedu/utils/model/AllClass.dart';
import 'package:infixedu/utils/model/Classes.dart';
import 'package:infixedu/utils/model/DailyAttendanceReportModel.dart';
import 'package:infixedu/utils/model/Section.dart';

class AddTeacherNoticeScreen extends StatefulWidget {
  @override
  _AddTeacherNoticeScreenState createState() => _AddTeacherNoticeScreenState();
}

class _AddTeacherNoticeScreenState extends State<AddTeacherNoticeScreen> {
  String? _id;

  dynamic classId;
  dynamic sectionId;
  String? _selectedClass;
  String? _selectedSection;
  Future<ClassList>? classes;
  Future<ClassList>? sections;

  String? day, year, month;
  String? messageToaster;
  String maxDateTime = '2030-01-01';
  String minDateTime = DateTime.now().toLocal().toString();
  String? _format;
  DateTimePickerLocale _locale = DateTimePickerLocale.en_us;
  TextEditingController noticeTitleController = new TextEditingController();
  Future<AllClassesList>? allClassList;
  String? _token;
  String? _schoolId;
  Dio dio = new Dio();
  bool showLoader = true;
  Future<DailyAttendanceReportModelList>? dailyAttendanceReportList;
  DateTime date = DateTime.now();
  String? _selectedNoticeDate;
  String? _selectedPublishDate;
  bool allClasses = true;
  HtmlEditorController controller = HtmlEditorController();
  @override
  void initState() {
    super.initState();
    _selectedNoticeDate =
        '${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}';
    _selectedPublishDate =
        '${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}';

    Utils.getStringValue('token').then((value) {
      setState(() {
        _token = value;
      });
      Utils.getStringValue('id').then((value) {
        _id = value;
        Utils.getStringValue('schoolId').then((value) {
          setState(() {
            _schoolId = value;
            classes = getAllClass(int.parse(_id!), int.parse(_schoolId!));

            classes!.then((value) {
              final uniqueClass = Set();
              value.classes
                  .retainWhere((element) => uniqueClass.add(element.className));
              _selectedClass = value.classes[0].className;
              classId = value.classes[0].classId;
              sections = getAllClass(int.parse(_id!), int.parse(_schoolId!));
              sections!.then((sectionValue) {
                sectionValue.classes = sectionValue.classes
                    .where((sec) => sec.classId == classId)
                    .toList();
                final set = Set();
                sectionValue.classes
                    .retainWhere((element) => set.add(element.sectionName));
                _selectedSection = sectionValue.classes[0].sectionName;
                sectionId = sectionValue.classes[0].sectionId;
              });
            });
            year = '${date.year}';
            month = getAbsoluteDate(date.month);
            day = getAbsoluteDate(date.day);
          });
        });
      });
    });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    controller.clear();
    super.dispose();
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
          title: 'Add Notice',
        ),
        backgroundColor: Colors.white,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          onHorizontalDragDown: (DragDownDetails) {
            FocusScope.of(context).unfocus();
          },
          child: ListView(
            primary: false,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8.0, right: 8.0, left: 8.0),
                child: Text(
                  'Enter Notice Title',
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      color: AllColors.mainColor),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  onChanged: (text) {},
                  keyboardType: TextInputType.text,
                  style: Theme.of(context).textTheme.headlineMedium,
                  controller: noticeTitleController,
                  decoration: InputDecoration(
                      hintText: "Enter Notice Title",
                      labelText: "Enter Notice Title",
                      labelStyle: Theme.of(context).textTheme.headlineMedium,
                      errorStyle:
                          TextStyle(color: Colors.pinkAccent, fontSize: 15.0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide:
                            BorderSide(color: Colors.grey), // Add this line
                      ),
                      enabledBorder: OutlineInputBorder(
                        // Add this block
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        // Add this block
                        borderRadius: BorderRadius.circular(5.0),
                        borderSide: BorderSide(color: Colors.blue),
                      )),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8.0, right: 8.0, left: 8.0),
                child: Text(
                  'Enter Notice Date',
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      color: AllColors.mainColor),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: InkWell(
                  onTap: () {
                    DatePicker.showDatePicker(
                      context,
                      pickerTheme: DateTimePickerTheme(
                        confirm:
                            Text('Done', style: TextStyle(color: Colors.red)),
                        cancel: Text('cancel',
                            style: TextStyle(color: Colors.cyan)),
                      ),
                      minDateTime: DateTime.parse(minDateTime),
                      maxDateTime: DateTime.parse(maxDateTime),
                      initialDateTime: date,
                      dateFormat: _format,
                      locale: _locale,
                      onClose: () => print("----- onClose -----"),
                      onCancel: () => print('onCancel'),
                      onChange: (dateTime, List<int> index) {},
                      onConfirm: (dateTime, List<int> index) {
                        setState(() {
                          date = dateTime;
                          year = '${date.year}';
                          month = getAbsoluteDate(date.month);
                          day = getAbsoluteDate(date.day);
                          print(
                              ' --onConfirm-- ${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}');
                          _selectedNoticeDate =
                              '${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}';
                          showLoader = true;
                        });
                      },
                    );
                  },
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            _selectedNoticeDate!,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium!
                                .copyWith(
                                    fontSize: ScreenUtil().setSp(16),
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black),
                          ),
                        ),
                        Icon(
                          Icons.calendar_today,
                          color: AllColors.mainColor,
                          size: 20.0,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8.0, right: 8.0, left: 8.0),
                child: Text(
                  'Publish On',
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      color: AllColors.mainColor),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: InkWell(
                  onTap: () {
                    DatePicker.showDatePicker(
                      context,
                      pickerTheme: DateTimePickerTheme(
                        confirm:
                            Text('Done', style: TextStyle(color: Colors.red)),
                        cancel: Text('cancel',
                            style: TextStyle(color: Colors.cyan)),
                      ),
                      minDateTime: DateTime.parse(minDateTime),
                      maxDateTime: DateTime.parse(maxDateTime),
                      initialDateTime: date,
                      dateFormat: _format,
                      locale: _locale,
                      onClose: () => print("----- onClose -----"),
                      onCancel: () => print('onCancel'),
                      onChange: (dateTime, List<int> index) {},
                      onConfirm: (dateTime, List<int> index) {
                        setState(() {
                          date = dateTime;
                          year = '${date.year}';
                          month = getAbsoluteDate(date.month);
                          day = getAbsoluteDate(date.day);
                          print(
                              ' --onConfirm-- ${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}');
                          _selectedPublishDate =
                              '${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}';
                          showLoader = true;
                        });
                      },
                    );
                  },
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            _selectedPublishDate!,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium!
                                .copyWith(
                                    fontSize: ScreenUtil().setSp(16),
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black),
                          ),
                        ),
                        Icon(
                          Icons.calendar_today,
                          color: AllColors.mainColor,
                          size: 20.0,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: FutureBuilder<ClassList>(
                  future: classes,
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot.data!.classes.length > 0) {
                      return Column(
                        children: <Widget>[
                          getClassDropdown(snapshot.data!.classes),
                          FutureBuilder<ClassList>(
                            future: sections,
                            builder: (context, secSnap) {
                              if (secSnap.hasData) {
                                return getSectionDropdown(
                                    secSnap.data!.classes);
                              } else {
                                return Center(
                                    child: CupertinoActivityIndicator());
                              }
                            },
                          ),
                          SizedBox(
                            height: 5,
                          ),
                        ],
                      );
                    } else if (snapshot.hasData &&
                        snapshot.data!.classes.length == 0) {
                      return Center(child: Utils.noInfoWidget('Class'));
                    } else {
                      return Center(child: CupertinoActivityIndicator());
                    }
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5.0),
                    child: SingleChildScrollView(
                      reverse: false,
                      primary: true,
                      child: Container(
                        margin: MediaQuery.of(context).viewInsets,
                        child: HtmlEditor(
                          callbacks: Callbacks(
                              onInit: () {},
                              onImageUpload: (FileUpload file) {}),
                          controller: controller,
                          htmlEditorOptions: HtmlEditorOptions(
                            mobileLongPressDuration:
                                Duration(milliseconds: 200),
                            autoAdjustHeight: true,
                            adjustHeightForKeyboard: false,
                            hint: "Type your text here",
                          ),
                          htmlToolbarOptions: HtmlToolbarOptions(
                              toolbarType: ToolbarType.nativeGrid,
                              defaultToolbarButtons: [
                                FontSettingButtons(fontSizeUnit: false),
                                StyleButtons(),
                                ColorButtons(),
                                InsertButtons(
                                    video: false,
                                    audio: false,
                                    table: false,
                                    hr: false,
                                    otherFile: false,
                                    picture: false),
                                ListButtons(),
                                FontButtons(
                                    clearAll: false,
                                    strikethrough: false,
                                    subscript: false,
                                    superscript: false),
                                OtherButtons()
                              ]),
                          otherOptions: OtherOptions(
                            height: 700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextButton(
                  style: TextButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.secondary,
                      padding: EdgeInsets.symmetric(vertical: 16.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      )),
                  onPressed: () async {
                    ImagePicker imagePicker = ImagePicker();
                    XFile compressedImage = (await imagePicker.pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 50,
                    ))!;

                    String? serverImageUrl;
                    late Response response;
                    response = await dio.post(
                      InfixApi.uploadImage(),
                      data: FormData.fromMap({
                        "image":
                            await MultipartFile.fromFile(compressedImage.path),
                      }),
                      options: Options(
                        headers: {
                          "Accept": "application/json",
                          "Authorization": _token.toString(),
                        },
                      ),
                      onSendProgress: (received, total) {
                        if (total != -1) {
                          print((received / total * 100).toStringAsFixed(0) +
                              '%');
                        }
                      },
                    ).catchError((e) {
                      print(response.statusCode);
                      // final errorMessage =
                      //     DioExceptions.fromDioError(e).toString();
                      // print(errorMessage);
                      // Utils.showToast(errorMessage);
                    });
                    print(response.statusCode);
                    if (response.statusCode == 200) {
                      print(response.data);
                      Map<String, dynamic> data =
                          new Map<String, dynamic>.from(response.data);
                      serverImageUrl = data['data'];
                      print(serverImageUrl);
                      controller.insertNetworkImage(
                          InfixApi.root + serverImageUrl!,
                          filename: 'Notice Image');
                    } else {
                      Utils.showToast('Something Went Wrong');
                    }
                  },
                  child: Text(
                    'Add Image',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                    ),
                    onPressed: () async {
                      if (noticeTitleController.text.isEmpty == true) {
                        Utils.showToast('Please Add Notice Title');
                        return;
                      }
                      String data = await controller.getText();
                      FormData formData;
                      late Response response;

                      formData = FormData.fromMap({
                        "notice_title": noticeTitleController.text.toString(),
                        "notice_date": _selectedNoticeDate,
                        "publish_date": _selectedPublishDate,
                        "notice_message": data,
                        "class_id": classId,
                        "section_id": sectionId,
                      });
                      print(InfixApi.uploadTeacherNotice(_id, _schoolId));
                      print(formData);
                      response = await dio.post(
                        InfixApi.uploadTeacherNotice(_id, _schoolId),
                        data: formData,
                        options: Options(
                          headers: {
                            "Accept": "application/json",
                            "Authorization": _token.toString(),
                          },
                        ),
                        onSendProgress: (received, total) {
                          if (total != -1) {
                            print((received / total * 100).toStringAsFixed(0) +
                                '%');
                          }
                        },
                      ).catchError((e) {
                        print(response.statusCode);
                        // final errorMessage =
                        //     DioExceptions.fromDioError(e).toString();
                        // print(errorMessage);
                        // Utils.showToast(errorMessage);
                        Navigator.of(context).pop();
                        // Navigator.of(context).pop();
                      });
                      print(response.statusCode);
                      if (response.statusCode == 200) {
                        print(response.data);
                        Utils.showToast('Notice added Successful');
                        Navigator.pop(context);
                      } else {
                        Utils.showToast('Something Went Wrong');
                      }
                      //controller.toggleCodeView();
                      //debugPrint(data, wrapWidth: 1024);
                    },
                    child: Text(
                      'Add Notice',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium!
                          .copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              color: AllColors.mainColor),
                    )),
              )
            ],
          ),
        ),
      ),
    );
  }

  // // String getClassId<T>(String className, T t) {
  // //   int? id;
  // //   for (var classes in t as Iterable<_>) {
  // //     if (classes.className == className) {
  // //       id = classes.classId;
  // //     }
  // //   }

  // //   return id.toString();
  // }

  String getAbsoluteDate(int date) {
    return date < 10 ? '0$date' : '$date';
  }

  Widget getClassDropdown(List<Classes> classes) {
    return Builder(builder: (context) {
      return Container(
        width: MediaQuery.of(context).size.width,
        margin: EdgeInsets.symmetric(horizontal: 0.0, vertical: 4.0),
        padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(5.0),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton(
            elevation: 0,
            isExpanded: true,
            items: classes.map((item) {
              return DropdownMenuItem<String>(
                value: item.className,
                child: Text(
                  item.className!,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              );
            }).toList(),
            style: Theme.of(context)
                .textTheme
                .headlineMedium!
                .copyWith(fontSize: ScreenUtil().setSp(15)),
            onChanged: (dynamic value) {
              setState(() {
                _selectedClass = value;
                classId = getClassCode(classes, value);
                print("CLass Id $classId");

                sections = getAllClass(int.parse(_id!), int.parse(_schoolId!));
                sections!.then((sectionValue) {
                  sectionValue.classes = sectionValue.classes
                      .where((sec) => sec.classId == classId)
                      .toList();
                  final set = Set();
                  sectionValue.classes
                      .retainWhere((element) => set.add(element.sectionName));
                  _selectedSection = sectionValue.classes[0].sectionName;
                  sectionId = sectionValue.classes[0].sectionId;
                });
                debugPrint('User select class $classId');
              });
            },
            value: _selectedClass,
            icon: Icon(Icons.arrow_drop_down, color: AllColors.mainColor),
          ),
        ),
      );
    });
  }

  Widget getSectionDropdown(List<Classes> sectionlist) {
    return Container(
      width: MediaQuery.of(context).size.width,
      margin: EdgeInsets.symmetric(horizontal: 0.0, vertical: 4.0),
      padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(5.0),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton(
          elevation: 0,
          isExpanded: true,
          items: sectionlist.map((item) {
            return DropdownMenuItem<String>(
              value: item.sectionName,
              child: Text(
                item.sectionName ?? "",
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            );
          }).toList(),
          style: Theme.of(context)
              .textTheme
              .headlineMedium!
              .copyWith(fontSize: ScreenUtil().setSp(15)),
          onChanged: (dynamic value) {
            setState(() {
              _selectedSection = value;

              sectionId = getSectionCode(sectionlist, value);

              debugPrint('User select section $sectionId');
            });
          },
          value: _selectedSection,
          icon: Icon(Icons.arrow_drop_down, color: AllColors.mainColor),
        ),
      ),
    );
  }

  int? getSectionCode<T>(T t, String? title) {
    int? code;
    for (var cls in t as Iterable<Classes>) {
      if (cls.sectionName == title) {
        code = cls.sectionId;
        break;
      }
    }
    return code;
  }

  int? getClassCode<T>(T t, String? title) {
    int? code;
    for (var cls in t as Iterable<Classes>) {
      if (cls.className == title) {
        code = cls.classId;
        break;
      }
    }
    return code;
  }

  Future<ClassList> getAllClass(int id, int schoolId) async {
    dynamic response;
    print(InfixApi.getClassAndSubjectClassById(id, schoolId));
    response = await http.get(
        Uri.parse(InfixApi.getClassAndSubjectClassById(id, schoolId)),
        headers: Utils.setHeader(_token.toString()));

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return ClassList.fromJson(jsonData['data']['teacher_classes']);
    } else {
      throw Exception('Failed to load');
    }
  }

  Future<SectionList> getAllSection(int id, int classId, int schoolId) async {
    print(InfixApi.getSectionById(id, classId, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.getSectionById(id, classId, schoolId)),
        headers: Utils.setHeader(_token.toString()));

    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return SectionList.fromJson(jsonData['data']['teacher_sections']);
    } else {
      throw Exception('Failed to load');
    }
  }
}
