import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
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
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'baseurl/baseurl.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();
class MyHttpOverrides extends HttpOverrides{
  @override
  HttpClient createHttpClient(SecurityContext? context){
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port)=> true;
  }
}

/// ========== FCM BACKGROUND NOTIFICATION HANDLER ==========
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp();
  }

  print("BACKGROUND MSG 👉 ${message.data}");
}
Future<void> main() async {
  HttpOverrides.global = MyHttpOverrides();
  WidgetsFlutterBinding.ensureInitialized();
  Platform.isAndroid ? await Firebase.initializeApp(
    options: kIsWeb || Platform.isAndroid
        ? const FirebaseOptions(
      apiKey: 'AIzaSyAOn4ZgA0ZFZ9PC5g4iD1R4ZdGqo8mhrvU',
      appId: '1:723373261046:android:20f04ceac2910522a3ecd7',
      messagingSenderId: '723373261046',
      projectId: 'jhatfatdriver-56f54',
      storageBucket: "jhatfatdriver-56f54.firebasestorage.app",
    )
        : null,
  ) : await Firebase.initializeApp();

  const AndroidInitializationSettings initializationSettingsAndroid =
  AndroidInitializationSettings('@drawable/logo_user');

  final InitializationSettings initializationSettings =
  InitializationSettings(android: initializationSettingsAndroid);

  await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
  flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>();

  await androidImplementation?.createNotificationChannel(
    const AndroidNotificationChannel(
      'custom_channel',
      'Custom Notification',
      importance: Importance.max,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('ringtone'),
    ),
  );

  // await flutterLocalNotificationsPlugin
  //     .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
  //     ?.createNotificationChannel(channel);

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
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

  print( 'Device_token $deviceId');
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

    setupNotification();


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


  void setupNotification() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(alert: true, badge: true, sound: true);

    //// Foreground Notification
    FirebaseMessaging.onMessage.listen((message) {
      print("FOREGROUND MESSAGE: ${message.notification?.title}");

      if (message.notification != null) {
        flutterLocalNotificationsPlugin.show(
          0,
          message.notification!.title,
          message.notification!.body,
          NotificationDetails(
            android: AndroidNotificationDetails(
              'custom_channel', // MUST MATCH ABOVE
              'Custom Notification',
              importance: Importance.max,
              priority: Priority.high,
              playSound: true,
              // sound: RawResourceAndroidNotificationSound('custom_sound'),
              sound: RawResourceAndroidNotificationSound('ringtone'),
            ),
          ),
        );
      }
    });
  }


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
