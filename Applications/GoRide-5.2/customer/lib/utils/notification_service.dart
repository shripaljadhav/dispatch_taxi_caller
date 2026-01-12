import 'dart:convert';
import 'dart:developer';

import 'package:customer/model/driver_user_model.dart';
import 'package:customer/model/intercity_order_model.dart';
import 'package:customer/model/order_model.dart';
import 'package:customer/model/user_model.dart';
import 'package:customer/ui/chat_screen/chat_screen.dart';
import 'package:customer/ui/intercityOrders/intercity_payment_order_screen.dart';
import 'package:customer/ui/orders/payment_order_screen.dart';
import 'package:customer/ui/orders/order_screen.dart';
import 'package:customer/services/api_repository.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

Future<void> firebaseMessageBackgroundHandle(RemoteMessage message) async {
  log("BackGround Message :: ${message.messageId}");
  if (message.notification != null) {
    log(message.notification.toString());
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
    RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      FirebaseMessaging.onBackgroundMessage((message) => firebaseMessageBackgroundHandle(message));
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      log("::::::::::::onMessage:::::::::::::::::");
      // if (message.notification != null) {
      //   log(message.notification.toString());
      //   display(message);
      // }
    });
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
      log("📱 [NotificationService] onMessageOpenedApp - User tapped notification");
      log("📦 [NotificationService] Message data: ${message.data}");
      
      if (message.notification != null) {
        log("📦 [NotificationService] Notification: ${message.notification.toString()}");
        final type = message.data['type'] ?? message.data['Type'];
        
        if (type == "chat") {
          log("💬 [NotificationService] Handling chat notification");
          final customer = await ApiRepository().getCurrentUser();
          final driverId = message.data['driverId'] ?? message.data['driver_id'];
          if (driverId != null) {
            final driver = await ApiRepository().getDriver(driverId);
            if (driver != null && customer != null) {
              Get.to(() => ChatScreens(
                driverId: driver.id,
                customerId: customer.id,
                customerName: customer.fullName,
                customerProfileImage: customer.profilePic,
                driverName: driver.fullName,
                driverProfileImage: driver.profilePic,
                orderId: message.data['orderId'] ?? message.data['order_id'],
                token: driver.fcmToken,
              ));
            }
          }
        } else if (type == "driver_arrived" || type == "ride_started") {
          log("🚗 [NotificationService] Handling driver_arrived/ride_started notification - navigating to OrderScreen");
          final orderId = message.data['orderId'] ?? message.data['order_id'];
          // Navigate to appropriate tab based on status
          String? tabId;
          if (type == "driver_arrived") {
            tabId = 'arrived';
          } else if (type == "ride_started") {
            tabId = 'started';
          }
          Get.to(() => OrderScreen(
            initialTabId: tabId,
            orderIdToTrack: orderId?.toString(),
          ));
        } else if (type == "city_order_complete") {
          log("✅ [NotificationService] Handling city_order_complete notification - navigating to OrderScreen");
          final orderId = message.data['orderId'] ?? message.data['order_id'];
          // Navigate to completed tab
          Get.to(() => OrderScreen(
            initialTabId: 'completed',
            orderIdToTrack: orderId?.toString(),
          ));
        } else if (type == "intercity_order_complete") {
          log("✅ [NotificationService] Handling intercity_order_complete notification");
          InterCityOrderModel? orderModel = await ApiRepository().getInterCityOrder(message.data['orderId'] ?? message.data['order_id']);
          if (orderModel != null) {
            Get.to(() => const InterCityPaymentOrderScreen(), arguments: {
              "orderModel": orderModel,
            });
          } else {
            // If order not found, navigate to OrderScreen
            log("⚠️ [NotificationService] Intercity order not found, navigating to OrderScreen");
            Get.to(() => const OrderScreen());
          }
        } else {
          // For any other notification type related to orders, navigate to OrderScreen
          log("📋 [NotificationService] Unknown notification type: $type, navigating to OrderScreen");
          final orderId = message.data['orderId'] ?? message.data['order_id'];
          Get.to(() => OrderScreen(
            orderIdToTrack: orderId?.toString(),
          ));
        }
      }
    });
    await FirebaseMessaging.instance.subscribeToTopic("goRide_customer");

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
        'goRide-customer',
        description: 'Show QuickLAI Notification',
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
