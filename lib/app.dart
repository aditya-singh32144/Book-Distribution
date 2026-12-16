import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/locale_provider.dart';
import 'core/notifications/push_notification_service.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/domain/app_user.dart';
import 'features/auth/providers/auth_providers.dart';
import 'l10n/app_localizations.dart';

class BookDistributionApp extends ConsumerWidget {
  const BookDistributionApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final router = ref.watch(appRouterProvider);

    ref.listen<AsyncValue<AuthSession?>>(authStateProvider, (_, next) {
      final session = next.asData?.value;
      if (session != null) {
        final push = ref.read(pushNotificationServiceProvider);
        push.initialize();
        push.syncTokenForUser(session.uid);
      }
    });

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      theme: buildAppLightTheme(),
      themeMode: ThemeMode.light,
      locale: locale,
      supportedLocales: AppLocales.supported,
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: router,
    );
  }
}

