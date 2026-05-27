import 'dart:convert';
import 'dart:math';

import 'package:driver/OrderMap/UI/delivery_successful.dart';
import 'package:driver/Themes/colors.dart';
import 'package:driver/baseurl/baseurl.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:progress_dialog_null_safe/progress_dialog_null_safe.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:signature/signature.dart';

class SignatureView extends StatefulWidget {
  final dynamic cartId;
  final dynamic vendorName;
  final dynamic vendorAddress;
  final dynamic userName;
  final dynamic userAddress;
  final dynamic userphone;
  final dynamic vendorlat;
  final dynamic vendorlng;
  final dynamic dlat;
  final dynamic dlng;
  final dynamic remprice;
  final dynamic totalPrice;
  final dynamic paymentstatus;
  final dynamic paymentMethod;
  final dynamic uiType;

  const SignatureView({
    super.key,
    this.cartId,
    this.vendorName,
    this.vendorAddress,
    this.userName,
    this.userAddress,
    this.userphone,
    this.vendorlat,
    this.vendorlng,
    this.dlat,
    this.dlng,
    this.remprice,
    this.totalPrice,
    this.paymentstatus,
    this.paymentMethod,
    this.uiType,
  });

  @override
  SignatureViewState createState() => SignatureViewState();
}

class SignatureViewState extends State<SignatureView> {
  final SignatureController _controller = SignatureController(
    penStrokeWidth: 5,
    penColor: Colors.red,
    exportBackgroundColor: kWhiteColor,
  );
  dynamic currencyd = '';
  final TextEditingController _cashController = TextEditingController();
  dynamic cart_id = '';
  dynamic vendorName = '';
  dynamic vendorAddress = '';
  dynamic vendorDistance = '';
  dynamic userName = '';
  dynamic userAddress = '';
  dynamic userphone;
  dynamic vendorlat;
  dynamic vendorlng;
  dynamic dlat;
  dynamic dlng;
  dynamic remprice;
  dynamic total_price;
  dynamic paymentstatus;
  dynamic paymentMethod;
  dynamic distance;
  dynamic ui_type;

  bool showOtpField = false;
  bool isSendingOtp = false;

  @override
  void initState() {
    cart_id = widget.cartId;
    vendorName = widget.vendorName;
    vendorAddress = widget.vendorAddress;
    userName = widget.userName;
    userAddress = widget.userAddress;
    userphone = widget.userphone;
    vendorlat = widget.vendorlat;
    vendorlng = widget.vendorlng;
    dlat = widget.dlat;
    dlng = widget.dlng;
    remprice = widget.remprice;
    total_price = widget.totalPrice;
    paymentstatus = widget.paymentstatus;
    paymentMethod = widget.paymentMethod;
    ui_type = widget.uiType;
    getCurrency();
    super.initState();
    _controller.addListener(() => print("Value changed"));
  }

