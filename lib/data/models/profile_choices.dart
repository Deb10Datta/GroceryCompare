// The fixed choice lists behind the profile's identity questions, shared
// by onboarding (first fill) and the account screen (later edits).

/// Sex / gender categories offered on the name step. Stored on the
/// profile for our own record keeping only.
const sexChoices = [
  ('Female', '♀️'),
  ('Male', '♂️'),
  ('Non-binary', '🌈'),
  ('Prefer not to say', '🤫'),
];

/// Quirky life-stage "vibe" tiles — stored on the profile as the user's
/// tribe, and the tile's emoji doubles as the avatar (unless the user
/// uploads a photo on the account screen).
const tribeChoices = [
  ('Single and rocking', '🎸'),
  ('Someone special on standby', '💘'),
  ('About to be hitched', '💍'),
  ('Newly formed Tag Team', '🤼'),
  ('Prime Minister of the Household', '🏛️'),
  ('Awaiting a Small Member', '🍼'),
  ('Separated but a Beast', '🦁'),
  ('Family Feud', '🎪'),
  ("Still rolling at mid 30's", '🛹'),
  ('Age is just a Number', '🎂'),
];

/// The vibe's symbol for a stored tribe label, falling back to the neutral
/// face for profiles that somehow predate the vibe list.
String emojiForTribe(String tribe) {
  for (final (label, emoji) in tribeChoices) {
    if (label == tribe) return emoji;
  }
  return '🙂';
}
