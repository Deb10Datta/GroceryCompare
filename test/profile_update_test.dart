import 'package:compare_grocery/blocs/profile_bloc.dart';
import 'package:compare_grocery/data/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

/// In-memory stand-in for hydrated storage so blocs can run in unit tests.
class _FakeStorage implements Storage {
  final _map = <String, dynamic>{};

  @override
  dynamic read(String key) => _map[key];

  @override
  Future<void> write(String key, dynamic value) async => _map[key] = value;

  @override
  Future<void> delete(String key) async => _map.remove(key);

  @override
  Future<void> clear() async => _map.clear();

  @override
  Future<void> close() async {}
}

void main() {
  setUp(() {
    HydratedBloc.storage = _FakeStorage();
  });

  group('ProfileUpdated', () {
    test('replaces the profile', () async {
      final bloc = ProfileBloc();
      bloc.add(const ProfileUpdated(
        UserProfile(name: 'Ananya', tribe: 'Single and rocking'),
      ));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.name, 'Ananya');
      expect(bloc.state.tribe, 'Single and rocking');
      await bloc.close();
    });

    test('an edit can never un-complete onboarding', () async {
      final bloc = ProfileBloc();
      bloc.add(const ProfileUpdated(
        UserProfile(name: 'X', onboardingComplete: false),
      ));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.onboardingComplete, isTrue,
          reason: 'ProfileUpdated must force onboardingComplete to stay true');
      await bloc.close();
    });
  });

  group('UserProfile avatar image', () {
    test('json round-trips the base64 photo', () {
      const profile = UserProfile(name: 'A', avatarImageBase64: 'aGVsbG8=');
      final restored = UserProfile.fromJson(profile.toJson());
      expect(restored.avatarImageBase64, 'aGVsbG8=');
      expect(restored, profile);
    });

    test('copyWith clears the photo without touching other fields', () {
      const profile = UserProfile(
        name: 'A',
        avatarEmoji: '🎸',
        avatarImageBase64: 'aGVsbG8=',
      );
      final cleared = profile.copyWith(avatarImageBase64: '');
      expect(cleared.avatarImageBase64, isEmpty);
      expect(cleared.name, 'A');
      expect(cleared.avatarEmoji, '🎸');
    });
  });
}
