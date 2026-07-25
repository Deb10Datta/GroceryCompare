import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import 'grocery_platform.dart';

/// A store the user added by hand because our serviceability sources
/// didn't know about it.
///
/// Deliberately carries no prices: the mock catalog has no offers for it,
/// and inventing some would put fake savings numbers in front of the user.
/// Cart comparison instead tells them to check this one manually.
class CustomPlatform extends Equatable {
  /// Prefixed so a custom store can never collide with a catalog platform
  /// id, and so `isCustomPlatformId` can spot one anywhere downstream.
  final String id;
  final String name;

  /// Optional storefront the user typed. Empty when they didn't supply one,
  /// in which case the UI offers a web search for the name instead.
  final String websiteUrl;

  const CustomPlatform({
    required this.id,
    required this.name,
    this.websiteUrl = '',
  });

  factory CustomPlatform.create({required String name, String websiteUrl = ''}) {
    return CustomPlatform(
      id: '$customPlatformPrefix${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      websiteUrl: normalizeStoreUrl(websiteUrl),
    );
  }

  /// Two uppercase initials, mirroring the catalog platforms' badge labels.
  String get badgeLabel {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    if (words.isEmpty) return '??';
    if (words.length == 1) {
      final w = words.first;
      return (w.length == 1 ? w : w.substring(0, 2)).toUpperCase();
    }
    return (words.first[0] + words.elementAt(1)[0]).toUpperCase();
  }

  /// Stable colour derived from the name, so a store keeps its badge tint
  /// across restarts without us persisting a colour value.
  Color get color {
    var hash = 0;
    for (final unit in name.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return Color(0xFF000000 | _badgeTints[hash % _badgeTints.length]);
  }

  /// Adapts this store onto the shared [GroceryPlatform] shape so existing
  /// widgets (badges, handoff links) can render it unchanged.
  GroceryPlatform get asGroceryPlatform => GroceryPlatform(
        id: id,
        name: name,
        badgeLabel: badgeLabel,
        color: color,
        websiteUrl: websiteUrl.isNotEmpty
            ? websiteUrl
            : 'https://www.google.com/search?q=${Uri.encodeComponent(name)}',
        // No public search endpoint is known for a hand-added store. With a
        // website we just open it (the `{query}` placeholder is absent, so
        // `searchUri` returns it unchanged); without one we fall back to a
        // web search scoped to the store name.
        searchUrlTemplate: websiteUrl.isNotEmpty
            ? websiteUrl
            : 'https://www.google.com/search?q=${Uri.encodeComponent(name)}+{query}',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'websiteUrl': websiteUrl,
      };

  factory CustomPlatform.fromJson(Map<String, dynamic> json) => CustomPlatform(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        websiteUrl: json['websiteUrl'] as String? ?? '',
      );

  @override
  List<Object?> get props => [id, name, websiteUrl];
}

const customPlatformPrefix = 'custom:';

bool isCustomPlatformId(String id) => id.startsWith(customPlatformPrefix);

/// The one sentence shown wherever a hand-added store would otherwise need
/// price data (coverage card, add-store dialog, cart comparison). Lives here
/// with the model so every surface quotes the same copy.
const manualCheckMessage =
    'since platform not available according to our sources please check '
    'these Manually';

const List<int> _badgeTints = [
  0xE2683A,
  0x3A8FE2,
  0x39A85B,
  0xB4553C,
  0x7A4FD6,
  0xD1418A,
];

/// Accepts what a user actually types ("dmart.in", "www.dmart.in") and
/// returns a well-formed **https** URL, or '' when there's nothing usable.
/// Anything that isn't http/https is rejected rather than silently opened,
/// and a typed `http://` is upgraded to https — the app shouldn't launch
/// cleartext just because a user's muscle memory predates TLS.
String normalizeStoreUrl(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';
  final withScheme =
      RegExp(r'^https?://', caseSensitive: false).hasMatch(trimmed)
          ? trimmed
          : 'https://$trimmed';
  var uri = Uri.tryParse(withScheme);
  if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) {
    return '';
  }
  if (uri.host.isEmpty || !uri.host.contains('.')) return '';
  if (uri.isScheme('http')) uri = uri.replace(scheme: 'https');
  return uri.toString();
}
