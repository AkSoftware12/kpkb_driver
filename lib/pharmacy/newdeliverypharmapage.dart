import 'dart:convert';
import 'dart:math';

import 'package:driver/pharmacy/acceptpharmapage.dart';
import 'package:driver/Components/bottom_bar.dart';
import 'package:driver/Themes/colors.dart';
import 'package:driver/Themes/style.dart';
import 'package:driver/baseurl/baseurl.dart';
import 'package:driver/beanmodel/todayrestorder.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:progress_dialog_null_safe/progress_dialog_null_safe.dart';

class NewDeliveryPharmaPage extends StatelessWidget {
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
  final dynamic userlat;
  final dynamic userlng;
  final dynamic remprice;
  final dynamic paymentstatus;
  final dynamic paymentMethod;
  final dynamic itemDetails;
  final dynamic addons;

  const NewDeliveryPharmaPage({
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
    this.userlat,
    this.userlng,
    this.remprice,
    this.paymentstatus,
    this.paymentMethod,
    this.itemDetails,
    this.addons,
  });

  @override
  Widget build(BuildContext context) {
    return NewDeliveryPharmaBody(
      cartId: cartId,
      vendorName: vendorName,
      vendorAddress: vendorAddress,
      userName: userName,
      userAddress: userAddress,
      userphone: userphone,
      vendorlat: vendorlat,
      vendorlng: vendorlng,
      dlat: dlat,
      dlng: dlng,
      userlat: userlat,
      userlng: userlng,
      remprice: remprice,
      paymentstatus: paymentstatus,
      paymentMethod: paymentMethod,
      itemDetails: itemDetails,
      addons: addons,
    );
  }
}

class NewDeliveryPharmaBody extends StatefulWidget {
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
  final dynamic userlat;
  final dynamic userlng;
  final dynamic remprice;
  final dynamic paymentstatus;
  final dynamic paymentMethod;
  final dynamic itemDetails;
  final dynamic addons;

  const NewDeliveryPharmaBody({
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
    this.userlat,
    this.userlng,
    this.remprice,
    this.paymentstatus,
    this.paymentMethod,
    this.itemDetails,
    this.addons,
  });

  @override
  _NewDeliveryPharmaBodyState createState() => _NewDeliveryPharmaBodyState();
}

class _NewDeliveryPharmaBodyState extends State<NewDeliveryPharmaBody> {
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
  dynamic userlat;
  dynamic userlng;
  dynamic remprice;
  dynamic paymentstatus;
  dynamic paymentMethod;
  List<TodayRestaurantOrderDetails>? orderDeatisSub;
  List<AddonList>? addons;
  dynamic distance;

  @override
  void initState() {
    super.initState();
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
    setState(() {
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
      userlat = widget.userlat;
      userlng = widget.userlng;
      remprice = widget.remprice;
      paymentstatus = widget.paymentstatus;
      paymentMethod = widget.paymentMethod;
      orderDeatisSub = widget.itemDetails;
      addons = widget.addons;
      // distance = calculateDistance(
      //         double.parse(vendorlat), double.parse(vendorlng), dlat, dlng)
      //     .toStringAsFixed(2);
    });

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.0),
        child: Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: AppBar(
            automaticallyImplyLeading: true,
            title: Text(
              'New Order - #${cart_id}',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: Image.asset(
              'images/map.png',
              fit: BoxFit.fitWidth,
              width: MediaQuery.of(context).size.width,
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(left: 16.3),
                      child: Image.asset(
                        'images/vegetables_fruitsact.png',
                        height: 42.3,
                        width: 33.7,
                      ),
                    ),
                    Expanded(
                      child: ListTile(
                        title: Text(
                          '${vendorName}',
                          style: orderMapAppBarTextStyle.copyWith(
                            letterSpacing: 0.07,
                          ),
                        ),
                        subtitle: Row(
                          children: <Widget>[
                            Text(
                              '${distance} km',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    fontSize: 11.7,
                                    letterSpacing: 0.06,
                                    color: kMainColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            Text(
                              '(20 min)',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    fontSize: 11.7,
                                    letterSpacing: 0.06,
                                    color: Color(0xffc1c1c1),
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Divider(color: kCardBackgroundColor, thickness: 1.0),
                Row(
                  children: <Widget>[
                    Padding(
                      padding: EdgeInsets.only(
                        left: 36.0,
                        bottom: 6.0,
                        top: 6.0,
                        right: 20.0,
                      ),
                      child: ImageIcon(
                        AssetImage('images/custom/ic_pickup_pointact.png'),
                        size: 13.3,
                        color: kMainColor,
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '${vendorName}',
                          style: orderMapAppBarTextStyle.copyWith(
                            fontSize: 10.0,
                            letterSpacing: 0.05,
                          ),
                        ),
                        SizedBox(height: 5.0),
                        Text(
                          '${vendorAddress}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(fontSize: 10.0, letterSpacing: 0.05),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 5.0),
                Row(
                  children: <Widget>[
                    Padding(
                      padding: EdgeInsets.only(
                        left: 36.0,
                        bottom: 12.0,
                        top: 12.0,
                        right: 20.0,
                      ),
                      child: ImageIcon(
                        AssetImage('images/custom/ic_droppointact.png'),
                        size: 13.3,
                        color: kMainColor,
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '${userName}',
                          style: orderMapAppBarTextStyle.copyWith(
                            fontSize: 10.0,
                            letterSpacing: 0.05,
                          ),
                        ),
                        SizedBox(height: 5.0),
                        Text(
                          '${userAddress}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(fontSize: 10.0, letterSpacing: 0.05),
                        ),
                      ],
                    ),
                  ],
                ),
                BottomBar(
                  text: "Accept Delivery",
                  onTap: () {
                    pr.show();
                    hitServiceRest(cart_id, pr, context);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void hitServiceRest(cartid, ProgressDialog pr, context) async {
    var url = pharmacy_delivery_accepted_by_dboy;
    var client = http.Client();
    client
        .post(Uri.parse(url), body: {'cart_id': '${cartid}'})
        .then((value) {
          if (value.statusCode == 200) {
            var jsonData = jsonDecode(value.body);
            if (jsonData['status'] == "1") {
              pr.hide();
              Fluttertoast.showToast(
                msg: 'Order Accepted',
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
                timeInSecForIosWeb: 1,
                backgroundColor: Colors.black26,
                textColor: Colors.white,
                fontSize: 14.0,
              );
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => AcceptedPagePharma(
                    cartId: cart_id,
                    vendorName: vendorName,
                    vendorAddress: vendorAddress,
                    vendorlat: vendorlat,
                    vendorlng: vendorlng,
                    dlat: dlat,
                    dlng: dlng,
                    userlat: userlat,
                    userlng: userlng,
                    userName: userName,
                    userAddress: userAddress,
                    userphone: userphone,
                    itemDetails: orderDeatisSub,
                    remprice: remprice,
                    paymentstatus: paymentstatus,
                    paymentMethod: paymentMethod,
                    addons: addons,
                  ),
                ),
              );
            } else {
              pr.hide();
              Fluttertoast.showToast(
                msg: 'Order Not Accepted',
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
                timeInSecForIosWeb: 1,
                backgroundColor: Colors.black26,
                textColor: Colors.white,
                fontSize: 14.0,
              );
            }
          }
        })
        .catchError((e) {
          pr.hide();
          print(e);
        });
  }
}
