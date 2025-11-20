class AppRoutes {
  // Auth Routes
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  
  // Buyer Routes
  static const String buyerHome = '/buyer/home';
  static const String auctionDetail = '/auction/:auctionId';
  static const String myBids = '/buyer/bids';
  static const String favorites = '/buyer/favorites';
  static const String buyerProfile = '/buyer/profile';
  
  // Seller Routes
  static const String sellerHome = '/seller/home';
  static const String createAuction = '/seller/auction/create';
  static const String editAuction = '/seller/auction/edit/:auctionId';
  static const String salesHistory = '/seller/sales';
  static const String sellerProfile = '/seller/profile';
  
  // Shared Routes
  static const String notifications = '/notifications';
  static const String help = '/help';
  static const String faq = '/faq';
}
