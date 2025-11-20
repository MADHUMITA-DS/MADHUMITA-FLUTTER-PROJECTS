import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/data/models/user_model.dart';

class RouteGuard {
  static String? buyerGuard(BuildContext context, GoRouterState state, UserModel? user) {
    if (user == null) {
      return '/login';
    }
    
    if (user.role != 'buyer') {
      return '/seller/home';
    }
    
    return null;
  }

  static String? sellerGuard(BuildContext context, GoRouterState state, UserModel? user) {
    if (user == null) {
      return '/login';
    }
    
    if (user.role != 'seller') {
      return '/buyer/home';
    }
    
    return null;
  }

  static String? authGuard(BuildContext context, GoRouterState state, UserModel? user) {
    if (user == null) {
      return '/login';
    }
    
    return null;
  }

  static String? guestGuard(BuildContext context, GoRouterState state, UserModel? user) {
    if (user != null) {
      if (user.role == 'buyer') {
        return '/buyer/home';
      } else {
        return '/seller/home';
      }
    }
    
    return null;
  }
}
