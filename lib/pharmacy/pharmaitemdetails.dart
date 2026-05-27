import 'package:driver/Themes/colors.dart';
import 'package:driver/beanmodel/todayrestorder.dart';
import 'package:flutter/material.dart';

class OrderInfoDetailsPharma extends StatefulWidget {
  final List<TodayRestaurantOrderDetails>? itemDetails;
  final dynamic remprice;
  final dynamic paymentMethod;
  final dynamic paymentstatus;
  final dynamic currency;
  final List<AddonList>? addons;

  const OrderInfoDetailsPharma({
    super.key,
    required this.itemDetails,
    this.remprice,
    this.paymentMethod,
    this.paymentstatus,
    this.currency,
    this.addons,
  });

  @override
  _OrderInfoPharmaState createState() => _OrderInfoPharmaState();
}

class _OrderInfoPharmaState extends State<OrderInfoDetailsPharma> {
  List<TodayRestaurantOrderDetails>? orderDeatisSub;
  dynamic remprice;
  dynamic paymentMethod;
  dynamic paymentstatus;
  dynamic currency;
  List<AddonList>? addons;

  @override
  void initState() {
    super.initState();
    remprice = widget.remprice;
    paymentstatus = widget.paymentstatus;
    currency = widget.currency;
    paymentMethod = widget.paymentMethod;
    orderDeatisSub = widget.itemDetails;
    addons = widget.addons;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        title: Text(
          'Product Detail\'s',
          style: TextStyle(color: kMainTextColor),
        ),
      ),
      body: Container(
        padding: EdgeInsets.only(left: 4.0),
        color: kCardBackgroundColor,
        height: MediaQuery.of(context).size.height,
        child: Column(
          // mainAxisSize: MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.start,
          // mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Padding(
              padding: EdgeInsets.only(left: 10.0, top: 10, bottom: 10.0),
              child: Text('Products'),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListView.builder(
                    itemCount: orderDeatisSub?.length,
                    shrinkWrap: true,
                    primary: false,
                    itemBuilder: (BuildContext context, int index) {
                      return Container(
                        color: Colors.white,
                        child: ListTile(
                          title: Text(
                            orderDeatisSub?[index].product_name,
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 15.0,
                                ),
                          ),
                          subtitle: Text(
                            '${orderDeatisSub?[index].quantity}${orderDeatisSub?[index].unit} x ${orderDeatisSub?[index].qty}',
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(fontSize: 13.3),
                          ),
                          trailing: Text(
                            '${currency} ${orderDeatisSub?[index].price}',
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(fontSize: 13.3),
                          ),
                        ),
                      );
                    },
                  ),
                  Visibility(
                    visible: (addons != null && addons!.length > 0)
                        ? true
                        : false,
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: 10.0,
                        top: 10,
                        bottom: 10.0,
                      ),
                      child: Text('Addons'),
                    ),
                  ),
                  Visibility(
                    visible: (addons != null && addons!.length > 0)
                        ? true
                        : false,
                    child: ListView.builder(
                      itemCount: addons!.length,
                      shrinkWrap: true,
                      primary: false,
                      itemBuilder: (BuildContext context, int index) {
                        return Container(
                          color: Colors.white,
                          child: ListTile(
                            title: Text(
                              '${addons?[index].product_name}',
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 15.0,
                                  ),
                            ),
                            subtitle: Text(
                              '${addons?[index].addon_name}',
                              style: Theme.of(
                                context,
                              ).textTheme.bodySmall?.copyWith(fontSize: 13.3),
                            ),
                            trailing: Text(
                              '${currency} ${addons?[index].addon_price}',
                              style: Theme.of(
                                context,
                              ).textTheme.bodySmall?.copyWith(fontSize: 13.3),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: 50.0,
                color: kMainColor,
                padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      (paymentMethod == "COD")
                          ? 'Cash on Delivery'
                          : 'Payment Status',
                      style: Theme.of(
                        context,
                      ).textTheme.headlineMedium?.copyWith(color: kWhiteColor),
                    ),
                    Text(
                      (paymentMethod == "COD")
                          ? '${currency} ${remprice}'
                          : '${paymentstatus}',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: kWhiteColor),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
