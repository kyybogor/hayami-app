import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:hayami_app/Splashscreen/splashscreenrokok.dart';

// =============== HANDLE PESAN SAAT APP TERTUTUP / BACKGROUND ===============
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("📩 Pesan diterima di background: ${message.notification?.title}");
}

// =============== INISIALISASI NOTIFIKASI LOKAL ===============
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings =
      InitializationSettings(android: initializationSettingsAndroid);

  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  runApp(const MyApp());
}

// =====================================================================
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    _setupFCM();
  }

  // ================== SETUP FIREBASE CLOUD MESSAGING ==================
  void _setupFCM() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    // Minta izin notifikasi (khusus Android 13+ dan iOS)
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    print('🔔 Izin notifikasi: ${settings.authorizationStatus}');

    // Ambil token FCM
    String? token = await messaging.getToken();
    print("🔑 FCM Token: $token");

    // Pesan masuk saat app aktif (foreground)
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('📲 Pesan diterima (foreground): ${message.notification?.title}');
      _showLocalNotification(message);
    });

    // Saat app dibuka dari notifikasi
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('📬 App dibuka dari notifikasi: ${message.notification?.title}');
    });
  }

  // ================== KIRIM TOKEN KE SERVER PHP ==================
  Future<void> sendTokenToServer(String userId, String token) async {
    try {
      final response = await http.post(
        Uri.parse('https://meroketbossku.com/sistem/mobile/save_token.php'),
        body: {'user_id': userId, 'token': token},
      );
      print('✅ Kirim token ke server: ${response.body}');
    } catch (e) {
      print('❌ Gagal kirim token ke server: $e');
    }
  }

  // ================== TAMPILKAN NOTIFIKASI LOKAL ==================
  void _showLocalNotification(RemoteMessage message) async {
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    if (notification != null && android != null) {
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'default_channel', // ID channel
        'Notifikasi Umum', // Nama channel
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
      );

      const NotificationDetails notificationDetails =
          NotificationDetails(android: androidDetails);

      await flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        notificationDetails,
      );
    }
  }

  // ================== BUILD APP ==================
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Roket',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),
      home: const Splashscreenrokok(),
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:hayami_app/Splashscreen/splashscreen.dart';

// void main() {
// runApp(MyApp());
// }

// class MyApp extends StatelessWidget {
// @override
// Widget build(BuildContext context) {
// return MaterialApp(
// debugShowCheckedModeBanner: false,
// title: "SKS",
// home: Splashscreen(),
// );
// }
// }