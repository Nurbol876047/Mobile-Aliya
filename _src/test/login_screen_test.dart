import 'package:flora_care/core/prefs_repo.dart';
import 'package:flora_care/l10n/l10n.dart';
import 'package:flora_care/state/app_state.dart';
import 'package:flora_care/ui/app.dart';
import 'package:flora_care/ui/screens/login_screen.dart';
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

  testWidgets('shows login screen on launch and enters app with erkanat/erkanat',
      (t) async {
    t.view.physicalSize = const Size(400 * 3, 800 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);

    final state = await buildState(seenOnboarding: true);
    await t.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const FloraCareApp(),
      ),
    );
    await t.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(RootNav), findsNothing);

    // Wrong credentials show error
    await t.enterText(find.byKey(const Key('login_username_field')), 'wrong');
    await t.enterText(find.byKey(const Key('login_password_field')), '1234');
    await t.tap(find.byKey(const Key('login_submit_button')));
    await t.pumpAndSettle();

    expect(find.text(tr('auth.error')), findsOneWidget);
    expect(find.byType(RootNav), findsNothing);

    // Correct credentials navigate into the app
    await t.enterText(find.byKey(const Key('login_username_field')), 'erkanat');
    await t.enterText(find.byKey(const Key('login_password_field')), 'erkanat');
    await t.tap(find.byKey(const Key('login_submit_button')));
    await t.pumpAndSettle();

    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(RootNav), findsOneWidget);
  });
}
