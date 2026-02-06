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

  // --- CALLBACK URL ---
  static const String _callbackUrl =
      "https://ytqnpjjhzawzateuubzl.supabase.co/functions/v1/mpesa-callback";

  /// 1. Get Access Token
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
        print("❌ MPESA AUTH ERROR: ${res.body}");
        return null;
      }
    } catch (e) {
      print("❌ MPESA AUTH EXCEPTION: $e");
      return null;
    }
  }

  /// 2. Trigger STK Push
  static Future<String?> triggerStkPush({
    required String phone,
    required dynamic amount, // Changed to dynamic to safely handle inputs
  }) async {
    // --- FIX 1: STRICT PHONE FORMATTING ---
    String formattedPhone = phone.replaceAll(RegExp(r'\D'), '');
    if (formattedPhone.startsWith("0")) {
      formattedPhone = "254${formattedPhone.substring(1)}";
    } else if (formattedPhone.startsWith("7") ||
        formattedPhone.startsWith("1")) {
      formattedPhone = "254$formattedPhone";
    }

    // --- FIX 2: STRICT INTEGER AMOUNT ---
    // Safaricom fails if it sees 3000.0. We force it to be 3000.
    int finalAmount = double.parse(amount.toString()).round();

    print("🚀 Attempting STK Push: $formattedPhone, Amount: $finalAmount");

    String? token = await getAccessToken();
    if (token == null) {
      print("❌ Failed to get M-Pesa Token");
      return null;
    }

    String timestamp = DateFormat("yyyyMMddHHmmss").format(DateTime.now());
    String password = base64Encode(
      utf8.encode("$_businessShortCode$_passkey$timestamp"),
    );

    try {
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
          "TransactionType":
              "CustomerPayBillOnline", // Ensure this is correct for your shortcode
          "Amount": finalAmount, // Pure integer
          "PartyA": formattedPhone,
          "PartyB": _businessShortCode,
          "PhoneNumber": formattedPhone,
          "CallBackURL": _callbackUrl,
          "AccountReference": "SpaceShare",
          "TransactionDesc": "Payment for booking",
        }),
      );

      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        if (data["ResponseCode"] == "0") {
          print("✅ STK Push Success: ${data["CheckoutRequestID"]}");
          return data["CheckoutRequestID"];
        } else {
          print("❌ STK Denied by Safaricom: ${data["ResponseDescription"]}");
          return null;
        }
      } else {
        print("❌ STK Server Error ${res.statusCode}: ${res.body}");
        return null;
      }
    } catch (e) {
      print("❌ STK Exception: $e");
      return null;
    }
  }
}
