// ignore: deprecated_member_use
import 'package:flutter/material.dart';

abstract final class Design {
  static const teal = Color(0xff0f766e),
      ink = Color(0xff0f172a),
      muted = Color(0xff475569),
      navy = Color(0xff111827),
      canvas = Color(0xfff8fafc),
      border = Color(0xffcbd5e1),
      mint = Color(0xffccfbf1),
      error = Color(0xffb91c1c),
      success = Color(0xff15803d),
      warning = Color(0xffb45309);
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0, xl = 24.0, xxl = 32.0;
  static const tablet = 600.0, desktop = 1024.0;
  static final radius = BorderRadius.circular(12),
      control = BorderRadius.circular(8);
  static const label = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.2,
  );

  static ThemeData get theme {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: teal,
        primary: teal,
        onPrimary: Colors.white,
        surface: Colors.white,
        onSurface: ink,
        onSurfaceVariant: muted,
        error: error,
      ),
    );
    return base.copyWith(
      scaffoldBackgroundColor: canvas,
      focusColor: const Color(0x5542beba),
      textTheme: base.textTheme.copyWith(
        headlineLarge: const TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          letterSpacing: -1,
        ),
        headlineMedium: const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.bold,
          letterSpacing: -.6,
        ),
        titleLarge: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        titleMedium: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        bodyMedium: const TextStyle(fontSize: 14, height: 1.5, color: muted),
        labelSmall: label,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: control),
        focusedBorder: OutlineInputBorder(
          borderRadius: control,
          borderSide: const BorderSide(color: teal, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              minimumSize: const Size(48, 48),
              shape: RoundedRectangleBorder(borderRadius: control),
            ).copyWith(
              side: WidgetStateProperty.resolveWith(
                (s) => s.contains(WidgetState.focused)
                    ? const BorderSide(color: navy, width: 3)
                    : null,
              ),
            ),
      ),
    );
  }
}

class Brand extends StatelessWidget {
  final bool compact;
  const Brand({super.key, this.compact = false});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        padding: const EdgeInsets.all(Design.sm),
        decoration: BoxDecoration(
          color: Design.teal,
          borderRadius: Design.control,
        ),
        child: const Icon(Icons.layers_rounded, color: Colors.white),
      ),
      if (!compact) ...[
        const SizedBox(width: Design.md),
        const Flexible(
          child: Text(
            'Stockroom',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: -.5,
            ),
          ),
        ),
      ],
    ],
  );
}
