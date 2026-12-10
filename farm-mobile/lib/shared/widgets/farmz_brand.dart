import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';

class FarmZBrand extends StatelessWidget {
  const FarmZBrand({super.key});

  static const name = 'FarmZ';
  static const khmerName = 'ហ្វាមហ្ស៊ី';
  static const tagline = 'From Farm to Market.';
  static const description =
      'Agricultural Marketplace & Digital Payment Platform.';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Image.asset('assets/farmz-mark.png', width: 64, height: 64),
      const SizedBox(height: 8),
      Text(name, style: Theme.of(context).textTheme.headlineSmall),
      const Text(khmerName),
      Text(context.tr(tagline)),
    ],
  );
}

class FarmZMarketBanner extends StatelessWidget {
  const FarmZMarketBanner({super.key});

  @override
  Widget build(BuildContext context) => FarmZCover(
    photo: true,
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                FarmZBrand.name,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.tr(FarmZBrand.tagline),
                style: const TextStyle(color: FarmZCover.foreground),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Image.asset('assets/farmz-mark.png', width: 56, height: 56),
      ],
    ),
  );
}

class FarmZCover extends StatelessWidget {
  const FarmZCover({
    super.key,
    required this.child,
    this.photo = false,
    this.radius = 16,
  });

  static const background = Color(0xff154734);
  static const foreground = Color(0xffedf6ed);

  final Widget child;
  final bool photo;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(radius),
      image: photo
          ? const DecorationImage(
              image: AssetImage('assets/farmz-market-hero.jpg'),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                Color(0x880d2e20),
                BlendMode.srcOver,
              ),
            )
          : null,
    ),
    child: DefaultTextStyle.merge(
      style: const TextStyle(color: foreground),
      child: child,
    ),
  );
}

class FarmZProfileCover extends StatelessWidget {
  const FarmZProfileCover({super.key, required this.name, this.detail});

  final String name;
  final String? detail;

  @override
  Widget build(BuildContext context) => FarmZCover(
    child: Row(
      children: [
        const CircleAvatar(
          radius: 26,
          backgroundColor: FarmZCover.foreground,
          foregroundColor: FarmZCover.background,
          child: Icon(CupertinoIcons.person_fill, size: 23),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (detail != null && detail!.isNotEmpty) Text(detail!),
            ],
          ),
        ),
      ],
    ),
  );
}

class FarmZStatusLabel extends StatelessWidget {
  const FarmZStatusLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: FarmZCover.background,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

ThemeData farmZTheme() {
  const accent = Color(0xff237a45);
  const background = Color(0xfff4f6f1);
  const ink = Color(0xff17241c);
  const divider = Color(0xffe5e7eb);
  final colors = ColorScheme.fromSeed(seedColor: accent).copyWith(
    primary: accent,
    primaryContainer: const Color(0xffe8f5e9),
    onPrimaryContainer: ink,
    surface: Colors.white,
    onSurface: ink,
    onSurfaceVariant: const Color(0xff50625a),
    outlineVariant: divider,
  );
  final corners = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );
  return ThemeData(
    fontFamily: 'Inter',
    fontFamilyFallback: const ['Noto Sans Khmer'],
    colorScheme: colors,
    scaffoldBackgroundColor: background,
    splashFactory: NoSplash.splashFactory,
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      backgroundColor: background,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: ink,
        fontFamily: 'Inter',
        fontFamilyFallback: ['Noto Sans Khmer'],
        fontSize: 17,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: colors.surface,
      margin: EdgeInsets.zero,
      shape: corners.copyWith(side: const BorderSide(color: divider)),
      clipBehavior: Clip.antiAlias,
    ),
    dividerTheme: const DividerThemeData(color: divider, thickness: 1),
    expansionTileTheme: const ExpansionTileThemeData(
      shape: Border(),
      collapsedShape: Border(),
      tilePadding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      childrenPadding: EdgeInsets.fromLTRB(12, 0, 12, 12),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: FarmZCover.background,
    ),
    listTileTheme: const ListTileThemeData(iconColor: accent),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: accent, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    dialogTheme: DialogThemeData(
      shape: corners,
      backgroundColor: colors.surface,
    ),
  );
}

class FarmZAboutTile extends StatelessWidget {
  const FarmZAboutTile({super.key});

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(CupertinoIcons.info),
    trailing: const Icon(CupertinoIcons.chevron_forward, size: 15),
    title: Text(context.tr('About FarmZ')),
    onTap: () => showAboutDialog(
      context: context,
      applicationName: FarmZBrand.name,
      applicationIcon: Image.asset('assets/farmz-mark.png', width: 48),
      children: [
        const Text(FarmZBrand.khmerName),
        Text(context.tr(FarmZBrand.tagline)),
        Text(context.tr(FarmZBrand.description)),
      ],
    ),
  );
}
