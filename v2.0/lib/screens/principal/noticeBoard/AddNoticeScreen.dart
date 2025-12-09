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
    controller.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
      statusBarColor: AllColors.mainColor,
    ));

    return Padding(
      padding: EdgeInsets.only(top: statusBarHeight),
      child: Scaffold(
        appBar: CustomAppBarWidget(
          title: 'Add Notice',
        ),
        backgroundColor: Colors.grey[50],
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          onHorizontalDragDown: (DragDownDetails) {
            FocusScope.of(context).unfocus();
          },
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle(context, 'Notice Title'),
                SizedBox(height: 8),
                _buildTextField(
                  context: context,
                  controller: noticeTitleController,
                  hintText: 'Enter notice title',
                  labelText: 'Notice Title',
                ),
                SizedBox(height: 20),
                _buildSectionTitle(context, 'Notice Date'),
                SizedBox(height: 8),
                _buildDateSelector(
                  context: context,
                  selectedDate: _selectedNoticeDate!,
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
                ),
                SizedBox(height: 20),
                _buildSectionTitle(context, 'Publish On'),
                SizedBox(height: 8),
                _buildDateSelector(
                  context: context,
                  selectedDate: _selectedPublishDate!,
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
                ),
                SizedBox(height: 20),
                _buildSectionTitle(context, 'Message To'),
                SizedBox(height: 8),
                _buildDropdownContainer(
                  child: getMessageToDropDown(messageToType),
                ),
                SizedBox(height: 16),
                _messageToType == 'Other Staff'
                    ? otherStaffOptions()
                    : FutureBuilder<AllClassesList>(
                        future: allClassList,
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            return allClassesOption(snapshot.data!.allClasses);
                          } else {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: CupertinoActivityIndicator(),
                              ),
                            );
                          }
                        }),
                SizedBox(height: 20),
                _buildSectionTitle(context, 'Notice Message'),
                SizedBox(height: 8),
                Container(
                  height: 600,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: HtmlEditor(
                      callbacks: Callbacks(
                          onInit: () {}, onImageUpload: (FileUpload file) => {}),
                      controller: controller,
                      htmlEditorOptions: HtmlEditorOptions(
                        mobileLongPressDuration: Duration(milliseconds: 200),
                        autoAdjustHeight: false,
                        shouldEnsureVisible: true,
                        adjustHeightForKeyboard: false,
                        hint: "Type your message here...",
                      ),
                      htmlToolbarOptions: HtmlToolbarOptions(
                          toolbarType: ToolbarType.nativeScrollable,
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
                        height: 600,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AllColors.mainColor, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: Icon(Icons.image, color: AllColors.mainColor),
                    label: Text(
                      'Insert Image',
                      style: TextStyle(
                        color: AllColors.mainColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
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
                  ),
                ),
                SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AllColors.mainColor,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: sendNotice,
                    child: Text(
                      'Add Notice',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.headlineMedium!.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
          ),
    );
  }

  Widget _buildTextField({
    required BuildContext context,
    required TextEditingController controller,
    required String hintText,
    required String labelText,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontSize: 15,
            ),
        decoration: InputDecoration(
          hintText: hintText,
          labelText: labelText,
          labelStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
          hintStyle: TextStyle(color: Colors.grey[400]),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AllColors.mainColor, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildDateSelector({
    required BuildContext context,
    required String selectedDate,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today,
              color: AllColors.mainColor,
              size: 22,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                selectedDate,
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              color: Colors.grey[600],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownContainer({required Widget child}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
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
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          mainAxisExtent: 50,
        ),
        itemCount: Role.rolesList.length,
        itemBuilder: (context, index) {
          return Container(
            padding: EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: checkedRole.contains(Role.rolesList[index].id)
                    ? AllColors.mainColor
                    : Colors.grey[300]!,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    Role.rolesList[index].name!,
                    style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Checkbox(
                  value: checkedRole.contains(Role.rolesList[index].id),
                  activeColor: AllColors.mainColor,
                  onChanged: (bool? value) {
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
            ),
          );
        },
      ),
    );
  }

  Widget allClassesOption(List<AllClasses> classes) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: allClasses ? AllColors.mainColor : Colors.grey[300]!,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'All Classes',
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                ),
                Checkbox(
                  value: allClasses,
                  activeColor: AllColors.mainColor,
                  onChanged: (bool? value) {
                    setState(() {
                      allClasses = !allClasses;
                    });
                  },
                ),
              ],
            ),
          ),
          if (allClasses == false) ...[
            SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: 50,
              ),
              itemCount: classes.length,
              itemBuilder: (context, index) {
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: checkedClassId.contains(classes[index].classId)
                          ? AllColors.mainColor
                          : Colors.grey[300]!,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          classes[index].className!,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Checkbox(
                        value:
                            checkedClassId.contains(classes[index].classId),
                        activeColor: AllColors.mainColor,
                        onChanged: (bool? value) {
                          setState(() {
                            if (checkedClassId
                                    .contains(classes[index].classId) ==
                                false) {
                              checkedClassId.add(classes[index].classId);
                            } else {
                              checkedClassId.remove(classes[index].classId);
                            }
                          });
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget getMessageToDropDown(List<String> messageToType) {
    return DropdownButton(
      elevation: 2,
      isExpanded: true,
      underline: SizedBox(),
      items: messageToType.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Text(
              item,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 15,
                  ),
            ),
          ),
        );
      }).toList(),
      style: Theme.of(context)
          .textTheme
          .headlineMedium!
          .copyWith(fontSize: 15),
      onChanged: (dynamic value) {
        setState(() {
          _messageToType = value;
        });
      },
      value: _messageToType,
    );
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
