// Flutter imports:
import 'package:flutter/cupertino.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Package imports:
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Project imports:
import 'package:infixedu/screens/SplashScreen.dart';
import 'package:infixedu/utils/Utils.dart';
import 'package:infixedu/utils/error.dart';
import 'package:infixedu/utils/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).timeout(
      Duration(seconds: 10),
      onTimeout: () {
        debugPrint('Firebase initialization timed out - continuing without Firebase');
        throw Exception('Firebase timeout');
      },
    );
    debugPrint('Firebase initialized successfully');
  } catch (e) {
    debugPrint('Firebase initialization failed: $e - App will continue without notifications');
  }
  
  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
    statusBarColor:
        Color.fromARGB(255, 255, 190, 0),
  ));
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool? isRTL;

  @override
  void initState() {
    super.initState();

    Utils.getIntValue('locale').then((value) {
      setState(() {
        isRTL = false;
        //Utils.showToast('$isRTL');
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    return FutureBuilder(
        future: Utils().checkService(),
        builder: (context, snapshot) {
          print("Snapshot Data");
          print(snapshot.data);
          if (true) {
            if (true) {
              return isRTL != null
                  ? isRTL!
                      ? ScreenUtilInit(
                          designSize: Size(360, 690),
                          builder: (context, child) => MaterialApp(
                                title: "Eduwhiz",
                                debugShowCheckedModeBanner: false,
                                theme: basicTheme(),
                                home: Scaffold(
                                  body: Splash(),
                                ),
                                localizationsDelegates: [
                                  GlobalMaterialLocalizations.delegate,
                                  GlobalWidgetsLocalizations.delegate,
                                  GlobalCupertinoLocalizations.delegate,
                                ],
                                supportedLocales: [
                                  Locale("fa", "IR"),
                                ],
                              ))
                      : ScreenUtilInit(
                          designSize: Size(360, 690),
                          builder: (context, child) => MaterialApp(
                            title: "Eduwhiz",
                            debugShowCheckedModeBanner: false,
                            theme: basicTheme(),
                            home: Scaffold(
                              body: Splash(),
                            ),
                          ),
                        )
                  : ScreenUtilInit(
                      designSize: Size(360, 690),
                      builder: (context, child) => Material(
                          child: Directionality(
                              textDirection: TextDirection.ltr,
                              child: Center(
                                  child: CupertinoActivityIndicator()))));
            } else {
              return MaterialApp(
                debugShowCheckedModeBanner: false,
                home: ErrorPage(),
              );
            }
          }
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(body: Center(child: CupertinoActivityIndicator())),
          );
        });
  }
}
