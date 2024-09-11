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
import 'package:infixedu/utils/exception/DioException.dart';
import 'package:infixedu/utils/model/AllClass.dart';
import 'package:infixedu/utils/model/Classes.dart';
import 'package:infixedu/utils/model/Notice.dart';
import 'package:infixedu/utils/model/Section.dart';

class UpdateTeacherNoticeScreen extends StatefulWidget {
  String? noticeId;
  UpdateTeacherNoticeScreen(this.noticeId);

  @override
  _UpdateTeacherNoticeScreenState createState() =>
      _UpdateTeacherNoticeScreenState();
}

class _UpdateTeacherNoticeScreenState extends State<UpdateTeacherNoticeScreen> {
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
  bool? showLoader;
  DateTime date = DateTime.now();
  String? _selectedNoticeDate;
  String? _selectedPublishDate;
  bool allClasses = true;
  Future<Notice>? notice;

  HtmlEditorController controller = HtmlEditorController();
  @override
  void initState() {
    super.initState();
    showLoader = true;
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
            notice = getNoticeById(widget.noticeId, _schoolId);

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
                notice!.then((Notice) {
                  _selectedNoticeDate = Notice.noticeDate;
                  _selectedPublishDate = Notice.publishDate;
                  classId = Notice.classId;
                  _selectedClass = getClassName(classId, value.classes);
                  if (_selectedClass == '') {
                    _selectedClass = value.classes[0].className;
                    classId = value.classes[0].classId;
                  }
                  sectionId = Notice.sectionId;
                  _selectedSection =
                      getSectionName(sectionId, sectionValue.classes);
                  if (_selectedSection == '') {
                    _selectedSection = value.classes[0].sectionName;
                    sectionId = value.classes[0].sectionId;
                  }
                  noticeTitleController =
                      new TextEditingController(text: Notice.noticeTitle);
                  setState(() {
                    showLoader = false;
                  });
                });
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
          title: 'Update Notice',
        ),
        backgroundColor: Colors.white,
        body: FutureBuilder<Notice>(
            future: notice,
            builder: (context, snapshot) {
              if (snapshot.hasData && showLoader == false) {
                return GestureDetector(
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
                        padding: const EdgeInsets.only(
                            top: 8.0, right: 8.0, left: 8.0),
                        child: Text(
                          'Enter Notice Title',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(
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
                            labelStyle:
                                Theme.of(context).textTheme.headlineMedium,
                            errorStyle: TextStyle(
                                color: Colors.pinkAccent, fontSize: 15.0),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5.0),
                              borderSide: BorderSide(
                                  color: Colors.grey), // Add this line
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
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                            top: 8.0, right: 8.0, left: 8.0),
                        child: Text(
                          'Enter Notice Date',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w400,
                                  color: AllColors.mainColor),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          DatePicker.showDatePicker(
                            context,
                            pickerTheme: DateTimePickerTheme(
                              confirm: Text('Done',
                                  style: TextStyle(color: Colors.red)),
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
                            onChange: (dateTime, List<int> index) {
                              // setState(() {
                              //   date = dateTime;
                              //   print(
                              //       ' --onChange-- ${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}');
                              //   _selectedDate =
                              //       '${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}';
                              // });
                            },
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
                                // dailyAttendanceReportList =
                                //     getDailyAttendanceReport(_schoolId, _selectedDate);
                              });
                            },
                          );
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10.0),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                      left: 8.0, top: 8.0),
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
                              ),
                              Icon(
                                Icons.calendar_today,
                                color: Theme.of(context)
                                    .textTheme
                                    .titleMedium!
                                    .color,
                                size: 20.0,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                            top: 8.0, right: 8.0, left: 8.0),
                        child: Text(
                          'Publish On',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w400,
                                  color: AllColors.mainColor),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          DatePicker.showDatePicker(
                            context,
                            pickerTheme: DateTimePickerTheme(
                              confirm: Text('Done',
                                  style: TextStyle(color: Colors.red)),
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
                            onChange: (dateTime, List<int> index) {
                              // setState(() {
                              //   date = dateTime;
                              //   print(
                              //       ' --onChange-- ${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}');
                              //   _selectedDate =
                              //       '${date.year}-${getAbsoluteDate(date.month)}-${getAbsoluteDate(date.day)}';
                              // });
                            },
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
                                // dailyAttendanceReportList =
                                //     getDailyAttendanceReport(_schoolId, _selectedDate);
                              });
                            },
                          );
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10.0),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                      left: 8.0, top: 8.0),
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
                              ),
                              Icon(
                                Icons.calendar_today,
                                color: Theme.of(context)
                                    .textTheme
                                    .titleMedium!
                                    .color,
                                size: 20.0,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: FutureBuilder<ClassList>(
                          future: classes,
                          builder: (context, snapshot) {
                            if (snapshot.hasData &&
                                snapshot.data!.classes.length > 0) {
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
                                            child:
                                                CupertinoActivityIndicator());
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
                              return Center(
                                  child: CupertinoActivityIndicator());
                            }
                          },
                        ),
                      ),
                      SingleChildScrollView(
                        reverse: false,
                        primary: true,
                        child: Container(
                          margin: MediaQuery.of(context).viewInsets,
                          child: HtmlEditor(
                            callbacks: Callbacks(
                                onInit: () {
                                  controller.insertHtml(
                                      snapshot.data!.noticeMessage!);
                                },
                                onImageUpload: (FileUpload file) {}),
                            controller: controller, //required
                            htmlEditorOptions: HtmlEditorOptions(
                              mobileLongPressDuration:
                                  Duration(milliseconds: 200),
                              autoAdjustHeight: true,
                              adjustHeightForKeyboard: false,
                              hint: "Type you Text here",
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
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: TextButton(
                          style: TextButton.styleFrom(
                              backgroundColor:
                                  Theme.of(context).colorScheme.secondary),
                          onPressed: () async {
                            ImagePicker imagePicker = ImagePicker();
                            XFile compressedImage =
                                (await imagePicker.pickImage(
                              source: ImageSource.gallery,
                              imageQuality: 50,
                            ))!;

                            String? serverImageUrl;
                            late Response response;
                            response = await dio.post(
                              InfixApi.uploadImage(),
                              data: FormData.fromMap({
                                "image": await MultipartFile.fromFile(
                                    compressedImage.path),
                              }),
                              options: Options(
                                headers: {
                                  "Accept": "application/json",
                                  "Authorization": _token.toString(),
                                },
                              ),
                              onSendProgress: (received, total) {
                                if (total != -1) {
                                  print((received / total * 100)
                                          .toStringAsFixed(0) +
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
                            onPressed: () async {
                              String data = await controller.getText();
                              FormData formData;
                              late Response response;

                              formData = FormData.fromMap({
                                "notice_title":
                                    noticeTitleController.text.toString(),
                                "notice_date": _selectedNoticeDate,
                                "publish_date": _selectedPublishDate,
                                "notice_message": data,
                                "class_id": classId,
                                "section_id": sectionId,
                                "user_id": _id
                              });
                              print(InfixApi.updateTeacherNotice(
                                  widget.noticeId, _schoolId));
                              print(formData.fields);
                              response = await dio.post(
                                InfixApi.updateTeacherNotice(
                                    widget.noticeId, _schoolId),
                                data: formData,
                                options: Options(
                                  headers: {
                                    "Accept": "application/json",
                                    "Authorization": _token.toString(),
                                  },
                                ),
                                onSendProgress: (received, total) {
                                  if (total != -1) {
                                    print((received / total * 100)
                                            .toStringAsFixed(0) +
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
                                Utils.showToast('Notice Updated Successful');
                                Navigator.pop(context);
                                Navigator.pop(context);
                              } else {
                                Utils.showToast('Something Went Wrong');
                              }
                              //controller.toggleCodeView();
                              //debugPrint(data, wrapWidth: 1024);
                            },
                            child: Text(
                              'Update Notice',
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
                );
              } else {
                return Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 5,
                    color: AllColors.mainColor,
                  ),
                );
              }
            }),
      ),
    );
  }

  Future<Notice> getNoticeById(dynamic id, String? schoolId) async {
    print(InfixApi.noticeById(id, schoolId));
    final response = await http.get(
        Uri.parse(InfixApi.noticeById(id, schoolId)),
        headers: Utils.setHeader(_token.toString()));
    print(response.statusCode);
    if (response.statusCode == 200) {
      var jsonData = jsonDecode(response.body);
      print(jsonData);
      return Notice.fromJson(jsonData['data']);
    } else {
      throw Exception('Failed to load');
    }
  }

  // String getClassId<T>(String className, T t) {
  //   int? id;
  //   for (var classes in t as Iterable<_>) {
  //     if (classes.className == className) {
  //       id = classes.classId;
  //     }
  //   }

  //   return id.toString();
  // }

  String getClassName<T>(String? classId, T t) {
    String? className;
    for (var classes in t as Iterable<Classes>) {
      if (classes.classId.toString() == classId) {
        className = classes.className;
        break;
      }
    }

    return className ?? '';
  }

  String getAbsoluteDate(int date) {
    return date < 10 ? '0$date' : '$date';
  }

  Widget getClassDropdown(List<Classes> classes) {
    return Builder(builder: (context) {
      return Container(
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.symmetric(horizontal: 10.0),
        child: DropdownButton(
          elevation: 0,
          isExpanded: true,
          items: classes.map((item) {
            return DropdownMenuItem<String>(
              value: item.className,
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(
                  item.className!,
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
              _selectedClass = value;
              classId = getClassCode(classes, value);
              print("CLass Id $classId");
              // final uniqueClass = Set();
              // value.classes
              //     .retainWhere((element) => uniqueClass.add(element.name));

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
        ),
      );
    });
  }

  Widget getSectionDropdown(List<Classes> sectionlist) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 10.0),
      child: DropdownButton(
        elevation: 0,
        isExpanded: true,
        items: sectionlist.map((item) {
          return DropdownMenuItem<String>(
            value: item.sectionName,
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Text(
                item.sectionName ?? "",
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
            _selectedSection = value;

            sectionId = getSectionCode(sectionlist, value);

            // sections =
            //     getAllSection(int.parse(_id), classId, int.parse(_schoolId));

            debugPrint('User select section $sectionId');
          });
        },
        value: _selectedSection,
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

  String getSectionName<T>(String? sectionId, T t) {
    String? sectionName;
    for (var section in t as Iterable<Classes>) {
      if (section.sectionId.toString() == sectionId) {
        sectionName = section.sectionName;
        break;
      }
    }

    return sectionName ?? '';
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
