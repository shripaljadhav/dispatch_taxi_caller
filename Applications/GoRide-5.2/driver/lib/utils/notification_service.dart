import 'dart:convert';
import 'dart:developer';

import 'package:driver/constant/constant.dart';
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/utils/profile_image_helper.dart';
import 'package:driver/model/intercity_order_model.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/model/user_model.dart';
import 'package:driver/services/order_notification_handler.dart';
import 'package:driver/ui/chat_screen/chat_screen.dart';
import 'package:driver/ui/order_intercity_screen/complete_intecity_order_screen.dart';
import 'package:driver/ui/order_screen/complete_order_screen.dart';
import 'package:driver/ui/order_screen/order_screen.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/services/api_service.dart';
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

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      log("::::::::::::onMessage (App in Foreground):::::::::::::::::");
      log("Message data: ${message.data}");
      
      final type = message.data['type'];
      
      // Check if it's a new ride order notification
      // Backend sends type: 'new_order' for new ride requests
      if (type == "new_order" ||
          type == "city_order" || 
          type == "intercity_order" ||
          type == "freight_order") {
        
        log("🔔 New ride order received - playing sound and showing bottom sheet");
        log("📦 Order ID: ${message.data['order_id']}");
        
        // Play ringtone to alert driver (continuous, like Uber)
        // The ringtone will be managed by the bottom sheet once it appears
        RingtoneService.startRinging();
        
        // Show notification banner
        if (message.notification != null) {
          display(message);
        }
        
        // Auto-show bottom sheet when notification arrives in foreground
        // Delay slightly to ensure app context is ready
        Future.delayed(const Duration(milliseconds: 800), () async {
          try {
            // Try to get context from GetX
            final context = Get.context;
            if (context != null && context.mounted) {
              log("🎯 Auto-showing bottom sheet for new order notification");
              await OrderNotificationHandler().handleNewOrderNotification(
                context,
                message.data,
              );
              // Bottom sheet will manage the ringtone now
            } else {
              log("⚠️  Context not available, will show when driver taps notification");
              // If bottom sheet doesn't show, stop ringtone after 30 seconds
              Future.delayed(const Duration(seconds: 30), () {
                RingtoneService.stopRinging();
              });
            }
          } catch (e) {
            log("❌ Error showing bottom sheet: $e");
            // If error, stop ringtone after 30 seconds
            Future.delayed(const Duration(seconds: 30), () {
              RingtoneService.stopRinging();
            });
          }
        });
      } 
      // Handle cash payment request notification
      else if (type == "cash_payment_request") {
        log("💰 [Notification] Cash payment request received (foreground)");
        // Show local notification
        if (message.notification != null) {
          display(message);
        }
      }
      else {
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
          OrderModel? orderModel = await ApiRepository().getOrderById((message.data['orderId'] ?? message.data['order_id']).toString());
          Get.to(const CompleteOrderScreen(), arguments: {
            "orderModel": orderModel,
          });
        } else if (type == "intercity_order_payment_complete") {
          InterCityOrderModel? orderModel = await ApiRepository().getIntercityOrderById(message.data['orderId']);
          Get.to(const CompleteIntercityOrderScreen(), arguments: {
            "orderModel": orderModel,
          });
        }
        // Handle cash payment request notification
        else if (type == "cash_payment_request") {
          log("💰 [Notification] Cash payment request received");
          
          // Check if user is authenticated before navigating
          final isLoggedIn = await ApiService.instance.isLoggedIn();
          if (!isLoggedIn) {
            log("⚠️ [Notification] User not authenticated, cannot navigate to order screen");
            // Optionally show a message or redirect to login
            return;
          }
          
          final orderId = message.data['orderId'] ?? message.data['order_id'];
          if (orderId != null) {
            try {
              OrderModel? orderModel = await ApiRepository().getOrderById(orderId.toString());
              if (orderModel != null) {
                // Navigate to CompleteOrderScreen to show payment confirmation button
                Get.to(() => const CompleteOrderScreen(), arguments: {
                  "orderModel": orderModel,
                });
              }
            } catch (e) {
              log("❌ [Notification] Error fetching order: $e");
            }
          }
        }
        // Handle chat notification
        else if (type == "chat") {
          // Support both snake_case and camelCase for orderId
          final orderId = message.data['orderId'] ?? message.data['order_id'];
          final customerId = message.data['customerId'] ?? message.data['customer_id'];
          final senderId = message.data['senderId'] ?? message.data['sender_id'];
          final senderType = message.data['senderType'] ?? message.data['sender_type'];
          
          log("💬 [Notification] Opening chat screen - orderId: $orderId, customerId: $customerId, senderId: $senderId, senderType: $senderType");
          
          // If customerId is not in notification, try to get it from the order
          UserModel? customer;
          if (customerId != null) {
            customer = await ApiRepository().getCustomer(customerId);
          } else if (orderId != null) {
            // Try to get customer from order
            try {
              final order = await ApiRepository().getOrderById(orderId.toString());
              if (order != null && order.userId != null) {
                customer = await ApiRepository().getCustomer(order.userId!);
              }
            } catch (e) {
              log("❌ [Notification] Error getting customer from order: $e");
            }
          }
          
          DriverUserModel? driver = await ApiRepository().getCurrentDriver();

          if (orderId != null && customer != null && driver != null) {
            log("✅ [Notification] Navigating to chat screen");
            // customer and driver are guaranteed non-null here due to the if condition
            final nonNullCustomer = customer!;
            final nonNullDriver = driver!;
            Get.to(() => ChatScreens(
              driverId: nonNullDriver.id,
              customerId: nonNullCustomer.id,
              customerName: nonNullCustomer.fullName,
              customerProfileImage: ProfileImageHelper.normalize(nonNullCustomer.profilePic ?? ''),
              driverName: nonNullDriver.fullName,
              driverProfileImage: ProfileImageHelper.normalize(nonNullDriver.profilePic ?? ''),
              orderId: orderId.toString(),
              token: nonNullCustomer.fcmToken,
            ));
          } else {
            log("❌ [Notification] Missing data for chat - orderId: $orderId, customer: ${customer != null}, driver: ${driver != null}");
          }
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
        enableVibration: true,
        playSound: true,
      );
      
      // For new ride requests, use full-screen intent to bring app to foreground
      final bool isNewRideRequest = message.data['type'] == 'new_order' ||
                                     message.data['type'] == 'city_order' ||
                                     message.data['type'] == 'intercity_order' ||
                                     message.data['type'] == 'freight_order';
      
      AndroidNotificationDetails notificationDetails = AndroidNotificationDetails(
        channel.id, 
        channel.name, 
        channelDescription: 'your channel Description', 
        importance: isNewRideRequest ? Importance.max : Importance.high, 
        priority: isNewRideRequest ? Priority.max : Priority.high, 
        ticker: 'ticker',
        fullScreenIntent: isNewRideRequest, // Bring app to foreground for new ride requests
        category: AndroidNotificationCategory.call, // Treat as call for high priority
        visibility: NotificationVisibility.public,
        enableVibration: true,
        playSound: true,
      );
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
