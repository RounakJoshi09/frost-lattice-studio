// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Package imports:
import 'package:fluttertoast/fluttertoast.dart';
import 'package:infixedu/utils/custom_widgets/CustomRadioButton/AllColors.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class Utils {
  static Future<bool> saveBooleanValue(String key, bool value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.setBool(key, value);
  }

  static Future<bool> saveStringValue(String key, String value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    return prefs.setString(key, value);
  }

  static Future<bool> saveIntValue(String key, int value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    return prefs.setInt(key, value);
  }

  static Future<bool> getBooleanValue(String key) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key) ?? false;
  }

  static Future<String?> getStringValue(String key) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    // print(prefs.getString(key));
    return prefs.getString(key);
  }

  static Future<int?> getIntValue(String key) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    // prefs.clear();
    return prefs.getInt(key);
  }

  static Future<bool> clearAllValue() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.clear();
  }

  Future checkService() async {
    // final response = await http.get(Uri.parse(InfixApi.service),
    //     headers: {'Accept': 'application/json'});
    // print("Response Body");
    // print(response.body);
    // var decode = jsonDecode(response.body);
    return true;
  }

  static Future<String> getTranslatedLanguage(
      String languageCode, String? key) async {
    Map<dynamic, dynamic>? _localisedValues;
    String jsonContent = await rootBundle
        .loadString("assets/locale/localization_$languageCode.json");
    _localisedValues = json.decode(jsonContent);
    return _localisedValues![key] ?? "$key";
  }

  static setHeader(String? token) {
    Map<String, String> header = {
      'Content-type': 'application/json',
      'Accept': 'application/json',
      'Authorization': token == null ? '' : token,
    };
    return header;
  }

  static void showToast(String message) {
    Fluttertoast.showToast(
        msg: message,
        textColor: Colors.white,
        backgroundColor: Color.fromARGB(255, 255, 190, 0),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1);
  }

  static BoxDecoration gradientBtnDecoration = BoxDecoration(
      borderRadius: BorderRadius.circular(25.0),
      gradient: LinearGradient(
        colors: [
          Color.fromARGB(255, 71, 62, 151),
          Color.fromARGB(255, 125, 139, 230),
        ],
      ));
  static BoxDecoration gradientBtnPrev = BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        colors: [
          Color.fromARGB(255, 71, 62, 151),
          Color.fromARGB(255, 125, 139, 230),
        ],
      ));
  static BoxDecoration markForReview = BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        colors: [
          Color.fromARGB(255, 224, 91, 2),
          Color.fromARGB(61, 190, 108, 31),
        ],
      ));

  static BoxDecoration gradientBtnDisable = BoxDecoration(
    borderRadius: BorderRadius.circular(25.0),
    color: Colors.grey,
  );

  static Text checkTextValue(text, value) {
    return Text(
      "$text:: " + value.toString(),
      style: TextStyle(fontSize: 18),
    );
  }

  static Widget noDataWidget() {
    return Center(
        child: Text('No data available.',
            style: TextStyle(
              fontFamily: 'poppins',
              fontSize: ScreenUtil().setSp(16.0),
              fontWeight: FontWeight.bold,
              color: Color(0xFF415094),
            )));
  }

  static Widget noNoticeWidget() {
    return Center(
        child: Text('No data available.',
            style: TextStyle(
              fontFamily: 'poppins',
              fontSize: ScreenUtil().setSp(18.0),
              fontWeight: FontWeight.bold,
              color: AllColors.mainColor,
            )));
  }

  static Widget noInfoWidget(String s) {
    return Center(
        child: Text('No $s Found',
            style: TextStyle(
              fontFamily: 'poppins',
              fontSize: ScreenUtil().setSp(16.0),
              fontWeight: FontWeight.bold,
              color: Color(0xFF415094),
            )));
  }

  static Widget noExamWidget() {
    return Center(
        child: Text('No Exam Found.',
            style: TextStyle(
              fontFamily: 'poppins',
              fontSize: ScreenUtil().setSp(16.0),
              fontWeight: FontWeight.bold,
              color: Color(0xFF415094),
            )));
  }

  static void openDialer(BuildContext context, String mobileNo) async {
    String dialerURlAndroid = "tel://$mobileNo";

    if (await canLaunchUrl(Uri.parse(dialerURlAndroid))) {
      await launchUrl(Uri.parse(dialerURlAndroid));
    } else {
      Utils.showToast("Something Went Wrong");
    }

// if (Platform.isIOS) {
//   if (await canLaunchUrl(Uri.parse(whatsappURLIos))) {
//     await launchUrl(Uri.parse(whatsappURLIos));
//   } else {
//     _showToast(text: "whatsapp no installed");
//   }
// } else {
//   if (await canLaunchUrl(Uri.parse(whatsappURlAndroid))) {
//     await launchUrl(Uri.parse(whatsappURlAndroid));
//   } else {
//     _showToast(text: "whatsapp no installed");
//   }
// }
  }

  static String formatTimeToAMPM(DateTime dateTime) {
    return DateFormat('hh:mm a').format(dateTime);
  }

  static String formatDate(DateTime date) {
    return DateFormat('dd-mm-yyyy').format(date);
  }

  static Future<Object> showExitAlertDialog(BuildContext context,Function submitExamFunction) async {
    return showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(
                'Exit Exam',
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      fontSize: ScreenUtil().setSp(20),
                      color: Color.fromARGB(255, 255, 190, 0),
                    ),
              ),
              content: Text(
                'Do you want to exit the exam?',
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    fontSize: ScreenUtil().setSp(18), color: Colors.black),
              ),
              icon: Icon(Icons.dangerous_sharp, color: Colors.red, size: 50),
              actions: <Widget>[
                TextButton(
                  child: Text(
                    'Cancel',
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        fontSize: ScreenUtil().setSp(20), color: Colors.black),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop(false);
                  },
                ),
                TextButton(
                  child: Text(
                    'Exit',
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        fontSize: ScreenUtil().setSp(20), color: Colors.red),
                  ),
                  onPressed: () {
                    submitExamFunction();
                    Navigator.of(context).pop(true);
                    Navigator.of(context).pop(true);
                  },
                ),
              ],
            );
          },
        ) ??
        false;
  }

  static void showQuizResult(
      BuildContext context,
      totalQuestion,
      attemptedQuestion,
      skippedQuestion,
      Function submitExam,
      bool showLoader) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Stack(
          children: [
            showLoader == true
                ? Center(child: CircularProgressIndicator())
                : Container(),
            AlertDialog(
              title: Text(
                'Exam Review',
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      fontSize: ScreenUtil().setSp(20),
                      color: Color.fromARGB(255, 255, 190, 0),
                    ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total Questions: ${totalQuestion}'),
                  SizedBox(height: 10),
                  Text(
                    'Attempted Questions: ${attemptedQuestion}',
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                          fontSize: ScreenUtil().setSp(16),
                          color: Colors.green,
                        ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Skipped Questions: ${skippedQuestion}',
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                          fontSize: ScreenUtil().setSp(16),
                          color: Colors.red,
                        ),
                  ),
                ],
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'Cancel',
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        fontSize: ScreenUtil().setSp(16), color: Colors.red),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    submitExam();
                  },
                  child: Text('Submit'),
                ),
              ],
            ),
            
          ],
        );
      },
    );
  }
}
