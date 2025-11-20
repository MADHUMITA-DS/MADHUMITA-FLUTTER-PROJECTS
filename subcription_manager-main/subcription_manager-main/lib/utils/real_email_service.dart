// ignore_for_file: avoid_print

import 'dart:convert';
import 'package:http/http.dart' as http;

class RealEmailService {
  // ✅ GET THIS EXACT STRING FROM RESEND.COM DASHBOARD → API Keys
  static const String apiKey = 're_1234567890abcdef1234567890abcdef';
  
  static const String fromEmail = 'onboarding@resend.dev';
  static const String apiUrl = 'https://api.resend.com/emails';

  static Future<bool> sendOTP(String toEmail, String otpCode) async {
    try {
      print('📧 SENDING REAL EMAIL TO: $toEmail');
      print('🔑 USING API KEY: ${apiKey.substring(0, 10)}...'); // Log first 10 chars for debugging
      
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Authorization': 'Bearer $apiKey', // Note: 'Bearer ' + apiKey
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'from': 'Subscription Manager <$fromEmail>',
          'to': [toEmail],
          'subject': 'Your OTP Code - Subscription Manager',
          'html': '''
            <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
              <h2 style="color: #2196F3; text-align: center;">🔐 Password Reset Code</h2>
              <p>Your verification code is:</p>
              <div style="font-size: 32px; font-weight: bold; text-align: center; color: #2196F3; margin: 20px 0; padding: 15px; background: #f8f9fa; border-radius: 5px;">
                $otpCode
              </div>
              <p>This code expires in 10 minutes.</p>
            </div>
          ''',
        }),
      );

      if (response.statusCode == 200) {
        print('✅ EMAIL SENT SUCCESSFULLY!');
        return true;
      } else {
        print('❌ EMAIL FAILED: ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      print('❌ ERROR: $e');
      return false;
    }
  }
}