import 'package:material_ui/material_ui.dart';

import '../generated/l10n.dart';
import '../models/bookmark_section.dart';
import '../services/macos_access_service.dart';
import '../theme/app_theme.dart';
import 'macos_chrome_access_card.dart';
import 'section_brand_icon.dart';

class DisabledSectionView extends StatelessWidget {
  const DisabledSectionView({
    super.key,
    required this.section,
    required this.isChecking,
    required this.onRecheck,
    this.onSwitchAccount,
    this.onImportChrome,
    this.onChooseChromeFolder,
    this.showMacOSChromeAccess = false,
    this.macOSAccessService = const MacOSAccessService(),
    this.diagnosticMessage,
  });

  final BookmarkSection section;
  final bool isChecking;
  final VoidCallback onRecheck;
  final VoidCallback? onSwitchAccount;
  final VoidCallback? onImportChrome;
  final VoidCallback? onChooseChromeFolder;
  final bool showMacOSChromeAccess;
  final MacOSAccessService macOSAccessService;
  final String? diagnosticMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isYouTube = section == BookmarkSection.youtube;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppTheme.accentFor(
                      section,
                    ).withValues(alpha: 0.14),
                    child: SectionBrandIcon(
                      section: section,
                      size: 32,
                      dimmed: true,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    isYouTube
                        ? l10n.sectionDisabledTitleYouTube
                        : l10n.sectionDisabledTitleChrome,
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isYouTube
                        ? l10n.sectionDisabledDescYouTube
                        : l10n.sectionDisabledDescChrome,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (isYouTube) ...<Widget>[
                    const SizedBox(height: 10),
                    Text(
                      l10n.youtubeMultiAccountHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  if (!isYouTube && showMacOSChromeAccess) ...<Widget>[
                    const SizedBox(height: 12),
                    MacOSChromeAccessCard(
                      accessService: macOSAccessService,
                      onChooseFolder: onChooseChromeFolder,
                      busy: isChecking,
                    ),
                  ],
                  if (diagnosticMessage != null &&
                      diagnosticMessage!.trim().isNotEmpty) ...<Widget>[
                    const SizedBox(height: 12),
                    Material(
                      color: colorScheme.errorContainer.withValues(alpha: 0.7),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: SelectableText(
                          diagnosticMessage!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onErrorContainer,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: <Widget>[
                      OutlinedButton.icon(
                        onPressed: isChecking ? null : onRecheck,
                        icon: isChecking
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.refresh),
                        label: Text(l10n.recheckAccount),
                      ),
                      if (isYouTube && onSwitchAccount != null)
                        FilledButton.icon(
                          onPressed: isChecking ? null : onSwitchAccount,
                          icon: const Icon(Icons.switch_account_outlined),
                          label: Text(l10n.switchYouTubeAccount),
                        ),
                      if (!isYouTube && onImportChrome != null)
                        FilledButton.icon(
                          onPressed: onImportChrome,
                          icon: const Icon(Icons.folder_open),
                          label: Text(l10n.importChromeProfile),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
