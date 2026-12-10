import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../core/demo/demo_store.dart';
import '../../shared/widgets/farmz_brand.dart';
import 'profile_widgets.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      FarmZProfileCover(name: context.tr('Demo account')),
      ProfileSection(
        title: context.tr('Account settings'),
        child: Card(
          child: Column(
            children: [
              const FarmLanguageTile(),
              const Divider(height: 1, indent: 56),
              ProfileActionTile(
                icon: CupertinoIcons.arrow_counterclockwise,
                title: context.tr('Reset DEMO data'),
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
      ),
      ProfileSection(
        title: context.tr('Support and information'),
        child: const Card(child: FarmZAboutTile()),
      ),
    ],
  );
}
