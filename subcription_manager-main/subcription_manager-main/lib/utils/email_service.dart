// ignore_for_file: avoid_print

import 'dart:math';
import 'real_email_service.dart';

class EmailService {
  static final Map<String, String> _otpStorage = {};
  static final Map<String, DateTime> _otpTimestamps = {};

  static Future<String?> sendOTP(String email) async {
    try {
      print('=== SENDING OTP TO: $email ===');
      
      // Generate 6-digit OTP
      final random = Random();
      final otp = (100000 + random.nextInt(900000)).toString();
      
      // Store OTP with timestamp (valid for 10 minutes)
      _otpStorage[email] = otp;
      _otpTimestamps[email] = DateTime.now().add(const Duration(minutes: 10));
      
      // 🚀 SEND REAL EMAIL
      final emailSent = await RealEmailService.sendOTP(email, otp);
      
      if (emailSent) {
        print('✅ OTP generated and EMAIL SENT to $email: $otp');
        return otp;
      } else {
        print('❌ Failed to send email, but OTP generated: $otp');
        // You can choose to return OTP for testing or null for production
        return otp; // Return OTP for testing
        // return null; // Return null for production
      }
      
    } catch (e) {
      print('❌ Error in EmailService.sendOTP: $e');
      return null; // ✅ Ensure all paths return a value
    }
  }

  static bool verifyOTP(String email, String enteredOtp) {
    try {
      final storedOtp = _otpStorage[email];
      final expiryTime = _otpTimestamps[email];
      
      if (storedOtp == null || expiryTime == null) {
        print('❌ No OTP found for $email');
        return false;
      }
      
      if (DateTime.now().isAfter(expiryTime)) {
        print('❌ OTP expired for $email');
        _otpStorage.remove(email);
        _otpTimestamps.remove(email);
        return false;
      }
      
      final isValid = storedOtp == enteredOtp;
      print('✅ OTP verification for $email: $isValid');
      
      // Clear OTP after verification
      if (isValid) {
        _otpStorage.remove(email);
        _otpTimestamps.remove(email);
      }
      
      return isValid;
    } catch (e) {
      print('❌ Error in EmailService.verifyOTP: $e');
      return false; // ✅ Ensure all paths return a value
    }
  }
}