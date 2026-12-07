import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'
    show kIsWeb, LicenseRegistry, LicenseEntryWithLineBreaks;
import 'package:flutter/services.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import 'data/state_store.dart';
import 'domain/app_controller.dart';
import 'ui/app_shell.dart';
import 'ui/core.dart';
import 'ui/detail_screen.dart';
import 'ui/profile_screen.dart';
import 'ui/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Manrope',
    ], await rootBundle.loadString('assets/fonts/Manrope-OFL.txt'));
    yield LicenseEntryWithLineBreaks([
      'Noto Sans KR',
    ], await rootBundle.loadString('assets/fonts/NotoSansKR-OFL.txt'));
  });
  if (kIsWeb) {
    SemanticsBinding.instance.ensureSemantics();
  }
  runApp(const WonmateBootstrap());
}

class WonmateBootstrap extends StatefulWidget {
  const WonmateBootstrap({super.key});
  @override
  State<WonmateBootstrap> createState() => _WonmateBootstrapState();
}

class _WonmateBootstrapState extends State<WonmateBootstrap> {
  final _store = PreferencesStateStore();
  late Future<AppController> _load;
  @override
  void initState() {
    super.initState();
    _load = AppController.load(_store);
  }

  void _retry() => setState(() => _load = AppController.load(_store));
  @override
  Widget build(BuildContext context) => FutureBuilder<AppController>(
    future: _load,
    builder: (context, snapshot) {
      if (snapshot.hasData) return WonmateApp(controller: snapshot.data!);
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'WonMate',
        theme: appTheme(),
        home: Builder(
          builder: (context) => Scaffold(
            appBar: AppBar(title: const Brand()),
            body: SafeArea(
              child: Center(
                child: ContentWidth(
                  width: 580,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: snapshot.hasError
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.folder_off_outlined,
                                size: 38,
                                color: Palette.green,
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'Your plan could not be opened.',
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Existing data has not been removed. Try again, or copy your saved data before starting over.',
                              ),
                              const SizedBox(height: 20),
                              FilledButton(
                                onPressed: _retry,
                                child: const Text('Try again'),
                              ),
                              TextButton(
                                onPressed: () async {
                                  try {
                                    final raw = await _store.recoveryText();
                                    if (context.mounted) {
                                      await copyText(
                                        context,
                                        raw ?? '',
                                        'Saved data copied',
                                      );
                                    }
                                  } catch (_) {
                                    if (context.mounted) {
                                      showFeedback(
                                        context,
                                        'Could not access saved data. Please try again.',
                                      );
                                    }
                                  }
                                },
                                child: const Text('Copy saved data'),
                              ),
                              TextButton(
                                onPressed: () async {
                                  final confirmed = await confirmAction(
                                    context,
                                    title: 'Delete saved data?',
                                    body:
                                        'The current plan and recovery copy on this device will be removed. Copy them first if you need to keep them.',
                                    confirm: 'Delete and start over',
                                    cancel: 'Keep data',
                                  );
                                  if (!confirmed) return;
                                  try {
                                    await _store.clear();
                                    _retry();
                                  } catch (_) {
                                    if (context.mounted) {
                                      showFeedback(
                                        context,
                                        'Could not delete saved data. Try again.',
                                      );
                                    }
                                  }
                                },
                                child: const Text('Start over'),
                              ),
                            ],
                          )
                        : const CircularProgressIndicator(),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class WonmateApp extends StatelessWidget {
  const WonmateApp({super.key, required this.controller, this.openLink});
  final AppController controller;
  final LinkOpener? openLink;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) => MaterialApp(
      title: 'WonMate',
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      locale: Locale(controller.locale),
      supportedLocales: const [Locale('en'), Locale('ko')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: controller.state.profile == null
          ? ProfileScreen(controller: controller)
          : AppShell(
              controller: controller,
              openLink:
                  openLink ??
                  (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
            ),
    ),
  );
}
