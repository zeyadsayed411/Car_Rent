import 'package:material_ui/material_ui.dart';

import 'app_locale_controller.dart';
import '../../l10n/app_localizations.dart';

class LocaleSwitcher extends StatelessWidget {
  const LocaleSwitcher({super.key});

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    tooltip: AppLocalizations.of(context).language,
    initialValue: AppLocaleController.locale.value.languageCode,
    onSelected: AppLocaleController.setLanguage,
    itemBuilder: (context) => const [
      PopupMenuItem(value: 'en', child: Text('English')),
      PopupMenuItem(value: 'ar', child: Text('العربية')),
    ],
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.language, size: 19),
          const SizedBox(width: 5),
          Text(
            AppLocaleController.locale.value.languageCode == 'ar' ? 'ع' : 'EN',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    ),
  );
}
