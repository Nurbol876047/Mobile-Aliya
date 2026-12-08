import 'dart:io';

import 'package:flora_care/core/prefs_repo.dart';
import 'package:flora_care/data/catalog.dart';
import 'package:flora_care/l10n/l10n.dart';
import 'package:flora_care/state/app_state.dart';
import 'package:flora_care/ui/app.dart';
import 'package:flora_care/ui/screens/login_screen.dart';
import 'package:flora_care/ui/screens/onboarding_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => L10n.current = Lang.kk);

  Future<AppState> buildState({bool seenOnboarding = true}) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'seen_onboarding': seenOnboarding,
    });
    final state = AppState(PrefsRepo());
    await state.init();
    return state;
  }

  test('checkCredentials accepts only erkanat / erkanat', () {
    expect(AppState.checkCredentials('erkanat', 'erkanat'), isTrue);
    expect(AppState.checkCredentials('  erkanat  ', 'erkanat'), isTrue);
    expect(AppState.checkCredentials('erkanat', 'wrong'), isFalse);
    expect(AppState.checkCredentials('admin', 'erkanat'), isFalse);
    expect(AppState.checkCredentials('', ''), isFalse);
  });

  test('catalog contains Red Book and Kyzylorda native plants with photos', () {
    final redBook =
        catalog.where((c) => c.category == CatalogCategory.redBook).toList();
    final kyzylorda =
        catalog.where((c) => c.category == CatalogCategory.native).toList();
    expect(redBook.length, greaterThanOrEqualTo(7));
    expect(kyzylorda.length, greaterThanOrEqualTo(11));

    for (final p in [...redBook, ...kyzylorda]) {
      expect(p.image, isNotNull, reason: p.id);
      expect(File(p.image!).existsSync(), isTrue, reason: p.image);
    }
  });

  testWidgets(
      'first launch shows animated QUNAR intro, then login screen, then home',
      (t) async {
    t.view.physicalSize = const Size(400 * 3, 800 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);

    final state = await buildState(seenOnboarding: false);
    await t.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const FloraCareApp(),
      ),
    );
    await t.pumpAndSettle();

    // 1. Animated cartoon intro appears first with QUNAR branding
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('QUNAR'), findsWidgets);
    expect(find.text(tr('onb.t1')), findsOneWidget);

    // Step through slides to LoginScreen
    for (var i = 0; i < 4; i++) {
      await t.tap(find.byKey(const Key('onboarding_next_button')));
      await t.pumpAndSettle();
    }

    // 2. Login screen appears after finishing intro
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(RootNav), findsNothing);

    // Wrong credentials show error
    await t.enterText(find.byKey(const Key('login_username_field')), 'wrong');
    await t.enterText(find.byKey(const Key('login_password_field')), '1234');
    await t.tap(find.byKey(const Key('login_submit_button')));
    await t.pumpAndSettle();

    expect(find.text(tr('auth.error')), findsOneWidget);
    expect(find.byType(RootNav), findsNothing);

    // 3. Correct credentials navigate into the main QUNAR app
    await t.enterText(find.byKey(const Key('login_username_field')), 'erkanat');
    await t.enterText(find.byKey(const Key('login_password_field')), 'erkanat');
    await t.tap(find.byKey(const Key('login_submit_button')));
    await t.pumpAndSettle();

    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(RootNav), findsOneWidget);

    // 4. Open Plants tab and verify Grid / List view switcher buttons work
    await t.tap(find.text(tr('nav.plants')));
    await t.pumpAndSettle();

    expect(find.byKey(const Key('view_mode_grid')), findsOneWidget);
    expect(find.byKey(const Key('view_mode_list')), findsOneWidget);

    await t.tap(find.byKey(const Key('view_mode_list')));
    await t.pumpAndSettle();
    expect(state.gridView, isFalse);

    await t.tap(find.byKey(const Key('view_mode_grid')));
    await t.pumpAndSettle();
    expect(state.gridView, isTrue);
  });
}
