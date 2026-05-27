import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:driver/Components/entry_field.dart';
import 'package:driver/Themes/colors.dart';
import 'package:driver/baseurl/baseurl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SupportPage extends StatefulWidget {
  final String? number;

  const SupportPage({super.key, this.number});

  @override
  State<StatefulWidget> createState() {
    return SupportPageState();
  }
}

class SupportPageState extends State<SupportPage> {
  static const String id = 'support_page';

  var number = '';
  dynamic userIds;

  bool _inProgress = false;

  var messageController = TextEditingController();
  var numberController = TextEditingController();

  //  final String number;
  //
  //  SupportPage({this.number});

  @override
  void initState() {
    super.initState();
    getPrefValue();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0.0,
        title: Text('Support', style: Theme.of(context).textTheme.bodyLarge),
      ),
      body: SingleChildScrollView(
        child: Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                color: kCardBackgroundColor,
                child: Image(
                  image: AssetImage("images/logos/playstore.png"),
                  centerSlice: Rect.largest,
                  fit: BoxFit.fill,
                  //gomarketdelivery logo
                  height: 220,
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: EdgeInsets.only(left: 8.0, top: 16.0),
                      child: Text(
                        'Or Write us your queries',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                    SizedBox(height: 10.0),
                    Padding(
                      padding: EdgeInsets.only(left: 8.0, bottom: 16.0),
                      child: Text(
                        'Your words means a lot to us.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    EntryField(
                      image: 'images/icons/ic_phone.png',
                      label: 'PHONE NUMBER',
                      maxLength: 10,
                      maxLines: 1,
                      //                      initialValue: number,
                      controller: numberController,
                      readOnly: true,
                    ),
                    EntryField(
                      image: 'images/icons/ic_mail.png',
                      label: 'YOUR MESSAGE',
                      hint: 'Enter your message here',
                      controller: messageController,
                      maxLines: 5,
                    ),
                    SizedBox(height: 15),
                    Align(
                      alignment: Alignment.center,
                      child: _inProgress
                          ? Container(
                              alignment: Alignment.center,
                              height: 50.0,
                              child: Platform.isIOS
                                  ? new CupertinoActivityIndicator()
                                  : new CircularProgressIndicator(),
                            )
                          : Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 15,
                                horizontal: 20,
                              ),
                              child: ElevatedButton(
                                child: Text(
                                  'Submit',
                                  style: TextStyle(
                                    color: kWhiteColor,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30.0),
                                  ),
                                  backgroundColor: kMainColor,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _inProgress = true;
                                  });
                                  handleSubmit();
                                },
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void getPrefValue() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? userId = prefs.getInt('delivery_boy_id');
    dynamic user_phone = prefs.getString('delivery_boy_phone');
    setState(() {
      userIds = userId;
      number = user_phone;
      numberController.text = user_phone;
    });
  }

  void handleSubmit() {
    if (numberController.text.length > 9 &&
        messageController.text.length > 50) {
      var url = support;
      var client = http.Client();
      client
          .post(
            Uri.parse(url),
            body: {
              'user_id': '${userIds}',
              'user_number': '${numberController.text}',
              'message': '${messageController.text}',
            },
          )
          .then((value) {
            print('${value.body}');
            if (value.statusCode == 200) {
              var jsonData = jsonDecode(value.body);
              if (jsonData['status'] == "1") {
                setState(() {
                  _inProgress = false;
                  messageController.clear();
                  Fluttertoast.showToast(
                    msg: '${jsonData['message']}',
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.BOTTOM,
                    timeInSecForIosWeb: 1,
                    backgroundColor: Colors.black26,
                    textColor: Colors.white,
                    fontSize: 14.0,
                  );
                });
              } else {
                setState(() {
                  _inProgress = false;
                  Fluttertoast.showToast(
                    msg: 'Please try again!',
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.BOTTOM,
                    timeInSecForIosWeb: 1,
                    backgroundColor: Colors.black26,
                    textColor: Colors.white,
                    fontSize: 14.0,
                  );
                });
              }
            } else {
              setState(() {
                _inProgress = false;
                Fluttertoast.showToast(
                  msg: 'Please try again!',
                  toastLength: Toast.LENGTH_SHORT,
                  gravity: ToastGravity.BOTTOM,
                  timeInSecForIosWeb: 1,
                  backgroundColor: Colors.black26,
                  textColor: Colors.white,
                  fontSize: 14.0,
                );
              });
            }
          })
          .catchError((e) {
            setState(() {
              _inProgress = false;
            });
          });
    } else {
      setState(() {
        _inProgress = false;
      });
      Fluttertoast.showToast(
        msg:
            'Please enter valid mobile no. and message is not less then 100 words',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.black26,
        textColor: Colors.white,
        fontSize: 12.0,
      );
    }
  }
}
