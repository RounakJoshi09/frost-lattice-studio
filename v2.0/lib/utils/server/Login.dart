// Dart imports:
import 'dart:convert';
import 'dart:async';
import 'dart:developer';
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
import 'package:infixedu/utils/exception/DioException.dart';
import '../Utils.dart';

class Login {
  final String email;
  final String password;

  Login(this.email, this.password);

  Future<bool> getData(BuildContext context) async {
    bool isSuccessed = false;
    dynamic id;
    dynamic rule;
    dynamic schoolId;
    String image;
    String isAdministrator;
    String zoom;
    String token;

    Response response = await get(Uri.parse(InfixApi.login(email, password)));
    if (response.statusCode == 200) {
      print(response.body);
      Map<String, dynamic> user = jsonDecode(response.body) as Map;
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
      if (isSuccessed) {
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
        AppFunction.getFunctions(context, rule.toString(), zoom.toString());
      }
    }
    return isSuccessed;
  }

  Future<String> getData2(BuildContext context) async {
    bool isSuccessed = false;
    dynamic id;
    dynamic rule;
    dynamic schoolId;
    String image;
    String isAdministrator;
    String zoom;
    String token;
    String schoolName;
    String schoolCode;
    String schoolAddress;
    String schoolPhone;
    String schoolEmail;
    String schoolImage;
    String sessionYear;
    String websiteURL;
    dynamic academicId;
    bool isSuccessedSchool;
    var schoolMessage;

    var message;
//    InfixApi api = InfixApi();

    bool isNullOrEmpty(Object o) => o == null || o == "";
    print(InfixApi.login(email, password));
    try {
      DIO.Dio dio = DIO.Dio();
      DIO.Response response =
          await dio.get(InfixApi.login(email, password)).catchError((e) {
        message = DioExceptions.fromDioError(e).toString();
        print('DIO ERROR: $message');
      });
      print("Response $response");
      if (response.statusCode == 200) {
        print(response.data);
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
          message = DioExceptions.fromDioError(e).toString();
          print('DIO ERROR: $message');
        });
        if (response2.statusCode == 200) {
          var user2 = jsonDecode(response2.body);
          print(user2);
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
          if (isSuccessedSchool) {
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
        if (isSuccessed) {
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
          AppFunction.getFunctions(context, rule.toString(), zoom.toString());
        }
        return message;
      }
    } catch (e) {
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
}
