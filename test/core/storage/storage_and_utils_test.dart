import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:krs_app/core/constants/storage_keys.dart';
import 'package:krs_app/core/storage/local_cache.dart';
import 'package:krs_app/core/storage/token_storage.dart';
import 'package:krs_app/core/utils/date_formatter.dart';
import 'package:krs_app/core/utils/validators.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  group('SecureTokenStorage', () {
    late MockFlutterSecureStorage mockSecureStorage;
    late SecureTokenStorage tokenStorage;

    setUp(() {
      mockSecureStorage = MockFlutterSecureStorage();
      SharedPreferences.setMockInitialValues({});
      tokenStorage = SecureTokenStorage(
        secureStorage: mockSecureStorage,
        prefsProvider: SharedPreferences.getInstance,
      );
    });

    test(
      'migrates legacy SharedPreferences token into FlutterSecureStorage',
      () async {
        SharedPreferences.setMockInitialValues({
          StorageKeys.legacyToken: 'legacy-jwt',
        });
        when(
          () => mockSecureStorage.read(key: StorageKeys.secureAccessToken),
        ).thenAnswer((_) async => null);
        when(
          () => mockSecureStorage.write(
            key: StorageKeys.secureAccessToken,
            value: 'legacy-jwt',
          ),
        ).thenAnswer((_) async {});

        final token = await tokenStorage.getAccessToken();
        final prefs = await SharedPreferences.getInstance();

        expect(token, 'legacy-jwt');
        expect(prefs.getString(StorageKeys.legacyToken), isNull);
        verify(
          () => mockSecureStorage.write(
            key: StorageKeys.secureAccessToken,
            value: 'legacy-jwt',
          ),
        ).called(1);
      },
    );

    test('saveTokens and clearTokens remove legacy plaintext token', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.legacyToken: 'old-token',
      });
      when(
        () => mockSecureStorage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenAnswer((_) async {});
      when(
        () => mockSecureStorage.delete(key: any(named: 'key')),
      ).thenAnswer((_) async {});

      await tokenStorage.saveTokens(
        accessToken: 'new-access',
        refreshToken: 'new-refresh',
      );
      final prefsAfterSave = await SharedPreferences.getInstance();
      expect(prefsAfterSave.containsKey(StorageKeys.legacyToken), isFalse);

      await tokenStorage.clearTokens();
      verify(
        () => mockSecureStorage.delete(key: StorageKeys.secureAccessToken),
      ).called(1);
      verify(
        () => mockSecureStorage.delete(key: StorageKeys.secureRefreshToken),
      ).called(1);
    });
  });

  group('LocalCache', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('writes and reads JSON safely and drops corrupted JSON', () async {
      final cache = LocalCache(prefsProvider: SharedPreferences.getInstance);
      await cache.writeJson('sample', {'count': 42});

      final parsed = await cache.readJson<int>(
        'sample',
        (decoded) => (decoded as Map)['count'] as int,
      );
      expect(parsed, 42);

      await cache.setString('corrupted', '{not-valid-json');
      final corruptedResult = await cache.readJson<int>(
        'corrupted',
        (decoded) => decoded as int,
      );
      expect(corruptedResult, isNull);
      expect(await cache.getString('corrupted'), isNull);
    });
  });

  group('Validators & DateFormatter', () {
    test('validates university emails strictly', () {
      expect(Validators.isValidUniversityEmail('22051234@kiit.ac.in'), isTrue);
      expect(Validators.isValidUniversityEmail('@kiit.ac.in'), isFalse);
      expect(Validators.isValidUniversityEmail('a b@kiit.ac.in'), isFalse);
      expect(Validators.isValidUniversityEmail('user@gmail.com'), isFalse);
    });

    test('validates password strength rules', () {
      expect(Validators.validatePassword(''), isNotNull);
      expect(Validators.validatePassword('Ab1!'), isNotNull);
      expect(Validators.validatePassword('abcdefgh1!'), isNotNull);
      expect(Validators.validatePassword('ABCDEFGH1!'), isNotNull);
      expect(Validators.validatePassword('Abcdefgh!'), isNotNull);
      expect(Validators.validatePassword('Abcdefgh1'), isNotNull);
      expect(Validators.validatePassword('Abcdefgh1!'), isNull);
    });

    test('validates name, roll, phone, and HTTP URLs', () {
      expect(Validators.validateName('A'), isNotNull);
      expect(Validators.validateName('John123'), isNotNull);
      expect(Validators.validateName('Shivam Kumar'), isNull);

      expect(Validators.validateRoll('12345'), isNotNull);
      expect(Validators.validateRoll('2205123'), isNull);

      expect(Validators.validatePhone('12345'), isNotNull);
      expect(Validators.validatePhone('9876543210'), isNull);

      expect(Validators.isValidHttpUrl('https://krs.kiit.ac.in/doc'), isTrue);
      expect(Validators.isValidHttpUrl('ftp://krs.kiit.ac.in/doc'), isFalse);
      expect(Validators.isValidHttpUrl('not a url'), isFalse);
    });

    test('formats dates in API and ISO formats', () {
      final date = DateTime(2026, 3, 5);
      expect(DateFormatter.toApiRangeDate(date), '05/03/2026');
      expect(DateFormatter.toIsoDateOnly(date), '2026-03-05');
    });
  });
}
