
import 'package:flutter/material.dart';
import 'package:infixedusms/SMS.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart' as DIO;

import 'Api.dart';
import 'DioException.dart';

class Login {
  final String email;
  final String password;

  Login(this.email, this.password);

  Future<String> getData2(BuildContext context) async {
    bool isSuccessed = false;
    dynamic id;
    dynamic rule;
    dynamic schoolId;
    String isAdministrator;
    String name;
    String token;
    var message;

    try {
      DIO.Dio dio = DIO.Dio();
      DIO.Response response =
          await dio.get(InfixApi.login(email, password)).catchError((e) {
        message = DioExceptions.fromDioError(e).toString();
        print('DIO ERROR: $message');
      });
      if (response.statusCode == 200) {
        var user = response.data;
        isSuccessed = user['success'];
        message = user['message'];
        id = user['data']['user']['id'];
        rule = user['data']['user']['role_id'];
        schoolId = user['data']['user']['school_id'];
        isAdministrator = user['data']['user']['is_administrator'];
        name = user['data']['user']['full_name'];
        token = user['data']['accessToken'];
      }
      if (isSuccessed) {
        saveBooleanValue('isLogged', isSuccessed);
        saveStringValue('name', name);
        saveStringValue('email', email);
        saveStringValue('password', password);
        saveStringValue('id', '$id');
        saveStringValue('rule', '$rule');
        saveStringValue('schoolId', '$schoolId');
        saveStringValue('isAdministrator', '$isAdministrator');
        saveStringValue('token', token.toString());

        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => SendSms()));
      }
      return message;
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
