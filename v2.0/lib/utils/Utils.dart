// Dart imports:
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:dio/dio.dart';
import 'package:file_utils/file_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Package imports:
import 'package:fluttertoast/fluttertoast.dart';
import 'package:infixedu/screens/student/studyMaterials/StudyMaterialViewer.dart';
import 'package:infixedu/utils/FunctinsData.dart';
import 'package:infixedu/utils/apis/Apis.dart';
import 'package:infixedu/utils/custom_widgets/CustomRadioButton/AllColors.dart';
import 'package:infixedu/utils/widget/ScaleRoute.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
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

  static Future<Object> showExitAlertDialog(
      BuildContext context, Function submitExamFunction) async {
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

  static Future<bool> checkPermissions(BuildContext context) async {
    PermissionStatus permissionStatus = await Permission.storage.status;
    if (permissionStatus != PermissionStatus.granted) {
      try {
        // openAppSettings();
        // await Permission.storage.request();
        permissionStatus = await Permission.storage.status;
      } on Exception {
        debugPrint("Error");
      }

      if (permissionStatus == PermissionStatus.granted) {
        print("write  permission ok");
        return true;
      } else {
        permissionsDenied(context);
        return false;
      }
    } else {
      print("write permission ok");
      return true;
    }
  }

  static void permissionsDenied(BuildContext context) {
    showDialog(
        context: context,
        builder: (BuildContext _context) {
          return SimpleDialog(
            title: const Text("Permission denied"),
            children: <Widget>[
              Container(
                padding:
                    EdgeInsets.only(left: 30, right: 30, top: 15, bottom: 15),
                child: const Text(
                  "You must grant storage permission to use this application",
                  style: TextStyle(fontSize: 18, color: Colors.black54),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => openAppSettings(),
                icon: Icon(Icons.settings),
                label: Text('Open Settings'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromARGB(255, 255, 190, 0),
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
              )
            ],
          );
        });
  }

  static showDownloadAlertDialog(
      BuildContext context, String? title, String? fileLink) {
    // set up the buttons
    Widget cancelButton = TextButton(
      child: Text(
        "No",
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      onPressed: () {
        Navigator.of(context, rootNavigator: true).pop('dialog');
      },
    );
    Widget yesButton = TextButton(
      child:
          Text("Download", style: Theme.of(context).textTheme.headlineMedium),
      onPressed: () {
        fileLink != null
            ? downloadFile(fileLink, context, title)
            : Utils.showToast('no file found');
        Navigator.of(context, rootNavigator: true).pop('dialog');
      },
    );

    // set up the AlertDialog
    AlertDialog alert = AlertDialog(
      title: Text(
        "Download",
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      content: Text("Would you like to download the file?"),
      actions: [
        cancelButton,
        yesButton,
      ],
    );

    // show the dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }

  static Future<void> downloadFile(
      String url, BuildContext context, String? title) async {
    Dio dio = Dio();

    String dirloc = "";
    if (Platform.isAndroid) {
      dirloc = "/storage/emulated/0/Download/Eduwhiz";
    } else {
      dirloc = (await getApplicationDocumentsDirectory()).path +
          "/Downloads/Eduwhiz";
    }
    Utils.showToast(dirloc);
    String fileName =
        '${title}.${url.substring(url.lastIndexOf("/") + 1).split('.')[1]}';
    String fullPath = '$dirloc/$fileName';
    try {
      await Directory(dirloc).create(recursive: true);
      // FileUtils.mkdir([dirloc]);
      Utils.showToast("Downloading...");

      await dio.download(InfixApi.root + url, fullPath,
          options: Options(headers: {HttpHeaders.acceptEncodingHeader: "*"}),
          onReceiveProgress: (receivedBytes, totalBytes) async {
        dynamic received = ((receivedBytes / totalBytes) * 100);
        dynamic progress =
            ((receivedBytes / totalBytes) * 100).toStringAsFixed(0) + "%";
        if (received == 100.0) {
          if (url.contains('.pdf')) {
            Utils.showToast(
                "Download Completed. File is also available in your download folder.");
            Navigator.push(
                context,
                ScaleRoute(
                    page: DownloadViewer(
                        title: title, filePath: InfixApi.root + url)));
          } else {
            var file =
                await DefaultCacheManager().getSingleFile(InfixApi.root + url);
            OpenFile.open(file.path);

            Utils.showToast(
                "Download Completed. File is also available in your download folder.");

            // await canLaunch(InfixApi.root + url)
            //     ? await launch(InfixApi.root + url)
            //     : throw 'Could not launch ${InfixApi.root + url}';
          }
        }
      });
    } catch (e) {
      print(e);
    }
    String progress =
        "Download Completed.Go to the download folder to find the file";
  }

  static String convertToAmPm(String time24hr) {
    DateTime parsedTime = DateTime.parse('1970-01-01 $time24hr');

    int hour = parsedTime.hour;
    String minute = parsedTime.minute.toString().padLeft(2, '0');
    String second = parsedTime.second.toString().padLeft(2, '0');
    String period;

    if (hour < 12) {
      period = "AM";
      if (hour == 0) {
        hour = 12;
      }
    } else {
      period = "PM";
      if (hour > 12) {
        hour -= 12;
      }
    }

    return "${hour.toString().padLeft(2, '0')}:$minute $period";
  }
}
