// Dart imports:
import 'dart:convert';
import 'dart:async';
// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:dio/dio.dart' as DIO;
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:infixedu/utils/FunctinsData.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import '../Utils.dart';

class Login {
  final String email;
  final String password;

  Login(this.email, this.password);

  Future<bool?> getData(BuildContext context) async {
    bool? isSuccessed = false;
    dynamic id;
    dynamic rule;
    dynamic schoolId;
    String? image;
    String? isAdministrator;
    String zoom;
    String? token;
    Map<String, bool> showFunctions = {};
    Response response = await get(Uri.parse(InfixApi.login(email, password)));
    if (response.statusCode == 200) {
      print(response.body);
      Map<String, dynamic> user =
          (jsonDecode(response.body) as Map) as Map<String, dynamic>;
      isSuccessed = user['success'];
      id = user['data']['user']['id'];
      rule = user['data']['user']['role_id'];
      schoolId = user['data']['user']['school_id'];
      isAdministrator = user['data']['user']['is_administrator'];
      token = user['data']['accessToken'];
      print(user['data']['device_token']);
      print('Access token: $token');
      print("RULE: $rule");

      // print("ZOOM: ${user['data']['system_settings']}");
      zoom = user['data']['system_settings'] == null
          ? '1'
          : user['data']['system_settings'][0]['Zoom']
              .toString(); // TODO:: CHANGE LATER WHEN API AVAILABLE

      if (rule == 1 || rule == 4) {
        image = user['data']['userDetails']['staff_photo'] == null ||
                user['data']['userDetails']['staff_photo'] == ''
            ? 'public/uploads/staff/demo/staff.jpg'
            : user['data']['userDetails']['staff_photo'];
      } else if (rule == 2) {
        image = user['data']['userDetails']['student_photo'] == null ||
                user['data']['userDetails']['student_photo'] == ''
            ? 'public/uploads/staff/demo/staff.jpg'
            : user['data']['userDetails']['student_photo'];
      } else if (rule == 3) {
        image = user['data']['userDetails']['guardian_photo'] == null ||
                user['data']['userDetails']['guardian_photo'] == ''
            ? 'public/uploads/staff/demo/staff.jpg'
            : user['data']['userDetails']['guardian_photo'];
      }

      // print("IMAMMMAMA : $image");
      if (isSuccessed!) {
        saveBooleanValue('isLogged', isSuccessed);
        saveStringValue('email', email);
        saveStringValue('password', password);
        saveStringValue('id', '$id');
        saveStringValue('rule', '$rule');
        saveStringValue('schoolId', '$schoolId');
        saveStringValue('image', '$image');
        saveStringValue('isAdministrator', '$isAdministrator');
        saveStringValue('lang', 'en');
        saveStringValue('token', token.toString());
        AppFunction.getFunctions(
            context, rule.toString(), zoom.toString(), showFunctions);
      }
    }
    return isSuccessed;
  }

