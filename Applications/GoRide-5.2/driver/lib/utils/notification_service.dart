import 'dart:convert';
import 'dart:developer';

import 'package:driver/model/driver_user_model.dart';
import 'package:driver/model/intercity_order_model.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/model/user_model.dart';
import 'package:driver/services/order_notification_handler.dart';
import 'package:driver/ui/chat_screen/chat_screen.dart';
import 'package:driver/ui/home_screens/order_map_screen.dart';
import 'package:driver/ui/order_intercity_screen/complete_intecity_order_screen.dart';
import 'package:driver/ui/order_screen/complete_order_screen.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/utils/ringtone_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

Future<void> firebaseMessageBackgroundHandle(RemoteMessage message) async {
  log("BackGround Message :: ${message.messageId}");
  if (message.notification != null) {
    log(message.data.toString());
    NotificationService().display(message);
  }
}

class NotificationService {
  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  initInfo() async {
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    var request = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (request.authorizationStatus == AuthorizationStatus.authorized || request.authorizationStatus == AuthorizationStatus.provisional) {
      const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
      var iosInitializationSettings = const DarwinInitializationSettings();
      final InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid, iOS: iosInitializationSettings);
      await flutterLocalNotificationsPlugin.initialize(initializationSettings, onDidReceiveNotificationResponse: (payload) {});
      setupInteractedMessage();
    }
  }

  Future<void> setupInteractedMessage() async {
    // Handle notification that opened the app from terminated state
    RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      log("::::::::::::getInitialMessage (App opened from notification):::::::::::::::::");
      log("📦 Message data: ${initialMessage.data}");
      
      // Stop any ringing
      RingtoneService.stopRinging();
      
      // Handle new order notification
      if (initialMessage.data['type'] == "new_order" ||
          initialMessage.data['type'] == "city_order" ||
          initialMessage.data['type'] == "intercity_order" ||
          initialMessage.data['type'] == "freight_order") {
        // Delay slightly to ensure app is fully initialized
        Future.delayed(const Duration(milliseconds: 500), () {
          log("🎯 App opened from new order notification - showing bottom sheet");
          OrderNotificationHandler().handleNewOrderNotification(
            Get.context!,
            initialMessage.data,
          );
        });
      }
      
      FirebaseMessaging.onBackgroundMessage((message) => firebaseMessageBackgroundHandle(message));
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      log("::::::::::::onMessage (App in Foreground):::::::::::::::::");
      log("Message data: ${message.data}");
      
      // Check if it's a new ride order notification
      // Backend sends type: 'new_order' for new ride requests
      if (message.data['type'] == "new_order" ||
          message.data['type'] == "city_order" || 
          message.data['type'] == "intercity_order" ||
          message.data['type'] == "freight_order") {
        
        log("🔔 New ride order received - playing sound and showing notification");
        log("📦 Order ID: ${message.data['order_id']}");
        
        // Play ringtone to alert driver
        RingtoneService.startRinging();
        
        // Show notification banner (DO NOT auto-show bottom sheet)
        // Driver must tap notification to see order details
        if (message.notification != null) {
          display(message);
        }
        
        // Stop ringtone after 30 seconds (in case driver doesn't interact)
        Future.delayed(const Duration(seconds: 30), () {
          RingtoneService.stopRinging();
        });
      } else {
        // For other notifications, just display without ringing
        if (message.notification != null) {
          display(message);
        }
      }
    });
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
      log("::::::::::::onMessageOpenedApp (User tapped notification):::::::::::::::::");
      log("📦 Message data: ${message.data}");
      
      // Stop any ringing sound
      RingtoneService.stopRinging();
      
      if (message.notification != null) {
        final type = message.data['type'];
        
        // Handle NEW ORDER notification tap - Show bottom sheet
        if (type == "new_order") {
          log("🎯 Driver tapped new order notification - showing bottom sheet");
          await OrderNotificationHandler().handleNewOrderNotification(
            Get.context!,
            message.data,
          );
        }
        // Handle old types for backward compatibility
        else if (type == "city_order" || type == "intercity_order" || type == "freight_order") {
          log("🎯 Driver tapped order notification (old format) - showing bottom sheet");
          await OrderNotificationHandler().handleNewOrderNotification(
            Get.context!,
            message.data,
          );
        }
        // Handle payment complete notification
        else if (type == "city_order_payment_complete") {
          OrderModel? orderModel = await ApiRepository().getOrderById(message.data['orderId']);
          Get.to(const CompleteOrderScreen(), arguments: {
            "orderModel": orderModel,
          });
        } else if (type == "intercity_order_payment_complete") {
          InterCityOrderModel? orderModel = await ApiRepository().getIntercityOrderById(message.data['orderId']);
          Get.to(const CompleteIntercityOrderScreen(), arguments: {
            "orderModel": orderModel,
          });
        }
        // Handle chat notification
        else if (type == "chat") {
          UserModel? customer = await ApiRepository().getCustomer(message.data['customerId']);
          DriverUserModel? driver = await ApiRepository().getCurrentDriver();

          Get.to(ChatScreens(
            driverId: driver!.id,
            customerId: customer!.id,
            customerName: customer.fullName,
            customerProfileImage: customer.profilePic,
            driverName: driver.fullName,
            driverProfileImage: driver.profilePic,
            orderId: message.data['orderId'],
            token: customer.fcmToken,
          ));
        }
      }
    });

    await FirebaseMessaging.instance.subscribeToTopic("goRide_driver");

  }

  static getToken() async {
    String? token = await FirebaseMessaging.instance.getToken();
    return token!;
  }

  void display(RemoteMessage message) async {
    log('Got a message whilst in the foreground!');
    log('Message data: ${message.notification!.body.toString()}');
    try {
      // final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      AndroidNotificationChannel channel = const AndroidNotificationChannel(
        '0',
        'goRide-driver',
        description: 'Show United Cab Notification',
        importance: Importance.max,
      );
      AndroidNotificationDetails notificationDetails =
          AndroidNotificationDetails(channel.id, channel.name, channelDescription: 'your channel Description', importance: Importance.high, priority: Priority.high, ticker: 'ticker');
      const DarwinNotificationDetails darwinNotificationDetails = DarwinNotificationDetails(presentAlert: true, presentBadge: true, presentSound: true);
      NotificationDetails notificationDetailsBoth = NotificationDetails(android: notificationDetails, iOS: darwinNotificationDetails);
      await FlutterLocalNotificationsPlugin().show(
        0,
        message.notification!.title,
        message.notification!.body,
        notificationDetailsBoth,
        payload: jsonEncode(message.data),
      );
    } on Exception catch (e) {
      log(e.toString());
    }
  }
}
