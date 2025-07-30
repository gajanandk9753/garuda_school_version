import 'dart:convert';
import 'dart:io';
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;

/// Path to the service account key JSON file
const _jsonKeyPath = 'lib/assets/school-guardian-248a7-firebase-adminsdk-fbsvc-f5c496f271.json';

/// FCM endpoint
const _fcmEndpoint = 'https://fcm.googleapis.com/v1/projects/school-guardian-248a7/messages:send';


Future<void> sendNotificationUsingJson({
  required String fcmToken,
  required String title,
  required String body,
}) async {
  final accountCredentials = ServiceAccountCredentials.fromJson(
    json.decode(await File(_jsonKeyPath).readAsString()),
  );

  final scopes = ['https://www.googleapis.com/auth/firebase.messaging'];
  final client = await clientViaServiceAccount(accountCredentials, scopes);

  final message = {
    "message": {
      "token": fcmToken,
      "notification": {
        "title": title,
        "body": body,
      }
    }
  };

  final response = await client.post(
    Uri.parse(_fcmEndpoint),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(message),
  );

  if (response.statusCode == 200) {
    print("✅ Notification sent successfully");
  } else {
    print("❌ Failed to send notification: ${response.statusCode}");
    print(response.body);
  }

  client.close();
}
