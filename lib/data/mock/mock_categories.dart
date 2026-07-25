import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../models/grocery_category.dart';

// Category tint set — draws from the same warm "Market" tokens as
// core/theme/app_theme.dart, plus two muted extras (ochre, slate blue) for
// hues the design system doesn't otherwise define. These are flat
// compile-time constants (this file has no BuildContext to read brightness
// from), so they intentionally stay fixed across light and dark.
const _popBlue = slateBlueColor;
const _popPink = berryColor;
const _popYellow = ochreColor;
const _popOrange = accent2Color;
const _popGreen = leafColor;

const List<GroceryCategory> mockCategories = [
  GroceryCategory(
    id: 'fresh_vegetables',
    name: 'Fresh Vegetables',
    emoji: '🥦',
    icon: Icons.eco,
    color: _popGreen,
  ),
  GroceryCategory(
    id: 'fresh_fruits',
    name: 'Fresh Fruits',
    emoji: '🍎',
    icon: Icons.local_florist,
    color: _popPink,
  ),
  GroceryCategory(
    id: 'dairy_bread_eggs',
    name: 'Dairy, Bread & Eggs',
    emoji: '🥛',
    icon: Icons.egg,
    color: _popBlue,
  ),
  GroceryCategory(
    id: 'rice_atta_dal',
    name: 'Rice, Atta & Dal',
    emoji: '🌾',
    icon: Icons.rice_bowl,
    color: _popYellow,
  ),
  GroceryCategory(
    id: 'oils_ghee_masala',
    name: 'Oils, Ghee & Masala',
    emoji: '🫗',
    icon: Icons.soup_kitchen,
    color: _popOrange,
  ),
  GroceryCategory(
    id: 'snacks_munchies',
    name: 'Snacks & Munchies',
    emoji: '🍟',
    icon: Icons.local_pizza,
    color: _popYellow,
  ),
  GroceryCategory(
    id: 'sweets_chocolates_icecream',
    name: 'Sweets, Chocolates & Ice Cream',
    emoji: '🍫',
    icon: Icons.icecream,
    color: _popPink,
  ),
  GroceryCategory(
    id: 'tea_coffee_beverages',
    name: 'Tea, Coffee & Beverages',
    emoji: '☕',
    icon: Icons.local_cafe,
    color: _popOrange,
  ),
  GroceryCategory(
    id: 'biscuits_instant_food',
    name: 'Biscuits & Instant Food',
    emoji: '🍪',
    icon: Icons.cookie,
    color: _popYellow,
  ),
  GroceryCategory(
    id: 'household_cleaning',
    name: 'Household & Cleaning',
    emoji: '🧺',
    icon: Icons.cleaning_services,
    color: _popBlue,
  ),
  GroceryCategory(
    id: 'personal_care',
    name: 'Personal Care',
    emoji: '🧴',
    icon: Icons.spa,
    color: _popGreen,
  ),
  GroceryCategory(
    id: 'baby_pet_home',
    name: 'Baby, Pet & Home Essentials',
    emoji: '🍼',
    icon: Icons.pets,
    color: _popPink,
  ),
];
