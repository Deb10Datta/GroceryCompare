import 'package:flutter/material.dart';

import '../models/grocery_platform.dart';

const List<GroceryPlatform> mockPlatforms = [
  GroceryPlatform(
    id: 'blinkit',
    name: 'Blinkit',
    badgeLabel: 'BK',
    color: Color(0xFFF8CB46),
    websiteUrl: 'https://blinkit.com',
    searchUrlTemplate: 'https://blinkit.com/s/?q={query}',
  ),
  GroceryPlatform(
    id: 'zepto',
    name: 'Zepto',
    badgeLabel: 'ZP',
    color: Color(0xFF8A3FFC),
    websiteUrl: 'https://www.zeptonow.com',
    searchUrlTemplate: 'https://www.zeptonow.com/search?query={query}',
  ),
  GroceryPlatform(
    id: 'instamart',
    name: 'Swiggy Instamart',
    badgeLabel: 'IM',
    color: Color(0xFFFC8019),
    websiteUrl: 'https://www.swiggy.com/instamart',
    searchUrlTemplate: 'https://www.swiggy.com/instamart/search?query={query}',
  ),
  GroceryPlatform(
    id: 'bigbasket',
    name: 'BigBasket',
    badgeLabel: 'BB',
    color: Color(0xFF84C225),
    websiteUrl: 'https://www.bigbasket.com',
    searchUrlTemplate: 'https://www.bigbasket.com/ps/?q={query}',
  ),
  GroceryPlatform(
    id: 'jiomart',
    name: 'JioMart',
    badgeLabel: 'JM',
    color: Color(0xFF0078AD),
    websiteUrl: 'https://www.jiomart.com',
    searchUrlTemplate: 'https://www.jiomart.com/search/{query}',
  ),
  GroceryPlatform(
    id: 'amazonfresh',
    name: 'Amazon Fresh',
    badgeLabel: 'AF',
    color: Color(0xFF2D8C3C),
    websiteUrl: 'https://www.amazon.in/fresh',
    // `i=nowstore` scopes the search to Amazon's quick-commerce storefront.
    // Unlike the other templates here this one is unverified — Amazon blocks
    // automated requests, so we couldn't confirm the department alias. If it
    // ever stops matching, Amazon falls back to an all-departments search
    // for the same term rather than erroring, so the handoff still works.
    searchUrlTemplate: 'https://www.amazon.in/s?k={query}&i=nowstore',
  ),
  GroceryPlatform(
    id: 'flipkartminutes',
    name: 'Flipkart Minutes',
    badgeLabel: 'FM',
    color: Color(0xFF2874F0),
    // Minutes has no distinct storefront URL that reliably resolves, so the
    // handoff lands on Flipkart proper; the per-item search links below are
    // what actually scope to quick commerce.
    websiteUrl: 'https://www.flipkart.com',
    // `marketplace=HYPERLOCAL` is Flipkart's quick-commerce discriminator.
    searchUrlTemplate:
        'https://www.flipkart.com/search?q={query}&marketplace=HYPERLOCAL',
  ),
];
