import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:driver/Account/UI/account_page.dart';
import 'package:driver/Auth/login_navigator.dart';
import 'package:driver/Locale/locales.dart';
import 'package:driver/Routes/routes.dart';
import 'package:driver/Themes/colors.dart';
import 'package:driver/Themes/style.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_phoenix/flutter_phoenix.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'baseurl/baseurl.dart';
class MyHttpOverrides extends HttpOverrides{
  @override
  HttpClient createHttpClient(SecurityContext? context){
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port)=> true;
  }
}
Future<void> _backgroundHandler(RemoteMessage message) async {
  FlutterRingtonePlayer().play(fromAsset: "images/quack-quack-23777.mp3",asAlarm: true);

}

Future<void> main() async {
  HttpOverrides.global = MyHttpOverrides();
  WidgetsFlutterBinding.ensureInitialized();
  Platform.isAndroid ? await Firebase.initializeApp(
    options: kIsWeb || Platform.isAndroid
        ? const FirebaseOptions(
      apiKey: 'AIzaSyDZkyPDwxcdxRLwGBu5mKP8j4L1vJAqyTQ',
      appId: '1:120228818733:android:3715661bb2ddf7c0e0ada4',
      messagingSenderId: '120228818733',
      projectId: 'jhatfatuser-ec040',
      storageBucket: "jhatfatuser-ec040.appspot.com",
    )
        : null,
  ) : await Firebase.initializeApp();
  setFirebase();
  SharedPreferences prefs = await SharedPreferences.getInstance();
  bool? result = prefs.getBool('islogin');

  String? deviceId = await getDeviceId();

  if (result ?? false) {
    await updateDeviceId(deviceId!); // Call the function to update device_id on your backend
  }
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    statusBarColor: kMainTextColor.withOpacity(0.5),
  ));
  runApp(
      MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Home())
  );
}

Future<String?> getDeviceId() async {
  final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
  String? deviceId = '';

  if (Platform.isAndroid) {
    AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
    final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
    deviceId = await _firebaseMessaging.getToken();
    // print('Device id: $deviceToken');

    // deviceId = androidInfo.androidId ?? ''; // Unique Android device ID
  } else if (Platform.isIOS) {
    IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
    deviceId = iosInfo.identifierForVendor ?? ''; // Unique iOS device ID
  }

  return deviceId;
}
Future<void> updateDeviceId(String deviceId) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  final response = await http.post(
    Uri.parse(driverlogin), // Replace with your endpoint
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'phone':  prefs.getString('delivery_boy_phone'),
      'device_id': deviceId
    }
    ),
  );

  if (response.statusCode == 200) {
    print('Device ID updated successfully');
  } else {
    print('Failed to update Device ID');
  }
}

class Home extends StatefulWidget {


  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  bool ? result;
  bool _locationPermissionGranted = false;

  String _locationStatus = 'Permission not granted';


  @override
  void initState() {
    // TODO: implement initState

    _checkLocationPermission();

    getShared();
   Timer(Duration(seconds: 2), () {
     if(result != null && result!){
      print("Condition running 1");
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=> GomarketHome()));
     }else{
       Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=> Gomarket()));
     }
   });
    super.initState();
  }
  void getShared()async{
    SharedPreferences prefs = await SharedPreferences.getInstance();
    result = prefs.getBool('islogin');
  }
/*
  void navigator(){
    Phoenix(child: (result != null && result) ? GomarketHome() : Gomarket());
  }
*/


  Future<void> _checkLocationPermission() async {
    LocationPermission permission;
    bool serviceEnabled;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _locationStatus = 'Location services are disabled.';
      });
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _locationStatus = 'Location permission denied.';
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _locationStatus = 'Location permission permanently denied.';
      });
      return;
    }

    if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      setState(() {
        _locationPermissionGranted = true;
        _locationStatus = 'Location permission granted.';
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Image.asset(
          "images/logos/logo_delivery.png",
          height: 130.0,
          width: 99.7,
        ),
      ),
    );
  }
}


FlutterLocalNotificationsPlugin ? flutterLocalNotificationsPlugin;

void setFirebase() async {
  await Firebase.initializeApp();

  FirebaseMessaging messaging = FirebaseMessaging.instance;
  iosPermission();

  flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  var initializationSettingsAndroid =
      AndroidInitializationSettings('logo_user');
  // var initializationSettingsIOS = DarwinInitializationSettings(
  //     onDidReceiveLocalNotification: onDidReceiveLocalNotification);
  // var initializationSettings = InitializationSettings(
  //     android: initializationSettingsAndroid, iOS: initializationSettingsIOS);
  // await flutterLocalNotificationsPlugin?.initialize(initializationSettings,
  //     onDidReceiveNotificationResponse: selectNotification);
  messaging.getToken().then((value) {
  });

  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    RemoteNotification? notification = message.notification;
    _showNotification(flutterLocalNotificationsPlugin!,
        '${message.notification?.title}', '${message.notification?.body}');
  });

  FirebaseMessaging.onBackgroundMessage(_backgroundHandler);
}

Future<dynamic> onDidReceiveLocalNotification(
    int? id, String? title, String? body, String? payload) async {
  _showNotification(flutterLocalNotificationsPlugin!, '${title}', '${body}');
}

Future<void> _showNotification(
    FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin,
    dynamic title,
    dynamic body) async {
  FlutterRingtonePlayer().play(fromAsset: "images/quack-quack-23777.mp3",asAlarm: true);
  const AndroidNotificationDetails androidPlatformChannelSpecifics =
      AndroidNotificationDetails('4579', 'Notify',
          importance: Importance.max,
          priority: Priority.high,
          playSound: false,
          ticker: 'ticker');
  const DarwinNotificationDetails iOSPlatformChannelSpecifics =
      DarwinNotificationDetails(presentSound: false);
  DarwinNotificationDetails iosDetail =
      DarwinNotificationDetails(presentAlert: true);

  const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics);
  await flutterLocalNotificationsPlugin.show(
      0, '${title}', '${body}', platformChannelSpecifics,
      payload: 'item x');
}

void selectNotification(var payload) async {
  if (payload != null) {}
}

Future<dynamic> myBackgroundMessageHandler(Map<String, dynamic> message) async {
  await Firebase.initializeApp();
  _showNotification(
      flutterLocalNotificationsPlugin!,
      '${message['notification']['title']}',
      '${message['notification']['body']}');
}



void iosPermission() async{
  await FirebaseMessaging.instance
      .setForegroundNotificationPresentationOptions(
    alert: true, // Required to display a heads up notification
    badge: true,
    sound: true,
  );
}

class Gomarket extends StatelessWidget {


  @override
  Widget build(BuildContext context) {
     Firebase.initializeApp();
    return MaterialApp(
      localizationsDelegates: [
        const AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: [
        const Locale('en'),
        const Locale('hi'),
      ],
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      home: LoginNavigator(),
      routes: PageRoutes().routes(),
    );
  }
}

class GomarketHome extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: [
        const AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: [
        const Locale('en'),
        const Locale('hi'),
      ],
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      home: AccountPage(),
      routes: PageRoutes().routes(),
    );
  }
}
