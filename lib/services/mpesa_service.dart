import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class MpesaService {
  // --- CREDENTIALS (Safaricom Sandbox) ---
  static const String _consumerKey =
      "iA5PbgGOcI6IGJuWBZpAECjF8xgxQLqvIr5cvyEF6jDV2Vs2";
  static const String _consumerSecret =
      "BG7AyctNJShDv5oG2EziGeoHkiAjINhRo3PvirFctqQs25OUtuPq6eKBGf9c38HB";
  static const String _passkey =
      "bfb279f9aa9bdbcf158e97dd71a467cd2e0c893059b10f78e6b72ada1ed2c919";
  static const String _businessShortCode = "174379";

  // --- SUPABASE CALLBACK URL ---
  static const String _callbackUrl =
      "https://ytqnpjjhzawzateuubzl.supabase.co/functions/v1/mpesa-callback";

  /// Generates the OAuth Access Token from Daraja
  static Future<String?> getAccessToken() async {
    try {
      String creds = base64Encode(
        utf8.encode("$_consumerKey:$_consumerSecret"),
      );

      var res = await http.get(
        Uri.parse(
          "https://sandbox.safaricom.co.ke/oauth/v1/generate?grant_type=client_credentials",
        ),
        headers: {"Authorization": "Basic $creds"},
      );

      if (res.statusCode == 200) {
        return jsonDecode(res.body)["access_token"];
      } else {
        print("Mpesa Auth Error: ${res.body}");
        return null;
      }
    } catch (e) {
      print("Mpesa Auth Exception: $e");
      return null;
    }
  }

  /// Triggers the STK Push and returns the CheckoutRequestID
  static Future<String?> triggerStkPush({
    required String phone,
    required int amount,
  }) async {
    // 1. Formatting phone number to 254XXXXXXXXX
    String formattedPhone = phone.replaceAll(RegExp(r'\D'), '');
    if (formattedPhone.startsWith("0")) {
      formattedPhone = "254${formattedPhone.substring(1)}";
    } else if (formattedPhone.startsWith("+")) {
      formattedPhone = formattedPhone.substring(1);
    }

    // 2. Get the Access Token
    String? token = await getAccessToken();
    if (token == null) return null;

    // 3. Generate Password and Timestamp
    String timestamp = DateFormat("yyyyMMddHHmmss").format(DateTime.now());
    String password = base64Encode(
      utf8.encode("$_businessShortCode$_passkey$timestamp"),
    );

    try {
      // 4. Send POST request to STK Push endpoint
      var res = await http.post(
        Uri.parse(
          "https://sandbox.safaricom.co.ke/mpesa/stkpush/v1/processrequest",
        ),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "BusinessShortCode": _businessShortCode,
          "Password": password,
          "Timestamp": timestamp,
          "TransactionType": "CustomerPayBillOnline",
          "Amount": amount,
          "PartyA": formattedPhone,
          "PartyB": _businessShortCode,
          "PhoneNumber": formattedPhone,
          "CallBackURL": _callbackUrl,
          "AccountReference": "SpaceShare",
          "TransactionDesc": "Space Booking Payment",
        }),
      );

      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);

        // ResponseCode "0" means the request was accepted by Safaricom
        if (data["ResponseCode"] == "0") {
          print("STK Push Success: ${data["CheckoutRequestID"]}");
          return data["CheckoutRequestID"];
        } else {
          print("STK Push Denied: ${data["ResponseDescription"]}");
          return null;
        }
      } else {
        print("STK Push Error HTTP ${res.statusCode}: ${res.body}");
        return null;
      }
    } catch (e) {
      print("STK Push Exception: $e");
      return null;
    }
  }
}
