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
import 'package:infixedu/utils/model/DailyAttendanceReportModel.dart';
import 'package:infixedu/utils/model/RoleModel.dart';

class AddNoticeScreen extends StatefulWidget {
  @override
  _AddNoticeScreenState createState() => _AddNoticeScreenState();
}

class _AddNoticeScreenState extends State<AddNoticeScreen> {
  String? _id;

  String? day, year, month;
  String? messageToaster;
  String maxDateTime = '2030-01-01';
  String minDateTime = DateTime.now().toLocal().toString();
  String? _format;
  DateTimePickerLocale _locale = DateTimePickerLocale.en_us;
  TextEditingController noticeTitleController = new TextEditingController();
  Future<AllClassesList>? allClassList;
  String? _selectedClass = 'All Classes';
  String _selectedClassId = '';
  String? _token;
  String? _schoolId;
  Dio dio = new Dio();
  bool showLoader = true;
  Future<DailyAttendanceReportModelList>? dailyAttendanceReportList;
  DateTime date = DateTime.now();
  String? _selectedNoticeDate;
  String? _selectedPublishDate;
  bool allClasses = false;
  List<String> messageToType = ['Student', 'Other Staff'];
  Role role = new Role();
  String? _messageToType = 'Student';
  Set<String?> checkedRole = new Set();
  Set<int?> checkedClassId = new Set();
  HtmlEditorController controller = HtmlEditorController();
  FileUpload? _imageFile;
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
            allClassList = fetchClassList(_schoolId);
            // dailyAttendanceReportList =
            //     getDailyAttendanceReport(_schoolId, _selectedDate);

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
                    ),
                  ),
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
              InkWell(
                onTap: () {
                  DatePicker.showDatePicker(
                    context,
                    pickerTheme: DateTimePickerTheme(
                      confirm:
                          Text('Done', style: TextStyle(color: Colors.red)),
                      cancel:
                          Text('cancel', style: TextStyle(color: Colors.cyan)),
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
                          padding: const EdgeInsets.only(left: 8.0, top: 8.0),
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
                        color: Theme.of(context).textTheme.titleMedium!.color,
                        size: 20.0,
                      ),
                    ],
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
              InkWell(
                onTap: () {
                  DatePicker.showDatePicker(
                    context,
                    pickerTheme: DateTimePickerTheme(
                      confirm:
                          Text('Done', style: TextStyle(color: Colors.red)),
                      cancel:
                          Text('cancel', style: TextStyle(color: Colors.cyan)),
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
                          padding: const EdgeInsets.only(left: 8.0, top: 8.0),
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
                        color: Theme.of(context).textTheme.titleMedium!.color,
                        size: 20.0,
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8.0, right: 8.0, left: 8.0),
                child: Text(
                  'Message To',
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      color: AllColors.mainColor),
                ),
              ),
              getMessageToDropDown(messageToType),
              _messageToType == 'Other Staff'
                  ? otherStaffOptions()
                  : FutureBuilder<AllClassesList>(
                      future: allClassList,
                      builder: (context, snapshot) {
                        if (snapshot.hasData) {
                          //return getClassDropdown(snapshot.data.allClasses);
                          return allClassesOption(snapshot.data!.allClasses);
                        } else {
                          return Center(child: CupertinoActivityIndicator());
                        }
                      }),
              SingleChildScrollView(
                reverse: false,
                primary: true,
                child: Container(
                  margin: MediaQuery.of(context).viewInsets,
                  child: HtmlEditor(
                    callbacks: Callbacks(
                        onInit: () {}, onImageUpload: (FileUpload file) => {}),
                    controller: controller, //required
                    htmlEditorOptions: HtmlEditorOptions(
                      mobileLongPressDuration: Duration(milliseconds: 200),
                      autoAdjustHeight: false,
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
                      backgroundColor: Theme.of(context).colorScheme.secondary),
                  onPressed: () async {
                    ImagePicker imagePicker = ImagePicker();
                    XFile compressedImage = (await imagePicker.pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 50,
                    ))!;

                    String? serverImageUrl;
                    late Response response;
                    print(InfixApi.uploadImage());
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
                    'Insert Image',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: ElevatedButton(
                    onPressed: sendNotice,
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

  sendNotice() async {
    if (noticeTitleController.text.isEmpty == true) {
      Utils.showToast('Please Add Notice Title');
      return;
    }
    String data = await controller.getText();
    print(data);
    FormData formData;
    Response response;
    String roleIds = '';
    String classIds = ',';
    checkedRole.forEach((element) {
      roleIds += element.toString() + ',';
    });
    checkedClassId.forEach((element) {
      classIds += element.toString() + ',';
    });

    formData = FormData.fromMap({
      "notice_title": noticeTitleController.text.toString(),
      "notice_date": _selectedNoticeDate,
      "publish_date": _selectedPublishDate,
      "message_to": _messageToType == 'Student' ? 1 : 0,
      "role_id": roleIds,
      "all_classes": allClasses == true ? 1 : 0,
      "notice_message": data,
      "class_id": classIds,
      "section_id": '',
    });
    print(InfixApi.uploadNotice(_id, _schoolId));
    print(formData);
    response = await dio.post(
      InfixApi.uploadNotice(_id, _schoolId),
      data: formData,
      options: Options(
        headers: {
          "Accept": "application/json",
          "Authorization": _token.toString(),
        },
      ),
      onSendProgress: (received, total) {
        if (total != -1) {
          print((received / total * 100).toStringAsFixed(0) + '%');
        }
      },
    ).catchError((e) {
      // final errorMessage = DioExceptions.fromDioError(e).toString();
      // print(errorMessage);
      // Utils.showToast(errorMessage);
      Navigator.of(context).pop();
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
  }

  Widget getClassDropdown(List<AllClasses> classes) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 10),
      child: DropdownButton(
        elevation: 0,
        isExpanded: true,
        items: [
          DropdownMenuItem<String>(
            value: 'All Classes',
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 10),
              child: Text(
                'All Classes',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
          ),
          ...classes.map((item) {
            return DropdownMenuItem<String>(
              value: item.className,
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0, bottom: 10),
                child: Text(
                  item.className!,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            );
          })
        ],
        style: Theme.of(context)
            .textTheme
            .headlineMedium!
            .copyWith(fontSize: 15.0),
        onChanged: (dynamic value) {
          print(value);
          setState(() {
            if (value != 'All Classes') {
              allClasses = false;
              _selectedClassId = getClassId(value, classes);
            } else {
              allClasses = true;
            }
            _selectedClass = value;
            print(_selectedClass);
          });
        },
        value: _selectedClass,
      ),
    );
  }

  String getClassId<T extends Iterable<AllClasses>>(String? className, T t) {
    int? id;
    for (var classes in t) {
      if (classes.className == className) {
        id = classes.classId;
      }
    }

    return id.toString();
  }

  Widget otherStaffOptions() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        height: 200,
        child: GridView.builder(
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, mainAxisSpacing: 0, mainAxisExtent: 50),
          itemCount: Role.rolesList.length,
          itemBuilder: (context, index) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  Role.rolesList[index].name!,
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: Colors.black,
                      ),
                ),
                Checkbox(
                  value: checkedRole.contains(Role.rolesList[index].id),
                  onChanged: (bool? value) {
                    // checkedRole.forEach((value) {
                    //   print(value);
                    // });
                    setState(() {
                      if (checkedRole.contains(Role.rolesList[index].id) ==
                          false) {
                        checkedRole.add(Role.rolesList[index].id);
                      } else {
                        checkedRole.remove(Role.rolesList[index].id);
                      }
                    });
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget allClassesOption(List<AllClasses> classes) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'All Classes',
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: Colors.black,
                      ),
                ),
              ),
              Expanded(
                child: Checkbox(
                  value: allClasses,
                  onChanged: (bool? value) {
                    setState(() {
                      allClasses = !allClasses;
                    });
                  },
                ),
              ),
            ],
          ),
          allClasses == false
              ? Container(
                  height: classes.length / 3 * 60,
                  child: GridView.builder(
                    physics: NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 0,
                        mainAxisExtent: 50),
                    itemCount: classes.length,
                    itemBuilder: (context, index) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              classes[index].className!,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium!
                                  .copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black,
                                  ),
                            ),
                          ),
                          Expanded(
                            child: Checkbox(
                              value: checkedClassId
                                  .contains(classes[index].classId),
                              onChanged: (bool? value) {
                                // checkedRole.forEach((value) {
                                //   print(value);
                                // });
                                setState(() {
                                  if (checkedClassId
                                          .contains(classes[index].classId) ==
                                      false) {
                                    checkedClassId.add(classes[index].classId);
                                  } else {
                                    checkedClassId
                                        .remove(classes[index].classId);
                                  }
                                });
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                )
              : Container(),
        ],
      ),
    );
  }

  Widget getMessageToDropDown(List<String> messageToType) {
    return Builder(builder: (context) {
      return Container(
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.symmetric(horizontal: 10.0),
        child: DropdownButton(
          elevation: 0,
          isExpanded: true,
          items: messageToType.map((item) {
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
            print(value);
            setState(() {
              _messageToType = value;
            });
          },
          value: _messageToType,
        ),
      );
    });
  }

  String getAbsoluteDate(int date) {
    return date < 10 ? '0$date' : '$date';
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
