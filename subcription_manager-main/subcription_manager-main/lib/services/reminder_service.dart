// utils/reminder_service.dart
// ignore_for_file: avoid_print, duplicate_ignore, unused_import, non_constant_identifier_names, unused_local_variable

import 'package:flutter/material.dart' show Colors, Color, BuildContext, ScaffoldMessenger, Text, SnackBarAction, SnackBar;

import '../backend/db_helper.dart';
import '../utils/email_service.dart';

class ReminderService {
  // Updated method with proper parameter handling
  static Future<void> checkAndSendReminders([BuildContext? context]) async {
    try {
      print('=== CHECKING AND SENDING REMINDERS ===');
      
      // Get subscriptions expiring in the next 2 days
      final subscriptions = await DBHelper.getSubscriptionsExpiringInDays(2);
      
      print('Found ${subscriptions.length} subscriptions expiring soon');
      
      for (final subscription in subscriptions) {
        try {
          final user = await DBHelper.getUserById(subscription['user_id']);
          if (user != null) {
            final subscriptionName = subscription['name'];
            final expiryDate = subscription['expiry_date'] is DateTime 
                ? subscription['expiry_date'] as DateTime
                : DateTime.parse(subscription['expiry_date'] as String);
            
            final daysUntilExpiry = expiryDate.difference(DateTime.now()).inDays;
            
            print('Sending reminder for: $subscriptionName (expires in $daysUntilExpiry days)');
            
            // Send email reminder
            await _sendReminderEmail(
              user['email'],
              subscriptionName,
              expiryDate,
              daysUntilExpiry,
            );
            
            // Show UI notification if context is provided
            if (context != null && context.mounted) {
              _showReminderNotification(context, subscriptionName, daysUntilExpiry);
            }
          }
        } catch (e) {
          print('Error processing subscription ${subscription['name']}: $e');
        }
      }
      
      print('=== REMINDER CHECK COMPLETE ===');
      
    } catch (e) {
      print('Error checking reminders: $e');
      if (context != null && context.mounted) {
        _showErrorNotification(context, 'Error checking reminders: $e');
      }
    }
  }

  // Send reminder email
  static Future<void> _sendReminderEmail(
    String email, 
    String subscriptionName, 
    DateTime expiryDate, 
    int daysUntilExpiry
  ) async {
    try {
      final subject = 'Subscription Expiry Reminder: $subscriptionName';
      final message = '''
Hello,

This is a reminder that your subscription "$subscriptionName" will expire in $daysUntilExpiry days.

Expiry Date: ${expiryDate.day}/${expiryDate.month}/${expiryDate.year}

Please renew your subscription to avoid service interruption.

Best regards,
Subscription Manager Team
''';
      
      // In a real app, you would send an actual email here
      // For now, we'll just log it
      print('📧 REMINDER EMAIL:');
      print('To: $email');
      print('Subject: $subject');
      print('Message: $message');
      
      // Uncomment this when you have real email service set up:
      // await RealEmailService.sendEmail(email, subject, message);
      
    } catch (e) {
      print('Error sending reminder email: $e');
    }
  }