  Future<String?> getData2(BuildContext context) async {
    bool? isSuccessed = false;
    dynamic id;
    dynamic rule;
    dynamic schoolId;
    String? image;
    String? isAdministrator;
    String zoom;
    String? token;
    String? schoolName;
    String? schoolCode;
    String? schoolAddress;
    String? schoolPhone;
    String? schoolEmail;
    String schoolImage;
    String sessionYear;
    String? websiteURL;
    dynamic academicId;
    bool? isSuccessedSchool;
    var schoolMessage;
    Map<String, bool?> showFunctions = {};

    var message;
//    InfixApi api = InfixApi();

    bool isNullOrEmpty(Object? o) => o == "";
    print(InfixApi.login(email, password));
    try {
      DIO.Dio dio = DIO.Dio();
      DIO.Response response =
          await dio.get(InfixApi.login(email, password)).catchError((e) {
        print(e.toString());
        message = getErrorString(e);
        print('DIO ERROR Login: $message');
        Utils.showToast(message);
      });
      print("Response $response");
      if (response.statusCode == 200) {
        var user = response.data;
        isSuccessed = user['success'];
        message = user['message'];
        id = user['data']['user']['id'];
        rule = user['data']['user']['role_id'];
        schoolId = user['data']['user']['school_id'];
        isAdministrator = user['data']['user']['is_administrator'];
        token = user['data']['accessToken'];
        dio.options.headers["authorization"] = "Bearer $token";
        final response2 = await http
            .get(Uri.parse(InfixApi.generalSetting(schoolId)),
                headers: Utils.setHeader(token.toString()))
            .catchError((e) {
          message = getErrorString(e);
          // Utils.showToast(message);
          print('DIO ERROR: $message');
        });
        if (response2.statusCode == 200) {
          var user2 = jsonDecode(response2.body);
          isSuccessedSchool = user2['success'];
          schoolName = user2['data']['school_name'];
          print(schoolName);
          schoolCode = user2['data']['school_code'];
          schoolAddress = user2['data']['address'];
          schoolPhone = user2['data']['phone'];
          schoolEmail = user2['data']['email'];
          schoolImage = isNullOrEmpty(user2['data']['logo'])
              ? 'public/uploads/staff/demo/staff.jpg'
              : user2['data']['data'].toString();
          academicId = user2['data']['academic_id'];
          websiteURL = user2['data']['website_url'];
          showFunctions.addAll({
            'Dormitory': user2['data']['show_dormitory'] == 1 ? true : false
          });
          showFunctions.addAll({
            'Transport': user2['data']['show_transport'] == 1 ? true : false
          });
          showFunctions
              .addAll({'Fees': user2['data']['show_fees'] == 1 ? true : false});
          showFunctions.addAll({
            'Profile': (user2['data']['show_profile'] != null &&
                    user2['data']['show_profile'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Routine': (user2['data']['show_routine'] != null &&
                    user2['data']['show_routine'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Homework': (user2['data']['show_homework'] != null &&
                    user2['data']['show_homework'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Study Materials': (user2['data']['study_materials'] != null &&
                    user2['data']['study_materials'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Timeline': (user2['data']['show_timeline'] != null &&
                    user2['data']['show_timeline'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Attendance': (user2['data']['show_attendance'] != null &&
                    user2['data']['show_attendance'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Examination': (user2['data']['show_examination'] != null &&
                    user2['data']['show_examination'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Leave': (user2['data']['show_leave'] != null &&
                    user2['data']['show_leave'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Notice': (user2['data']['show_notice'] != null &&
                    user2['data']['show_notice'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Subjects': (user2['data']['show_subjects'] != null &&
                    user2['data']['show_subjects'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Teacher': (user2['data']['show_teachers'] != null &&
                    user2['data']['show_teachers'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Library': (user2['data']['show_library'] != null &&
                    user2['data']['show_library'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Transport': (user2['data']['show_transport'] != null &&
                    user2['data']['show_transport'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Notifications': (user2['data']['show_notifications'] != null &&
                    user2['data']['show_notifications'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Settings': (user2['data']['show_settings'] != null &&
                    user2['data']['show_settings'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Students': (user2['data']['show_students'] != null &&
                    user2['data']['show_students'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Academic': (user2['data']['show_academic'] != null &&
                    user2['data']['show_academic'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Contents': (user2['data']['show_contents'] != null &&
                    user2['data']['show_contents'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Zoom': (user2['data']['show_zoom'] != null &&
                    user2['data']['show_zoom'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'About': (user2['data']['show_about'] != null &&
                    user2['data']['show_about'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Visitors Book': (user2['data']['show_visitors_book'] != null &&
                    user2['data']['show_visitors_book'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Admission Enquiry':
                (user2['data']['show_admission_enquiry'] != null &&
                        user2['data']['show_admission_enquiry'] == 0)
                    ? false
                    : true
          });
          showFunctions.addAll({
            'Gate Pass': (user2['data']['show_gate_pass'] != null &&
                    user2['data']['show_gate_pass'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Attendance Report':
                (user2['data']['show_attendance_report'] != null &&
                        user2['data']['show_attendance_report'] == 0)
                    ? false
                    : true
          });
          showFunctions.addAll({
            'Notice Board': (user2['data']['show_notice_board'] != null &&
                    user2['data']['show_notice_board'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Notification': (user2['data']['show_notification'] != null &&
                    user2['data']['show_notification'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Calendar': (user2['data']['show_calendar'] != null &&
                    user2['data']['show_calendar'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Online Exam': (user2['data']['show_online'] != null &&
                    user2['data']['show_online'] == 0)
                ? false
                : true
          });
          showFunctions.addAll({
            'Assignment': (user2['data']['show_assignment'] != null &&
                    user2['data']['show_assignment'] == 0)
                ? false
                : true
          });

          showFunctions.forEach((key, value) {
            saveBooleanValue(key, value == null ? true : value);
          });

          if (isSuccessedSchool!) {
            saveStringValue('schoolName', schoolName.toString());
            Utils.getStringValue('schoolName').then((value) => print(value));
            saveStringValue('schoolAddress', schoolAddress.toString());
            saveStringValue('schoolCode', schoolCode.toString());
            saveStringValue('schoolPhone', schoolPhone.toString());
            saveStringValue('schoolEmail', schoolEmail.toString());
            saveStringValue('academicId', '$academicId');
            Utils.getStringValue('academicId').then((value) => print(value));
            saveStringValue('websiteURL', websiteURL.toString());
            saveStringValue('schoolImage', schoolImage.toString());
          }
        }
        print('Access token: $token');
        // print("ZOOM: ${user['data']['system_settings']}");
        zoom = user['data']['system_settings'] == null
            ? '1'
            : user['data']['system_settings'][0]['Zoom']
                .toString(); // TODO:: CHANGE LATER WHEN API AVAILABLE

        print("STUDENT PHOTO: ${user['data']['userDetails']}");

        if (rule == 1 || rule == 4 || rule == 5 || rule == 9) {
          image = isNullOrEmpty(user['data']['userDetails']['staff_photo'])
              ? 'public/uploads/staff/demo/staff.jpg'
              : user['data']['userDetails']['staff_photo'].toString();
        } else if (rule == 2) {
          image = isNullOrEmpty(user['data']['userDetails']['student_photo'])
              ? 'public/uploads/staff/demo/staff.jpg'
              : user['data']['userDetails']['student_photo'].toString();
        } else if (rule == 3) {
          image = isNullOrEmpty(user['data']['userDetails']['guardian_photo'])
              ? 'public/uploads/staff/demo/staff.jpg'
              : user['data']['userDetails']['guardian_photo'].toString();
        }
        if (isSuccessed!) {
          saveBooleanValue('isLogged', isSuccessed);
          saveStringValue('email', email);
          saveStringValue('password', password);
          saveStringValue('id', '$id');
          saveStringValue('rule', '$rule');
          saveStringValue('schoolId', '$schoolId');
          saveStringValue('image', '$image');
          saveStringValue('isAdministrator', '$isAdministrator');
          saveStringValue('lang', 'en');
          saveStringValue('token', token.toString());
          saveStringValue('zoom', zoom.toString());
          AppFunction.getFunctions(
              context, rule.toString(), zoom.toString(), showFunctions);
        }
        return message;
      } else {
        return response.data['message'];
      }
    } catch (e) {
      message = getErrorString(e);
      // Utils.showToast(message);
      print(e);
      print(message);
    }
    return message;
  }

  Future<bool> saveBooleanValue(String key, bool value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    return prefs.setBool(key, value);
  }

  Future<bool> saveStringValue(String key, String value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    return prefs.setString(key, value);
  }

  String getErrorString(e) {
    if (e is DIO.DioException) {
      if (e.type == DIO.DioExceptionType.connectionTimeout) {
        return "Connection Timeout";
      } else if (e.type == DIO.DioExceptionType.sendTimeout) {
        return "Send Timeout";
      } else if (e.type == DIO.DioExceptionType.receiveTimeout) {
        return "Recieve Timeout";
      } else if (e.type == DIO.DioExceptionType.badResponse) {
        if (e.response != null) {
          return e.response!.data['message'];
        }
      } else if (e.type == DIO.DioExceptionType.connectionError) {
        return "Connection Error";
        // Handle other DioError exceptions
      } else {
        return "Something Went Wrong";
      }
    }
    return "Something Went Wrong";
  }
}
