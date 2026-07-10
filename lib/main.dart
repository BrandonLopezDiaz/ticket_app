import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticket_app/application/providers.dart';
import 'package:ticket_app/domain/models/business_settings.dart';
import 'package:ticket_app/data/storage/hive_storage.dart';
import 'package:ticket_app/presentation/app_palette.dart';
import 'package:ticket_app/presentation/screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveStorage.init();
  runApp(const ProviderScope(child: TicketApp()));
}

class TicketApp extends ConsumerWidget {
  const TicketApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(businessSettingsControllerProvider);
    final settings = settingsAsync.valueOrNull ?? BusinessSettings.defaults();
    final themeMode = _themeModeFromString(settings.themeMode);

    return MaterialApp(
      title: 'Ticket App',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('es', 'MX'), Locale('es'), Locale('en')],
      themeMode: themeMode,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      home: const HomeScreen(),
    );
  }

  ThemeMode _themeModeFromString(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: isDark ? AppPalette.darkPrimary : AppPalette.greenPrimary,
      brightness: brightness,
      primary: isDark ? AppPalette.darkPrimary : AppPalette.greenDeep,
      secondary: isDark ? AppPalette.darkBlue : AppPalette.blueAccent,
      tertiary: isDark ? AppPalette.darkOrange : AppPalette.orangeAccent,
      error: AppPalette.redAccent,
      surface: isDark ? AppPalette.darkSurface : AppPalette.creamCard,
      onSurface: isDark ? AppPalette.darkText : AppPalette.charcoal,
      onSurfaceVariant: isDark ? AppPalette.darkTextMuted : AppPalette.muted,
      outline: isDark ? AppPalette.darkBorder : AppPalette.creamBorder,
      outlineVariant: isDark ? AppPalette.darkBorder : AppPalette.creamBorder,
    );

    final roundedMedium = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    final roundedLarge = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(24),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: isDark
          ? AppPalette.darkBackground
          : AppPalette.creamBase,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: isDark ? AppPalette.darkBase : AppPalette.creamBase,
        foregroundColor: isDark ? AppPalette.darkText : AppPalette.charcoal,
        titleTextStyle: TextStyle(
          color: isDark ? AppPalette.darkText : AppPalette.charcoal,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        color: isDark ? AppPalette.darkSurfaceStrong : AppPalette.creamCard,
        elevation: isDark ? 0 : 2,
        shadowColor: AppPalette.charcoal.withValues(
          alpha: isDark ? 0.34 : 0.11,
        ),
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: roundedLarge,
        clipBehavior: Clip.antiAlias,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppPalette.darkBase : Colors.white,
        labelStyle: TextStyle(
          color: isDark ? AppPalette.darkTextMuted : AppPalette.muted,
          fontWeight: FontWeight.w700,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: roundedMedium,
          backgroundColor: isDark ? AppPalette.greenDeep : colorScheme.primary,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: roundedMedium,
          backgroundColor: isDark ? AppPalette.greenDeep : colorScheme.primary,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: roundedMedium,
          foregroundColor: isDark ? AppPalette.darkText : colorScheme.secondary,
          side: BorderSide(color: colorScheme.outlineVariant),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surface,
        shape: roundedLarge,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark
            ? AppPalette.creamElevated
            : AppPalette.charcoal,
        contentTextStyle: TextStyle(
          color: isDark ? AppPalette.charcoal : AppPalette.creamBase,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
