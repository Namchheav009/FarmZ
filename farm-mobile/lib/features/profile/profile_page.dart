import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../core/demo/demo_store.dart';
import '../../shared/widgets/farmz_brand.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      FarmZProfileCover(name: context.tr('Demo account')),
      const SizedBox(height: 16),
      Card(
        child: Column(
          children: [
            const FarmLanguageTile(),
            const Divider(height: 1, indent: 56),
            const FarmZAboutTile(),
            const Divider(height: 1, indent: 56),
            ListTile(
              leading: const Icon(CupertinoIcons.arrow_counterclockwise),
              title: Text(context.tr('Reset DEMO data')),
              trailing: const Icon(CupertinoIcons.chevron_forward, size: 15),
              onTap: () {
                store.reset();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(context.tr('Demo data reset'))),
                );
              },
            ),
          ],
        ),
      ),
    ],
  );
}