  // Show UI notification
  static void _showReminderNotification(BuildContext context, String subscriptionName, int daysUntilExpiry) {
    final message = daysUntilExpiry == 0 
        ? '$subscriptionName expires today!'
        : '$subscriptionName expires in $daysUntilExpiry days!';
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🔔 $message'),
        backgroundColor: daysUntilExpiry <= 1 ? Colors.red : Colors.orange,
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Dismiss',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  // Show error notification
  static void _showErrorNotification(BuildContext context, String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('❌ $error'),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  // ADD THESE NEW METHODS:

  // Check expiring subscriptions for a specific user
  static Future<List<Map<String, dynamic>>> checkExpiringSubscriptions(int userId, int days) async {
    try {
      final subscriptions = await DBHelper.getExpiringSubscriptions(userId, days);
      print('Found ${subscriptions.length} subscriptions expiring within $days days for user $userId');
      return subscriptions;
    } catch (e) {
      print('Error checking expiring subscriptions: $e');
      return [];
    }
  }

  // Get subscription status color based on expiry date
  static Color getSubscriptionStatusColor(String expiryDate) {
    try {
      final expiry = DateTime.parse(expiryDate);
      final now = DateTime.now();
      final difference = expiry.difference(now).inDays;

      if (difference < 0) {
        return Colors.red; // Expired
      } else if (difference <= 1) {
        return Colors.red.shade700; // Expiring today or tomorrow
      } else if (difference <= 7) {
        return Colors.orange; // Expiring soon (within 7 days)
      } else if (difference <= 30) {
        return Colors.blue; // Expiring within a month
      } else {
        return Colors.green; // Not expiring soon
      }
    } catch (e) {
      return Colors.grey;
    }
  }

  // Get expiry message based on days left
  static String getExpiryMessage(String expiryDate) {
    try {
      final expiry = DateTime.parse(expiryDate);
      final now = DateTime.now();
      final difference = expiry.difference(now).inDays;

      if (difference < 0) {
        return 'Expired ${difference.abs()} days ago';
      } else if (difference == 0) {
        return 'Expires today!';
      } else if (difference == 1) {
        return 'Expires tomorrow!';
      } else if (difference <= 7) {
        return 'Expires in $difference days';
      } else if (difference <= 30) {
        final weeks = (difference / 7).floor();
        return 'Expires in $weeks ${weeks == 1 ? 'week' : 'weeks'}';
      } else {
        final months = (difference / 30).floor();
        return 'Expires in $months ${months == 1 ? 'month' : 'months'}';
      }
    } catch (e) {
      return 'Invalid date';
    }
  }

  // Get days until expiry
  static int getDaysUntilExpiry(String expiryDate) {
    try {
      final expiry = DateTime.parse(expiryDate);
      final now = DateTime.now();
      return expiry.difference(now).inDays;
    } catch (e) {
      return -1;
    }
  }

  // Check if subscription is expiring soon (within 7 days)
  static bool isExpiringSoon(String expiryDate) {
    final daysUntilExpiry = getDaysUntilExpiry(expiryDate);
    return daysUntilExpiry >= 0 && daysUntilExpiry <= 7;
  }

  // Check if subscription has expired
  static bool isExpired(String expiryDate) {
    final daysUntilExpiry = getDaysUntilExpiry(expiryDate);
    return daysUntilExpiry < 0;
  }

  // Schedule daily reminder check (for background tasks)
  static void scheduleDailyReminderCheck() {
    print('⏰ Scheduling daily reminder check...');
    // In a real app, you would use WorkManager or similar for background tasks
    // For now, this is just a placeholder
  }

  // Manual reminder check with context
  static Future<void> manualReminderCheck(BuildContext context) async {
    print('🔄 Manual reminder check initiated');
    await checkAndSendReminders(context);
  }

  // Get reminder statistics
  static Future<Map<String, dynamic>> getReminderStats(int userId) async {
    try {
      final now = DateTime.now();
      
      final expired = await DBHelper.getExpiringSubscriptions(userId, -365); // Past year
      final today = await DBHelper.getExpiringSubscriptions(userId, 0);
      final tomorrow = await DBHelper.getExpiringSubscriptions(userId, 1);
      final week = await DBHelper.getExpiringSubscriptions(userId, 7);
      final month = await DBHelper.getExpiringSubscriptions(userId, 30);
      
      return {
        'expired': expired.length,
        'today': today.length,
        'tomorrow': tomorrow.length,
        'this_week': week.length,
        'this_month': month.length,
      };
    } catch (e) {
      print('Error getting reminder stats: $e');
      return {
        'expired': 0,
        'today': 0,
        'tomorrow': 0,
        'this_week': 0,
        'this_month': 0,
      };
    }
  }
}