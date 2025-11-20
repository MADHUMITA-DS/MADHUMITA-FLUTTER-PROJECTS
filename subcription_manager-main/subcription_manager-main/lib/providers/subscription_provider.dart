import 'package:flutter/foundation.dart';

class SubscriptionProvider extends ChangeNotifier {
  final List<String> _subscriptions = [];

  List<String> get subscriptions => _subscriptions;

  void addSubscription(String subscription) {
    _subscriptions.add(subscription);
    notifyListeners();
  }
}
