import 'package:material_ui/material_ui.dart';

import '../core/logic.dart';

class C {
  // Жарық тақырып
  static const bg = Color(0xFFF5F8F3);
  static const card = Color(0xFFFFFFFF);
  static const surface2 = Color(0xFFEDF3EB);
  static const line = Color(0xFFE3EAE0);
  static const text = Color(0xFF142018);
  static const muted = Color(0xFF56685A);

  static const green = Color(0xFF2F6B4C);        // негізгі жасыл
  static const greenInk = Color(0xFF1A432F);     // қою жасыл (мәтін)
  static const greenSoft = Color(0xFFDEEFE4);    // ашық жасыл фон
  static const greenBright = Color(0xFF49946B);

  static const amber = Color(0xFFE0A42A);
  static const amberSoft = Color(0xFFFBF1DA);
  static const amberInk = Color(0xFF8A6512);

  static const clay = Color(0xFFBE6A4C);
  static const claySoft = Color(0xFFF9E5DC);
  static const clayInk = Color(0xFF8C4728);

  // Қызыл кітап түстері
  static const ruby = Color(0xFFC63637);
  static const rubySoft = Color(0xFFFCE6E6);
  static const rubyInk = Color(0xFF8E1D1E);
  static const rubySoftDark = Color(0xFF3E1C1E);
  static const rubyInkDark = Color(0xFFFF9E9E);

  // Қараңғы тақырып
  static const bgDark = Color(0xFF121711);
  static const cardDark = Color(0xFF1B211B);
  static const surface2Dark = Color(0xFF232C23);
  static const lineDark = Color(0xFF2C362D);
  static const textDark = Color(0xFFEFF5ED);
  static const mutedDark = Color(0xFFA6B6A8);
  static const greenDarkTheme = Color(0xFF5FA87C);
  static const greenSoftDark = Color(0xFF24392C);
  static const amberSoftDark = Color(0xFF3A2F17);
  static const amberInkDark = Color(0xFFF0C96A);
  static const claySoftDark = Color(0xFF3A271E);
  static const clayInkDark = Color(0xFFE8A98A);

  // Ескі атаулармен үйлесімділік
  static const greenDark = greenInk;
  static const greenLight = greenSoft;
  static const beige = surface2;
  static const warn = amber;
  static const warnBg = amberSoft;
  static const danger = clay;
  static const dangerBg = claySoft;
}

/// Қараңғы режимде түстерді ауыстыру.
Color onSurfaceMuted(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? C.mutedDark : C.muted;

Color statusColor(String status) => switch (status) {
      kHealthy => C.greenInk,
      kWarning => C.amberInk,
      kCritical => C.clayInk,
      _ => C.muted,
    };

Color statusBg(String status) => switch (status) {
      kHealthy => C.greenSoft,
      kWarning => C.amberSoft,
      kCritical => C.claySoft,
      _ => C.surface2,
    };

Color barColor(String status) => switch (status) {
      kHealthy => C.greenBright,
      kWarning => C.amber,
      kCritical => C.clay,
      _ => C.muted,
    };

TextTheme _buildBoldTextTheme(Color onSurface) {
  final base = Typography.material2021().black.apply(
        bodyColor: onSurface,
        displayColor: onSurface,
      );
  return base.copyWith(
    displayLarge: base.displayLarge?.copyWith(fontWeight: FontWeight.w900),
    displayMedium: base.displayMedium?.copyWith(fontWeight: FontWeight.w900),
    displaySmall: base.displaySmall?.copyWith(fontWeight: FontWeight.w900),
    headlineLarge: base.headlineLarge?.copyWith(fontWeight: FontWeight.w900),
    headlineMedium: base.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
    headlineSmall: base.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
    titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w800),
    titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w700),
    bodyLarge: base.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
    bodyMedium: base.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
    bodySmall: base.bodySmall?.copyWith(fontWeight: FontWeight.w600),
    labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w800),
    labelMedium: base.labelMedium?.copyWith(fontWeight: FontWeight.w700),
    labelSmall: base.labelSmall?.copyWith(fontWeight: FontWeight.w700),
  );
}

ThemeData buildTheme({required bool dark}) {
  final surface = dark ? C.cardDark : C.card;
  final border = dark ? C.lineDark : C.line;
  final onSurface = dark ? C.textDark : C.text;
  final primary = dark ? C.greenDarkTheme : C.green;

  final scheme = ColorScheme.fromSeed(
    seedColor: C.green,
    brightness: dark ? Brightness.dark : Brightness.light,
  ).copyWith(
    primary: primary,
    surface: dark ? C.bgDark : C.bg,
    onSurface: onSurface,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? C.bgDark : C.bg,
    splashFactory: InkSparkle.splashFactory,
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: border),
      ),
    ),
    dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? C.bgDark : C.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: onSurface,
        fontSize: 21,
        fontWeight: FontWeight.w900,
        letterSpacing: -.4,
      ),
      iconTheme: IconThemeData(color: onSurface),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: dark ? C.greenSoftDark : C.greenSoft,
      indicatorShape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      height: 72,
      elevation: 0,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w800
              : FontWeight.w700,
          color: states.contains(WidgetState.selected)
              ? (dark ? C.textDark : C.greenInk)
              : (dark ? C.mutedDark : C.muted),
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 22,
          color: states.contains(WidgetState.selected)
              ? primary
              : (dark ? C.mutedDark : C.muted),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      hintStyle: TextStyle(
        color: dark ? C.mutedDark : C.muted,
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
      ),
      labelStyle: TextStyle(
        color: dark ? C.textDark : C.greenInk,
        fontWeight: FontWeight.w700,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: C.greenBright, width: 1.8),
      ),
      counterStyle: TextStyle(
        color: dark ? C.mutedDark : C.muted,
        fontWeight: FontWeight.w600,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: dark ? const Color(0xFF0E1A12) : Colors.white,
        minimumSize: const Size.fromHeight(52),
        textStyle: const TextStyle(
            fontSize: 15.5, fontWeight: FontWeight.w800, letterSpacing: -.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        foregroundColor: dark ? C.textDark : C.greenInk,
        backgroundColor: dark ? C.greenSoftDark : C.greenSoft,
        side: BorderSide.none,
        textStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: surface,
      selectedColor: primary,
      side: BorderSide(color: border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      labelStyle: TextStyle(
        color: dark ? C.mutedDark : C.muted,
        fontWeight: FontWeight.w700,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: dark ? C.greenDarkTheme : C.greenInk,
      contentTextStyle: TextStyle(
        color: dark ? const Color(0xFF0E1A12) : Colors.white,
        fontWeight: FontWeight.w700,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      titleTextStyle: TextStyle(
        color: onSurface,
        fontSize: 19,
        fontWeight: FontWeight.w800,
      ),
      contentTextStyle: TextStyle(
        color: onSurface,
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    listTileTheme: ListTileThemeData(
      titleTextStyle: TextStyle(
          fontSize: 15, fontWeight: FontWeight.w700, color: onSurface),
      subtitleTextStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: dark ? C.mutedDark : C.muted),
    ),
    textTheme: _buildBoldTextTheme(onSurface),
  );
}
