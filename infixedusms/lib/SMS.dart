import 'package:background_sms/background_sms.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:infixedusms/main.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:radio_grouped_buttons/radio_grouped_buttons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sim_data/sim_data.dart';

import 'Api.dart';
import 'Config/app_config.dart';
import 'ReceiveSms.dart';
import 'Utils.dart';
import 'package:http/http.dart' as http;

class SendSms extends StatefulWidget {
  @override
  _SendSmsState createState() => _SendSmsState();
}

class _SendSmsState extends State<SendSms> {
  String _id;

  String _token;

  String _name = '';

  List<String> messageLogs = [];

  FirebaseMessaging messaging = FirebaseMessaging.instance;

  String _notificationToken;

  List<SimCard> simcard = [];
  int simNumber = 0;
  List<String> simNames = [];

  bool simGet = false;

  notificationSubscription() async {
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );
    messaging.getToken().then((value) {
      setState(() {
        _notificationToken = value;
        sendTokenToServer(_notificationToken);
        print('Notify TOKEN Got: $_notificationToken');
      });
    });
    print('User granted permission: ${settings.authorizationStatus}');

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      final receivedSms = receivedSmsFromJson(message.data['message']);

      if (receivedSms.phoneNumber != null) {
        if (mounted) {
          Future.delayed(Duration(seconds: 5), () async {
            var result = await BackgroundSms.sendMessage(
                phoneNumber: receivedSms.phoneNumber,
                message: message.notification.body,
                simSlot: simNumber);
            if (result == SmsStatus.sent) {
              messageLogs.add(
                  'SMS will be sent to ${receivedSms.phoneNumber} :  ${message.notification.body}');
              print("Sent");
            } else {
              messageLogs.add(
                  'SMS failed to sent to ${receivedSms.phoneNumber} :  ${message.notification.body}');
              print("Failed");
            }
          });
        }
      }
    });
  }

  void sendTokenToServer(String token) async {
    print('Send token: $token');
    final response = await http.get(Uri.parse(InfixApi.setToken(_id, token)),
        headers: Utils.setHeader(_token));

    print(response.body);
    if (response.statusCode == 200) {
      print(response.body.toString());
      print('token updated : $token');
    } else {
      throw Exception('Failed to load');
    }
  }

  requestPermission() async {
    await Permission.sms.request();
    var status = await Permission.sms.status;
    if (status.isDenied) {
      messageLogs.add('SMS Permission denied');
    } else if (status.isGranted) {
      messageLogs.add('SMS Permission granted');
    }
    setState(() {
      // permissionsGranted = permission;
    });
  }

  Stream<List<String>> getRandomValues() async* {
    print(messageLogs);
    while (true) {
      await Future.delayed(Duration(seconds: 1));
      yield messageLogs;
    }
  }

  @override
  void initState() {
    Utils.getStringValue('id').then((value) {
      _id = value;
    });
    Utils.getStringValue('token').then((value) {
      _token = value;
    });
    Utils.getStringValue('name').then((value) {
      _name = value;
    });
    getTelephonyInfo();
    requestPermission();

    this.notificationSubscription();
    super.initState();
  }

  Future<List<SimCard>> getTelephonyInfo() async {
    try {
      SimData simData = await SimDataPlugin.getSimData();
      simData.cards.forEach((SimCard s) {
        simNames.add(s.carrierName);
        simcard.add(s);
        print(s.subscriptionId);
      });
      setState(() {
        simGet = true;
      });
    } catch (e) {
      debugPrint("error! code: ${e.code} - message: ${e.message}");
      setState(() {
        simGet = false;
      });
    }
    return simcard;
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          automaticallyImplyLeading: false,
          flexibleSpace: Container(
            height: 70,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(AppConfig.appToolbarBackground),
                fit: BoxFit.fill,
              ),
              color: Colors.deepPurple,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.max,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Image.asset(
                    AppConfig.appLogo,
                    width: 70,
                  ),
                ),
              ],
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0.0,
          actions: [
            IconButton(
              onPressed: () async {
                final SharedPreferences prefs =
                    await SharedPreferences.getInstance();
                prefs.clear();
                Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (context) => LoginScreen()));
              },
              icon: Icon(Icons.logout),
              tooltip: 'Logout',
            )
          ],
        ),
        backgroundColor: Colors.white,
        body: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'Welcome ' + _name ?? '',
                style: Theme.of(context)
                    .textTheme
                    .bodyText1
                    .copyWith(fontSize: 18),
              ),
            ),
            SizedBox(
              height: 5,
            ),
            simGet
                ? Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.sim_card),
                            Text(
                              'Select SIM',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyText1
                                  .copyWith(fontSize: 18),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        Container(
                          child: CustomRadioButton(
                            buttonLables: simNames,
                            buttonValues: simcard,
                            initialSelection: 0,
                            radioButtonValue: (value, index) async {
                              if (index == 0) {
                                setState(() {
                                  simNumber = 0;
                                  messageLogs.add(
                                      'Selected SIM: ${value.carrierName}');
                                });
                              } else if (index == 1) {
                                simNumber = 1;
                                messageLogs
                                    .add('Selected SIM: ${value.carrierName}');
                              }
                            },
                            horizontal: true,
                            enableShape: false,
                            buttonSpace: 0,
                            buttonColor: Colors.white,
                            selectedColor: Colors.deepPurpleAccent,
                            elevation: 3,
                            buttonHeight: 30,
                          ),
                        ),
                      ],
                    ),
                  )
                : Container(),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.list_alt_outlined),
                      Text(
                        'SMS Log',
                        style: Theme.of(context)
                            .textTheme
                            .bodyText1
                            .copyWith(fontSize: 18),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () async {
                      messageLogs.clear();
                    },
                    child: Icon(
                      Icons.delete_forever,
                      color: Colors.black,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: StreamBuilder<List<String>>(
                  stream: getRandomValues(),
                  builder: (context, snapshot) {
                    if (snapshot.data == null) {
                      return Center(
                          child: Center(child: CupertinoActivityIndicator()));
                    } else {
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(snapshot.error.toString()),
                        );
                      } else {
                        if (snapshot.data.length > 0) {
                          return ClipRRect(
                            borderRadius: BorderRadius.all(Radius.circular(5)),
                            child: Container(
                              color: Colors.black,
                              padding: EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 5),
                              child: ListView.builder(
                                  shrinkWrap: true,
                                  reverse: true,
                                  physics: BouncingScrollPhysics(),
                                  itemCount: snapshot.data.length,
                                  itemBuilder: (context, index) {
                                    return Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        '> ' + snapshot.data[index],
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    );
                                  }),
                            ),
                          );
                        } else {
                          return ClipRRect(
                            borderRadius: BorderRadius.all(Radius.circular(5)),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 5),
                              color: Colors.black,
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  '> ' + 'Waiting for SMS...........',
                                  style: TextStyle(color: Colors.white),
                                  textAlign: TextAlign.start,
                                ),
                              ),
                            ),
                          );
                        }
                      }
                    }
                  }),
            ),
          ],
        ),
      ),
    );
  }
}