  getCurrency() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      currencyd = prefs.getString('curency');
    });
  }

  double calculateDistance(lat1, lon1, lat2, lon2) {
    var p = 0.017453292519943295;
    var c = cos;
    var a =
        0.5 -
        c((lat2 - lat1) * p) / 2 +
        c(lat1 * p) * c(lat2 * p) * (1 - c((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a));
  }

  @override
  void dispose() {
    super.dispose();
    _cashController.dispose();
  }

  Future<void> sendDeliveryOtp() async {
    setState(() {
      isSendingOtp = true;
    });

    try {
      var request = http.MultipartRequest('POST', Uri.parse(delivery_otp));

      request.fields['cart_id'] = cart_id;

      var response = await request.send();

      final res = await http.Response.fromStream(response);

      print(res.body);

      final data = jsonDecode(res.body);

      if (data['status'].toString() == "1") {
        setState(() {
          showOtpField = true;
        });

        Fluttertoast.showToast(
          msg: data['message'] ?? "OTP Sent Successfully",
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
      } else {
        Fluttertoast.showToast(
          msg: data['message'] ?? "Failed",
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      print(e);

      Fluttertoast.showToast(
        msg: "Something went wrong",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }

    setState(() {
      isSendingOtp = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ProgressDialog pr = ProgressDialog(
      context,
      type: ProgressDialogType.normal,
      isDismissible: false,
      showLogs: true,
    );
    pr.style(
      message: 'Loading please wait...',
      borderRadius: 10.0,
      backgroundColor: Colors.white,
      progressWidget: CircularProgressIndicator(),
      elevation: 10.0,
      insetAnimCurve: Curves.easeInOut,
      progress: 0.0,
      maxProgress: 100.0,
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      progressTextStyle: TextStyle(
        color: Colors.black,
        fontSize: 13.0,
        fontWeight: FontWeight.w400,
      ),
      messageTextStyle: TextStyle(
        color: Colors.black,
        fontSize: 19.0,
        fontWeight: FontWeight.w600,
      ),
    );

    return Scaffold(
      backgroundColor: kCardBackgroundColor,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.0),
        child: Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: AppBar(
            automaticallyImplyLeading: true,
            backgroundColor: kWhiteColor,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order - #${cart_id}',
                  // 'Order',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Order Amount - ${currencyd} ${remprice}',
                  // 'Order',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w300,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              Padding(
                padding: EdgeInsets.only(right: 10, top: 10, bottom: 10),
                child: ElevatedButton(
                  onPressed: () {
                    setState(() => _controller.clear());
                  },
                  child: Text(
                    'Clear View',
                    style: TextStyle(
                      color: kWhiteColor,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(backgroundColor: kMainColor),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned(
            top: 10.0,
            left: 10.0,
            right: 10.0,
            bottom: 10.0,
            child: Signature(
              controller: _controller,
              width: MediaQuery.of(context).size.width - 20,
              height: MediaQuery.of(context).size.height - 70,
              backgroundColor: kWhiteColor,
            ),
          ),
          Positioned(
            top: 10.0,
            width: MediaQuery.of(context).size.width,
            height: 130,
            child: Visibility(
              visible: (paymentMethod == "POD" || paymentMethod == "pod")
                  ? true
                  : false,
              child: Column(
                children: [
                  /// SEND OTP BUTTON
                  InkWell(
                    onTap: isSendingOtp ? null : sendDeliveryOtp,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 50),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: kButtonColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: isSendingOtp
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Send Delivery OTP',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  if (showOtpField)
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 50),
                      child: TextFormField(
                        controller: _cashController,
                        keyboardType: TextInputType.phone,
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          hintText: 'Enter Customer otp',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.zero),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: Text("Signature here", style: TextStyle(color: Colors.grey)),
          ),

          Positioned(
            bottom: 10.0,
            width: MediaQuery.of(context).size.width,
            child: Align(
              alignment: Alignment.center,
              child: GestureDetector(
                onTap: () {
                  if (paymentMethod == "POD") {
                    hitSevice(cart_id, _cashController.text, pr, context);
                  } else {
                    hitSevice(cart_id, _cashController.text, pr, context);
                  }
                },
                behavior: HitTestBehavior.opaque,
                child: Card(
                  elevation: 5,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.0),
                  ),
                  child: Container(
                    width: MediaQuery.of(context).size.width - 100,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: kMainColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Mark as Delivered',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: kWhiteColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> hitSevice(cartID, cashAmt, ProgressDialog pr, BuildContext context) async {
    try {
      final pref = await SharedPreferences.getInstance();
      final dBoyId = pref.getInt('delivery_boy_id');

      if (_controller == null || _controller.isEmpty) {
        Fluttertoast.showToast(
          msg: 'Please try again!',
          backgroundColor: Colors.black26,
          textColor: Colors.white,
        );
        return;
      }

      if (paymentMethod == "POD" && cashAmt.toString().trim().isEmpty) {
        Fluttertoast.showToast(
          msg: 'Please fill the amount you have received from customer.',
          backgroundColor: Colors.black26,
          textColor: Colors.white,
        );
        return;
      }

      pr.show();

      final data = await _controller.toPngBytes();
      final imageS = base64Encode(data!);

      final response = await http.post(
        Uri.parse(delivery_completed),
        body: {
          'cart_id': cartID.toString(),
          'user_signature': imageS,
          'cash_amount': paymentMethod == "POD" ? cashAmt.toString() : '0',
          'delivery_boy_id': dBoyId.toString(),
        },
      );

      if (pr.isShowing()) {
        await pr.hide();
      }

      debugPrint("STATUS CODE ==> ${response.statusCode}");
      debugPrint("RESPONSE ==> ${response.body}");

      final jsonData = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonData['status'].toString() == "1") {
        if (!context.mounted) return;

        await Future.delayed(const Duration(milliseconds: 250));

        if (!context.mounted) return;

        Navigator.of(context, rootNavigator: true).pushReplacement(
          MaterialPageRoute(
            builder: (_) => DeliverySuccessful(
              cartId: cartID,
              vendorName: vendorName,
              vendorAddress: vendorAddress,
              vendorlat: vendorlat,
              vendorlng: vendorlng,
              dlat: dlat,
              dlng: dlng,
              userName: userName,
              userAddress: userAddress,
              userphone: userphone,
              remprice: remprice,
              paymentstatus: paymentstatus,
              paymentMethod: paymentMethod,
            ),
          ),
        );
      } else {
        if (!context.mounted) return;

        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withOpacity(0.18),
                    blurRadius: 25,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Top Icon
                  Container(
                    height: 90,
                    width: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          Colors.red.shade400,
                          Colors.red.shade700,
                        ],
                      ),
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 50,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Title
                  const Text(
                    "Invalid OTP",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Message
                  Text(
                    jsonData['message']?.toString() ??
                        "Invalid OTP, please try again.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey.shade700,
                      height: 1.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: const Color(0xffd32f2f),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        "TRY AGAIN",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }
    } catch (e) {
      if (pr.isShowing()) {
        await pr.hide();
      }

      debugPrint("hitSevice error ==> $e");

      Fluttertoast.showToast(
        msg: "Something went wrong!",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }
  // void hitSeviced(cartID, cashAmt, ProgressDialog pr, context) async {
  //   SharedPreferences pref = await SharedPreferences.getInstance();
  //   var dBoyId = pref.getInt('delivery_boy_id');
  //   if (_controller != null && _controller.isNotEmpty) {
  //     pr.show();
  //     var data = await _controller.toPngBytes();
  //     dynamic imageS = base64Encode(data!);
  //     var delivery_out = resturant_delivery_completed;
  //     var client = http.Client();
  //     if (paymentMethod != "COD") {
  //       client.post(Uri.parse(delivery_out), body: {
  //         'cart_id': '${cartID}',
  //         'user_signature': '${imageS}',
  //         'cash_amount': '0',
  //         'delivery_boy_id': '${dBoyId}',
  //       }).then((value) {
  //         pr.hide();
  //         print('${value.body}');
  //         if (value.statusCode == 200) {
  //               arguments: {
  //                 "cart_id": cart_id,
  //                 "vendorName": vendorName,
  //                 "vendorAddress": vendorAddress,
  //                 "vendorlat": vendorlat,
  //                 "vendorlng": vendorlng,
  //                 "dlat": dlat,
  //                 "dlng": dlng,
  //                 "userName": userName,
  //                 "userAddress": userAddress,
  //                 "userphone": userphone,
  //                 "remprice": remprice,
  //                 "paymentstatus": paymentstatus,
  //                 "paymentMethod": paymentMethod
  //               });
  //         }
  //       }).catchError((e) {
  //         pr.hide();
  //         print(e);
  //       });
  //     } else {
  //       if (cashAmt.toString() == '') {
  //         pr.hide();
  //         Fluttertoast.showToast(
  //             msg: 'Please fill the amount you have received from customer.',
  //             toastLength: Toast.LENGTH_SHORT,
  //             gravity: ToastGravity.BOTTOM,
  //             timeInSecForIosWeb: 1,
  //             backgroundColor: Colors.black26,
  //             textColor: Colors.white,
  //             fontSize: 14.0
  //         );
  //       } else {
  //         client.post(Uri.parse(delivery_out), body: {
  //           'cart_id': '${cartID}',
  //           'user_signature': '${imageS}',
  //           'cash_amount': '${cashAmt}',
  //           'delivery_boy_id': '${dBoyId}',
  //         }).then((value) {
  //           pr.hide();
  //           print('d ${value.body}');
  //           if (value.statusCode == 200) {
  //                 arguments: {
  //                   "cart_id": cart_id,
  //                   "vendorName": vendorName,
  //                   "vendorAddress": vendorAddress,
  //                   "vendorlat": vendorlat,
  //                   "vendorlng": vendorlng,
  //                   "dlat": dlat,
  //                   "dlng": dlng,
  //                   "userName": userName,
  //                   "userAddress": userAddress,
  //                   "userphone": userphone,
  //                   "remprice": remprice,
  //                   "paymentstatus": paymentstatus,
  //                   "paymentMethod": paymentMethod
  //                 });
  //           }
  //         }).catchError((e) {
  //           pr.hide();
  //           print(e);
  //         });
  //       }
  //     }
  //   } else {
  //     pr.hide();
  //     Fluttertoast.showToast(
  //         msg: 'Please tryagain!.',
  //         toastLength: Toast.LENGTH_SHORT,
  //         gravity: ToastGravity.BOTTOM,
  //         timeInSecForIosWeb: 1,
  //         backgroundColor: Colors.black26,
  //         textColor: Colors.white,
  //         fontSize: 14.0
  //     );
  //   }
  // }
  //
  // void hitSevicep(cartID, cashAmt, ProgressDialog pr, context) async {
  //   SharedPreferences pref = await SharedPreferences.getInstance();
  //   var dBoyId = pref.getInt('delivery_boy_id');
  //   if (_controller != null && _controller.isNotEmpty) {
  //     pr.show();
  //     var data = await _controller.toPngBytes();
  //     dynamic imageS = base64Encode(data!);
  //     var delivery_out = parcel_delivery_completed;
  //     var client = http.Client();
  //     if (paymentMethod != "COD") {
  //       client.post(Uri.parse(delivery_out), body: {
  //         'cart_id': '${cartID}',
  //         'user_signature': '${imageS}',
  //         'cash_amount': '0',
  //         'delivery_boy_id': '${dBoyId}',
  //       }).then((value) {
  //         pr.hide();
  //         if (value.statusCode == 200) {
  //               arguments: {
  //                 "cart_id": cart_id,
  //                 "vendorName": vendorName,
  //                 "vendorAddress": vendorAddress,
  //                 "vendorlat": vendorlat,
  //                 "vendorlng": vendorlng,
  //                 "dlat": dlat,
  //                 "dlng": dlng,
  //                 "userName": userName,
  //                 "userAddress": userAddress,
  //                 "userphone": userphone,
  //                 "remprice": remprice,
  //                 "paymentstatus": paymentstatus,
  //                 "paymentMethod": paymentMethod
  //               });
  //         }
  //       }).catchError((e) {
  //         pr.hide();
  //         print(e);
  //       });
  //     } else {
  //       if (cashAmt.toString() == '') {
  //         pr.hide();
  //         Fluttertoast.showToast(
  //             msg: 'Please fill the amount you have received from customer.',
  //             toastLength: Toast.LENGTH_SHORT,
  //             gravity: ToastGravity.BOTTOM,
  //             timeInSecForIosWeb: 1,
  //             backgroundColor: Colors.black26,
  //             textColor: Colors.white,
  //             fontSize: 14.0
  //         );
  //       } else {
  //         client.post(Uri.parse(delivery_out), body: {
  //           'cart_id': '${cartID}',
  //           'user_signature': '${imageS}',
  //           'cash_amount': '${cashAmt}',
  //           'delivery_boy_id': '${dBoyId}',
  //         }).then((value) {
  //           pr.hide();
  //           print('d ${value.body}');
  //           if (value.statusCode == 200) {
  //                 arguments: {
  //                   "cart_id": cart_id,
  //                   "vendorName": vendorName,
  //                   "vendorAddress": vendorAddress,
  //                   "vendorlat": vendorlat,
  //                   "vendorlng": vendorlng,
  //                   "dlat": dlat,
  //                   "dlng": dlng,
  //                   "userName": userName,
  //                   "userAddress": userAddress,
  //                   "userphone": userphone,
  //                   "remprice": remprice,
  //                   "paymentstatus": paymentstatus,
  //                   "paymentMethod": paymentMethod
  //                 });
  //           }
  //         }).catchError((e) {
  //           pr.hide();
  //           print(e);
  //         });
  //       }
  //     }
  //   } else {
  //     pr.hide();
  //     Fluttertoast.showToast(
  //         msg: 'Please tryagain!.',
  //         toastLength: Toast.LENGTH_SHORT,
  //         gravity: ToastGravity.BOTTOM,
  //         timeInSecForIosWeb: 1,
  //         backgroundColor: Colors.black26,
  //         textColor: Colors.white,
  //         fontSize: 14.0
  //     );
  //   }
  // }
  //
  // void hitSeviceph(cartID, cashAmt, ProgressDialog pr, context) async {
  //   SharedPreferences pref = await SharedPreferences.getInstance();
  //   var dBoyId = pref.getInt('delivery_boy_id');
  //   if (_controller != null && _controller.isNotEmpty) {
  //     pr.show();
  //     var data = await _controller.toPngBytes();
  //     dynamic imageS = base64Encode(data!);
  //     var delivery_out = pharmacy_delivery_completed;
  //     var client = http.Client();
  //     if (paymentMethod != "COD") {
  //       client.post(Uri.parse(delivery_out), body: {
  //         'cart_id': '${cartID}',
  //         'user_signature': '${imageS}',
  //         'cash_amount': '0',
  //         'delivery_boy_id': '${dBoyId}',
  //       }).then((value) {
  //         pr.hide();
  //         print('${value.body}');
  //         if (value.statusCode == 200) {
  //               arguments: {
  //                 "cart_id": cart_id,
  //                 "vendorName": vendorName,
  //                 "vendorAddress": vendorAddress,
  //                 "vendorlat": vendorlat,
  //                 "vendorlng": vendorlng,
  //                 "dlat": dlat,
  //                 "dlng": dlng,
  //                 "userName": userName,
  //                 "userAddress": userAddress,
  //                 "userphone": userphone,
  //                 "remprice": remprice,
  //                 "paymentstatus": paymentstatus,
  //                 "paymentMethod": paymentMethod
  //               });
  //         }
  //       }).catchError((e) {
  //         pr.hide();
  //         print(e);
  //       });
  //     } else {
  //       if (cashAmt.toString() == '') {
  //         pr.hide();
  //         Fluttertoast.showToast(
  //             msg: 'Please fill the amount you have received from customer.',
  //             toastLength: Toast.LENGTH_SHORT,
  //             gravity: ToastGravity.BOTTOM,
  //             timeInSecForIosWeb: 1,
  //             backgroundColor: Colors.black26,
  //             textColor: Colors.white,
  //             fontSize: 14.0
  //         );
  //       } else {
  //         client.post(Uri.parse(delivery_out), body: {
  //           'cart_id': '${cartID}',
  //           'user_signature': '${imageS}',
  //           'cash_amount': '${cashAmt}',
  //           'delivery_boy_id': '${dBoyId}',
  //         }).then((value) {
  //           pr.hide();
  //           if (value.statusCode == 200) {
  //                 arguments: {
  //                   "cart_id": cart_id,
  //                   "vendorName": vendorName,
  //                   "vendorAddress": vendorAddress,
  //                   "vendorlat": vendorlat,
  //                   "vendorlng": vendorlng,
  //                   "dlat": dlat,
  //                   "dlng": dlng,
  //                   "userName": userName,
  //                   "userAddress": userAddress,
  //                   "userphone": userphone,
  //                   "remprice": remprice,
  //                   "paymentstatus": paymentstatus,
  //                   "paymentMethod": paymentMethod
  //                 });
  //           }
  //         }).catchError((e) {
  //           pr.hide();
  //           print(e);
  //         });
  //       }
  //     }
  //   } else {
  //     pr.hide();
  //     Fluttertoast.showToast(
  //         msg: 'Please try again!.',
  //         toastLength: Toast.LENGTH_SHORT,
  //         gravity: ToastGravity.BOTTOM,
  //         timeInSecForIosWeb: 1,
  //         backgroundColor: Colors.black26,
  //         textColor: Colors.white,
  //         fontSize: 14.0
  //     );
  //   }
  // }
}
