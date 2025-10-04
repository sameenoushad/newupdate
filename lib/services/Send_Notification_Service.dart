import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:expence_app/services/get_service_key.dart';

class SendNotificationService {
static Future<void> sendNotificationApi({
  required String? token,
  required String? title,
  required String ?body,
  required Map<String, dynamic>? data,
}) async {
String serverKey = await GetServerKey().getServerKeyToken();
String url =
'https://fcm.googleapis.com/v1/projects/expencetrackerapp-90181/messages:send';


var headers = <String, String>{
  'Content-Type': 'application/json',
  'Authorization': 'Bearer $serverKey',
};

Map<String, dynamic> message = {
  "message": {
    "token":
        "$token",
    "notification": {
      "title": "$title",
      "body": "$body"
    },
    "data": data,

  }
};
// apihit

final http.Response response = await http.post(
  Uri.parse(url),
  headers: headers,
  body: jsonEncode(message),
);
if (response.statusCode == 200) {
  print('Notification sent successfully: ${response.body}');
} else {
  print('Failed to send notification: ${response.statusCode} - ${response.body}');
}


}
}
