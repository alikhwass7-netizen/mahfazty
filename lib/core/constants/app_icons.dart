import 'package:flutter/material.dart';

class AppIcons {
  AppIcons._();

  static const Map<String, IconData> categoryIcons = {
    // Expenses
    'food': Icons.restaurant_rounded,
    'shopping': Icons.shopping_bag_rounded,
    'transport': Icons.directions_car_rounded,
    'home': Icons.home_rounded,
    'bills': Icons.receipt_long_rounded,
    'health': Icons.medical_services_rounded,
    'education': Icons.school_rounded,
    'entertainment': Icons.movie_filter_rounded,
    'travel': Icons.flight_takeoff_rounded,
    'gifts': Icons.card_giftcard_rounded,
    'personal': Icons.person_rounded,
    'family': Icons.family_restroom_rounded,
    'pet': Icons.pets_rounded,
    'electronics': Icons.devices_rounded,
    'coffee': Icons.coffee_rounded,
    'repair': Icons.build_rounded,

    // Incomes
    'salary': Icons.account_balance_wallet_rounded,
    'freelance': Icons.laptop_mac_rounded,
    'investment': Icons.trending_up_rounded,
    'rental': Icons.apartment_rounded,
    'award': Icons.emoji_events_rounded,
    'cashback': Icons.replay_rounded,
    'other_income': Icons.savings_rounded,

    // Wallets
    'cash': Icons.payments_rounded,
    'bank': Icons.account_balance_rounded,
    'card': Icons.credit_card_rounded,
    'digital_wallet': Icons.phone_android_rounded,
    'crypto': Icons.currency_bitcoin_rounded,
    'vault': Icons.lock_rounded,

    // General
    'transfer': Icons.swap_horiz_rounded,
    'debt': Icons.handshake_rounded,
    'goal': Icons.flag_rounded,
    'budget': Icons.pie_chart_rounded,
  };

  static IconData getIcon(String key) {
    return categoryIcons[key] ?? Icons.category_rounded;
  }
}

