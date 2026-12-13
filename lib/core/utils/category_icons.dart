import 'package:flutter/material.dart';

/// Maps the icon identifier stored in the database to an icon.
IconData iconForIdentifier(String identifier) {
  switch (identifier) {
    case 'shopping_cart':
      return Icons.shopping_cart_outlined;
    case 'directions_car':
      return Icons.directions_car_outlined;
    case 'shopping_bag':
      return Icons.shopping_bag_outlined;
    case 'bolt':
      return Icons.bolt_rounded;
    case 'medical_services':
      return Icons.medical_services_outlined;
    case 'movie':
      return Icons.movie_outlined;
    case 'school':
      return Icons.school_outlined;
    case 'payments':
      return Icons.payments_outlined;
    case 'work':
      return Icons.work_outline_rounded;
    case 'trending_up':
      return Icons.trending_up_rounded;
    case 'card_giftcard':
      return Icons.card_giftcard_rounded;
    case 'stars':
      return Icons.stars_rounded;
    default:
      return Icons.more_horiz_rounded;
  }
}

/// Maps a category name to its icon.
/// TODO: remove when Transactions, Budgets and Analytics use real categories.
IconData iconForCategory(String categoryName) {
  switch (categoryName) {
    case 'Food & Groceries':
      return Icons.shopping_cart_outlined;
    case 'Salary':
      return Icons.payments_outlined;
    case 'Transportation':
      return Icons.directions_car_outlined;
    case 'Bills & Utilities':
      return Icons.bolt_rounded;
    case 'Shopping':
      return Icons.shopping_bag_outlined;
    case 'Freelance':
      return Icons.work_outline_rounded;
    case 'Healthcare':
      return Icons.medical_services_outlined;
    case 'Entertainment':
      return Icons.movie_outlined;
    case 'Education':
      return Icons.school_outlined;
    case 'Investments':
      return Icons.trending_up_rounded;
    case 'Gift':
      return Icons.card_giftcard_rounded;
    case 'Bonus':
      return Icons.stars_rounded;
    default:
      return Icons.more_horiz_rounded;
  }
}