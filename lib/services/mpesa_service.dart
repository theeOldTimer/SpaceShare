import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class MpesaService {
  // Use your real keys here
  static const String _consumerKey = "YOUR_CONSUMER_KEY";
  static const String _consumerSecret = "YOUR_CONSUMER_SECRET";
  static const String _passkey =
      "bfb279f9aa9bdbcf158e97dd71a467cd2e0c893059b10f78e6b72ada1ed2c919";

  static Future<String?> getAccessToken() async {
    String creds = base64Encode(utf8.encode("$_consumerKey:$_consumerSecret"));
    var res = await http.get(
      Uri.parse(
        "https://sandbox.safaricom.co.ke/oauth/v1/generate?grant_type=client_credentials",
      ),
      headers: {"Authorization": "Basic $creds"},
    );
    return res.statusCode == 200 ? jsonDecode(res.body)["access_token"] : null;
  }

  static Future<String?> triggerStkPush({
    required String phone,
    required int amount,
  }) async {
    String? token = await getAccessToken();
    if (token == null) return null;

    String timestamp = DateFormat("yyyyMMddHHmmss").format(DateTime.now());
    String password = base64Encode(utf8.encode("174379$_passkey$timestamp"));

    var res = await http.post(
      Uri.parse(
        "https://sandbox.safaricom.co.ke/mpesa/stkpush/v1/processrequest",
      ),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "BusinessShortCode": "174379",
        "Password": password,
        "Timestamp": timestamp,
        "TransactionType": "CustomerPayBillOnline",
        "Amount": amount,
        "PartyA": phone,
        "PartyB": "174379",
        "PhoneNumber": phone,
        "CallBackURL": "https://your-domain.com/callback",
        "AccountReference": "SpaceShare",
        "TransactionDesc": "Payment",
      }),
    );
    return res.statusCode == 200
        ? jsonDecode(res.body)["CheckoutRequestID"]
        : null;
  }
}
