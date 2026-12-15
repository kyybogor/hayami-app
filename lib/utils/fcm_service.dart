import 'package:http/http.dart' as http;
import 'package:firebase_messaging/firebase_messaging.dart';

Future<void> sendTokenToServer(String userId, [String? manualToken]) async {
  // Gunakan token dari parameter jika ada, kalau tidak ambil dari Firebase
  final token = manualToken ?? await FirebaseMessaging.instance.getToken();
  if (token == null) return;

  final response = await http.post(
    Uri.parse('https://meroketbossku.com/sistem/mobile/save_token.php'),
    body: {'user_id': userId, 'token': token},
  );

  print('🔹 Kirim ke server untuk user_id: $userId');
  print('🔹 Token FCM dari Firebase: $token');
  print('✅ Response dari server: ${response.body}');
}
