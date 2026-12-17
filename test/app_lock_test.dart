import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/app.dart';
import 'package:inventory_app/data/database.dart';
import 'package:inventory_app/data/models.dart';
import 'package:inventory_app/state/app_store.dart';
import 'package:inventory_app/state/biometrics.dart';
import 'package:inventory_app/ui/lock/lock_gate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'helpers.dart';

/// Stands in for the phone's fingerprint and screen lock.
class FakeBiometrics implements Biometrics {
  FakeBiometrics({this.fingerprint = true, this.phoneLock = true, this.accept = true});

  bool fingerprint;
  bool phoneLock;
  bool accept;
  final asked = <bool>[]; // biometricOnly of each prompt

  @override
  Future<bool> available() async => fingerprint;

  @override
  Future<bool> phoneLockAvailable() async => phoneLock;

  @override
  Future<bool> authenticate(String reason, {required bool biometricOnly}) async {
    asked.add(biometricOnly);
    return accept;
  }
}

void main() {
  late AppDatabase db;
  late AppStore store;
  late FakeBiometrics phone;

  setUp(() async {
    db = await openTestDatabase();
    phone = FakeBiometrics();
    store = AppStore(db, biometrics: phone);
    await store.load();
    await store.saveShop(const Shop(name: 'Sri Lakshmi Vessels'));
  });

  tearDown(() => db.close());

  group('PIN', () {
    test('is off until set, and the app opens unlocked', () {
      expect(store.lockEnabled, isFalse);
      expect(store.locked, isFalse);
    });

    test('is stored only as a salted hash', () async {
      await store.setPin('1234');
      final stored = (await store.settings.get('lock_pin'))!;
      expect(stored, isNot(contains('1234')));
      expect(store.checkPin('1234'), isTrue);
      expect(store.checkPin('4321'), isFalse);

      // Same PIN again gets a different salt.
      await store.setPin('1234');
      expect(await store.settings.get('lock_pin'), isNot(stored));
      expect(store.checkPin('1234'), isTrue);
    });

    test('setting it does not lock straight away; the next start does', () async {
      await store.setPin('1234');
      expect(store.locked, isFalse);

      final again = AppStore(db, biometrics: phone);
      await again.load();
      expect(again.lockEnabled, isTrue);
      expect(again.locked, isTrue);
      expect(again.unlockWithPin('0000'), isFalse);
      expect(again.locked, isTrue);
      expect(again.unlockWithPin('1234'), isTrue);
      expect(again.locked, isFalse);
    });

    test('turning the lock off forgets the PIN and fingerprint', () async {
      await store.setPin('1234');
      await store.setFingerprintUnlock(true);
      expect(store.fingerprintUnlock, isTrue);
      await store.turnOffLock();
      expect(store.lockEnabled, isFalse);
      expect(store.fingerprintUnlock, isFalse);
      expect(await store.settings.get('lock_pin'), isNull);
      expect(await store.settings.get('lock_fingerprint'), isNull);
      store.lock();
      expect(store.locked, isFalse, reason: 'nothing to lock with');
    });

    test('is not part of a backup', () async {
      await store.setPin('1234');
      final json = await store.backup.export();
      expect(json, isNot(contains('lock_pin')));
    });

    test('a cancelled fingerprint keeps the app locked', () async {
      await store.setPin('1234');
      store.lock();
      phone.accept = false;
      expect(await store.unlockWithPhone('Unlock', biometricOnly: true), isFalse);
      expect(store.locked, isTrue);
      phone.accept = true;
      expect(await store.unlockWithPhone('Unlock', biometricOnly: true), isTrue);
      expect(store.locked, isFalse);
    });
  });

  group('screens', () {
    Future<void> pumpApp(WidgetTester tester) async {
      // A small 360x640dp phone.
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ChangeNotifierProvider.value(value: store, child: const InventoryApp()));
      await settle(tester);
    }

    Future<void> typePin(WidgetTester tester, String pin) async {
      for (final digit in pin.split('')) {
        await tester.tap(find.bySemanticsLabel(digit));
        await tester.pump();
      }
      await settle(tester);
    }

    testWidgets('lock screen opens the app with the right PIN only', (tester) async {
      await tester.runAsync(() => store.setPin('2580'));
      store.lock();
      await pumpApp(tester);

      expect(find.text('Enter PIN'), findsOneWidget);
      expect(find.text('Sri Lakshmi Vessels'), findsOneWidget);
      expect(find.text('Stock'), findsNothing, reason: 'the app is hidden');
      expect(find.byIcon(Icons.fingerprint), findsNothing);

      await typePin(tester, '1111');
      expect(find.text('Wrong PIN. Try again.'), findsOneWidget);
      expect(store.locked, isTrue);

      await typePin(tester, '2580');
      expect(store.locked, isFalse);
      expect(find.text('Enter PIN'), findsNothing);
      expect(find.text('Stock'), findsWidgets);
    });

    testWidgets('five wrong PINs pause the keypad', (tester) async {
      await tester.runAsync(() => store.setPin('2580'));
      store.lock();
      await pumpApp(tester);
      for (var i = 0; i < 5; i++) {
        await typePin(tester, '1111');
      }
      expect(find.textContaining('Too many wrong tries. Wait'), findsOneWidget);
      // Even the right PIN is ignored while waiting.
      await typePin(tester, '2580');
      expect(store.locked, isTrue);
      await tester.pumpWidget(const SizedBox()); // stops the countdown timer
    });

    testWidgets('fingerprint is offered at once when turned on', (tester) async {
      await tester.runAsync(() async {
        await store.setPin('2580');
        await store.setFingerprintUnlock(true);
      });
      phone.accept = false;
      store.lock();
      await pumpApp(tester);
      expect(phone.asked, [true], reason: 'fingerprint only, prompted on open');
      expect(store.locked, isTrue);

      phone.accept = true;
      await tester.tap(find.byIcon(Icons.fingerprint));
      await settle(tester);
      expect(store.locked, isFalse);
    });

    testWidgets('forgot PIN falls back to the phone screen lock', (tester) async {
      await tester.runAsync(() => store.setPin('2580'));
      store.lock();
      phone.phoneLock = false;
      await pumpApp(tester);
      await tester.tap(find.text('Forgot PIN'));
      await settle(tester);
      expect(find.textContaining('no screen lock'), findsOneWidget);
      expect(store.locked, isTrue);

      phone.phoneLock = true;
      await tester.tap(find.text('Forgot PIN'));
      await settle(tester);
      expect(phone.asked, [false], reason: 'phone PIN or pattern allowed');
      expect(store.locked, isFalse);
    });

    testWidgets('locks again after some time in the background', (tester) async {
      await tester.runAsync(() => store.setPin('2580'));
      await pumpApp(tester);
      expect(store.locked, isFalse);

      Future<void> background() async {
        for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
          tester.binding.handleAppLifecycleStateChanged(state);
        }
        for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
          tester.binding.handleAppLifecycleStateChanged(state);
        }
        await settle(tester);
      }

      // A quick trip out (sharing a bill) does not lock.
      await background();
      expect(store.locked, isFalse);

      LockGate.grace = Duration.zero;
      addTearDown(() => LockGate.grace = const Duration(minutes: 1));
      await background();
      expect(store.locked, isTrue);
      expect(find.text('Enter PIN'), findsOneWidget);
    });

    testWidgets('lock screens fit in Tamil', (tester) async {
      await tester.runAsync(() async {
        await store.setLanguage('ta');
        await store.setPin('2580');
        await store.setFingerprintUnlock(true);
      });
      phone.accept = false;
      store.lock();
      await pumpApp(tester);
      expect(find.text('PIN-ஐ உள்ளிடவும்'), findsOneWidget);
      for (var i = 0; i < 5; i++) {
        await typePin(tester, '1111');
      }
      expect(find.textContaining('விநாடிகள்'), findsOneWidget);
      await tester.tap(find.text('PIN மறந்துவிட்டது'));
      await settle(tester);
      expect(store.locked, isTrue, reason: 'the phone prompt was cancelled');
      phone.accept = true;
      await tester.tap(find.byIcon(Icons.fingerprint));
      await settle(tester);
      expect(store.locked, isFalse);

      await tester.tap(find.text('மேலும்'));
      await settle(tester);
      await tester.scrollUntilVisible(find.text('செயலி பூட்டு'), 150, scrollable: find.byType(Scrollable).last);
      await settle(tester);
      await tester.tap(find.text('செயலி பூட்டு'));
      await settle(tester);
      expect(find.text('PIN-ஐ மாற்று'), findsOneWidget);
      await tester.tap(find.text('PIN-ஐ மாற்று'));
      await settle(tester);
      expect(find.text('தற்போதைய PIN-ஐ உள்ளிடவும்'), findsOneWidget);
    });

    testWidgets('set up, change and turn off the lock from More', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('More'));
      await settle(tester);
      await tester.scrollUntilVisible(find.text('App lock'), 150, scrollable: find.byType(Scrollable).last);
      await settle(tester);
      expect(find.text('Off: anyone with this phone can open the app'), findsOneWidget);
      await tester.tap(find.text('App lock'));
      await settle(tester);

      // Turn on: choose a PIN, mistype the second time, then get it right.
      await tester.tap(find.text('Lock the app with a PIN'));
      await settle(tester);
      expect(find.text('Choose a 4-digit PIN'), findsOneWidget);
      await typePin(tester, '1357');
      expect(find.text('Enter the same PIN again'), findsOneWidget);
      await typePin(tester, '1358');
      expect(find.text('The PINs did not match. Try again.'), findsOneWidget);
      expect(find.text('Choose a 4-digit PIN'), findsOneWidget);
      await typePin(tester, '1357');
      await typePin(tester, '1357');
      expect(find.text('App lock is on'), findsOneWidget);
      expect(store.lockEnabled, isTrue);
      expect(store.checkPin('1357'), isTrue);
      expect(store.locked, isFalse, reason: 'no lock right after setting it');
      expect(find.text('Change PIN'), findsOneWidget);
      expect(find.text('Uses the fingerprints saved on this phone.'), findsOneWidget);

      // Fingerprint: checked once before it is turned on.
      await tester.tap(find.text('Unlock with fingerprint'));
      await settle(tester);
      expect(phone.asked, [true]);
      expect(store.fingerprintUnlock, isTrue);

      // Change PIN needs the current one.
      await tester.tap(find.text('Change PIN'));
      await settle(tester);
      await typePin(tester, '0000');
      expect(find.text('Wrong PIN. Try again.'), findsOneWidget);
      await typePin(tester, '1357');
      await typePin(tester, '2468');
      await typePin(tester, '2468');
      expect(find.text('PIN changed'), findsOneWidget);
      expect(store.checkPin('2468'), isTrue);

      // Turning off needs the PIN too.
      await tester.tap(find.text('Lock the app with a PIN'));
      await settle(tester);
      expect(find.text('Enter your current PIN'), findsOneWidget);
      await typePin(tester, '2468');
      expect(find.text('App lock is off'), findsOneWidget);
      expect(store.lockEnabled, isFalse);
      expect(find.text('Change PIN'), findsNothing);
    });
  });
}

/// Lets real database futures complete, then settles animations.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
}
