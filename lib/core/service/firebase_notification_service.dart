import 'package:http/http.dart' as http;

import '../../index.dart';

class FirebaseNotificationService {
  final String functionUrl = 'https://us-central1-todo-ac30e.cloudfunctions.net/sendNotification';
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  User get user {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }
    return user;
  }

  Future<void> deleteFcmTokenFromServer() async {
    final userDoc = await _firestore.collection('users').doc(user.uid).get();
    final tokens = userDoc['fcmTokens'] as List;
    final now = DateTime.now();

    final validTokens =
        tokens.where((t) {
          final createdAt = (t['createdAt'] as Timestamp).toDate();
          return now.difference(createdAt).inDays <= 7;
        }).toList();

    await _firestore.collection('users').doc(user.uid).update({'fcmTokens': validTokens});
  }

  Future<String?> get fcmToken async {
    if (await _fcm.isSupported()) {
      final token = await _fcm.getToken();
      return token;
    } else {
      return null;
    }
  }

  Future<void> init() async {
    // Khởi tạo local notification
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _localNotifications.initialize(initSettings);
    FirebaseMessaging.onMessage.listen((message) {
      print('Thông báo khi app mở: ${message.notification?.title}');
      _showLocalNotification(message);
    });

    // Khi app ở background, user click notification
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      print('User click notification: ${message.notification?.title}');
      // Navigate tới màn hình phù hợp
    });

    // Khi app bị kill, mở từ notification
    RemoteMessage? initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      print('App mở từ notification khi terminated: ${initialMessage.notification?.title}');
      // Navigate nếu cần
    }
  }

  Future<bool> sendNotificationToUser({required String token, required String title, required String body}) async {
    final response = await http.post(
      Uri.parse(functionUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'token': token, 'title': title, 'body': body}),
    );

    if (response.statusCode == 200) {
      print('Notification sent successfully');
      return true;
    } else {
      print('Failed to send notification');
      return false;
    }
  }

  void _showLocalNotification(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    final android = notification.android;
    if (android == null) return;

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'default_channel_id',
        'Thông báo',
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
    );

    _localNotifications.show(notification.hashCode, notification.title, notification.body, details);
  }
}
