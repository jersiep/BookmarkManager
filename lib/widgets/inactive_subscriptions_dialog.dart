import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../generated/l10n.dart';
import '../models/youtube_subscription.dart';
import '../providers/bookmark_provider.dart';
import '../utils/date_format_utils.dart';

class InactiveSubscriptionsDialog extends StatefulWidget {
  const InactiveSubscriptionsDialog({super.key, required this.isDemo});

  final bool isDemo;

  static Future<int?> show(BuildContext context, {required bool isDemo}) {
    return showDialog<int>(
      context: context,
      builder: (context) => InactiveSubscriptionsDialog(isDemo: isDemo),
    );
  }

  @override
  State<InactiveSubscriptionsDialog> createState() =>
      _InactiveSubscriptionsDialogState();
}

class _InactiveSubscriptionsDialogState
    extends State<InactiveSubscriptionsDialog> {
  static const List<int> _presetMonths = <int>[3, 6, 12, 24, 36];

  late final TextEditingController _monthsController;

  int _minMonths = 12;
  bool _loading = true;
  bool _unsubscribing = false;
  int _checkedCount = 0;
  int _totalCount = 0;
  int _unsubscribeDone = 0;
  int _unsubscribeTotal = 0;
  String? _error;

  List<YouTubeSubscription> _allSubscriptions = <YouTubeSubscription>[];
  List<YouTubeSubscription> _inactiveSubscriptions = <YouTubeSubscription>[];
  final Set<String> _selectedSubIds = <String>{};

  @override
  void initState() {
    super.initState();
    _monthsController = TextEditingController(text: '$_minMonths');
    _scanSubscriptions();
  }

  @override
  void dispose() {
    _monthsController.dispose();
    super.dispose();
  }

  Future<void> _scanSubscriptions() async {
    setState(() {
      _loading = true;
      _error = null;
      _checkedCount = 0;
      _totalCount = 0;
    });
    try {
      final list = await context
          .read<BookmarkProvider>()
          .loadYouTubeSubscriptions(
            isDemo: widget.isDemo,
            onProgress: (checked, total) {
              if (!mounted) return;
              setState(() {
                _checkedCount = checked;
                _totalCount = total;
              });
            },
          );
      if (!mounted) return;
      _allSubscriptions = list;
      _recomputeInactive(selectAllMatches: true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _recomputeInactive({required bool selectAllMatches}) {
    final cutoff = YouTubeSubscription.cutoffForMonths(_minMonths);
    final inactive =
        _allSubscriptions.where((s) => s.isInactiveBefore(cutoff)).toList()
          ..sort((a, b) {
            final aDate = a.lastUploadAt;
            final bDate = b.lastUploadAt;
            if (aDate == null && bDate == null) {
              return a.channelTitle.compareTo(b.channelTitle);
            }
            if (aDate == null) return -1;
            if (bDate == null) return 1;
            return aDate.compareTo(bDate);
          });

    setState(() {
      _inactiveSubscriptions = inactive;
      if (selectAllMatches) {
        _selectedSubIds
          ..clear()
          ..addAll(inactive.map((s) => s.subscriptionId));
      } else {
        final valid = inactive.map((s) => s.subscriptionId).toSet();
        _selectedSubIds.removeWhere((id) => !valid.contains(id));
      }
    });
  }

  void _setMinMonths(int months, {required bool syncTextField}) {
    final clamped = months.clamp(1, 120);
    if (syncTextField) {
      _monthsController.value = TextEditingValue(
        text: '$clamped',
        selection: TextSelection.collapsed(offset: '$clamped'.length),
      );
    }
    if (clamped == _minMonths) return;
    _minMonths = clamped;
    _recomputeInactive(selectAllMatches: true);
  }

  Future<void> _openChannel(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _unsubscribeSelected() async {
    final targets = _inactiveSubscriptions
        .where((s) => _selectedSubIds.contains(s.subscriptionId))
        .toList();
    if (targets.isEmpty) return;

    setState(() {
      _unsubscribing = true;
      _error = null;
      _unsubscribeDone = 0;
      _unsubscribeTotal = targets.length;
    });

    try {
      final result = await context
          .read<BookmarkProvider>()
          .unsubscribeYouTubeChannels(
            isDemo: widget.isDemo,
            subscriptions: targets,
            onProgress: (done, total) {
              if (!mounted) return;
              setState(() {
                _unsubscribeDone = done;
                _unsubscribeTotal = total;
              });
            },
          );
      if (!mounted) return;
      if (result.errors.isNotEmpty) {
        setState(() {
          _error = result.errors.take(3).join('\n');
          _allSubscriptions = _allSubscriptions
              .where(
                (s) =>
                    !_selectedSubIds.contains(s.subscriptionId) ||
                    result.errors.any((e) => e.startsWith(s.channelTitle)),
              )
              .toList();
          _recomputeInactive(selectAllMatches: false);
        });
      } else {
        Navigator.of(context).pop(result.removed);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) {
        setState(() => _unsubscribing = false);
      }
    }
  }

  String _presetLabel(S l10n, int months) {
    if (months >= 12 && months % 12 == 0) {
      return l10n.inactiveSubsPresetYears(months ~/ 12);
    }
    return l10n.inactiveSubsPresetMonths(months);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final busy = _loading || _unsubscribing;

    return AlertDialog(
      title: Text(l10n.inactiveSubsDialogTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (!widget.isDemo) ...[
                Text(
                  l10n.inactiveSubsImmediate,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
              ],
              Text(
                l10n.inactiveSubsMinPeriodLabel,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  for (final m in _presetMonths)
                    ChoiceChip(
                      label: Text(_presetLabel(l10n, m)),
                      selected: _minMonths == m,
                      onSelected: busy
                          ? null
                          : (_) => _setMinMonths(m, syncTextField: true),
                    ),
                  SizedBox(
                    width: 112,
                    child: TextField(
                      controller: _monthsController,
                      enabled: !busy,
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: InputDecoration(
                        isDense: true,
                        labelText: l10n.inactiveSubsCustomMonthsLabel,
                        suffixText: l10n.inactiveSubsMonthsUnit,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                      ),
                      onChanged: (value) {
                        final parsed = int.tryParse(value.trim());
                        if (parsed != null && parsed >= 1) {
                          _setMinMonths(parsed, syncTextField: false);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_loading) ...<Widget>[
                LinearProgressIndicator(
                  value: _totalCount > 0 ? _checkedCount / _totalCount : null,
                ),
                const SizedBox(height: 8),
                Text(
                  _totalCount > 0
                      ? l10n.inactiveSubsScanning(_checkedCount, _totalCount)
                      : l10n.inactiveSubsLoading,
                  style: theme.textTheme.bodySmall,
                ),
              ] else if (_unsubscribing) ...<Widget>[
                LinearProgressIndicator(
                  value: _unsubscribeTotal > 0
                      ? _unsubscribeDone / _unsubscribeTotal
                      : null,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.inactiveSubsUnsubscribing(
                    _unsubscribeDone,
                    _unsubscribeTotal,
                  ),
                  style: theme.textTheme.bodySmall,
                ),
              ] else ...<Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      l10n.inactiveSubsSummary(
                        _inactiveSubscriptions.length,
                        _allSubscriptions.length,
                      ),
                      style: theme.textTheme.labelLarge,
                    ),
                    if (_inactiveSubscriptions.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          TextButton(
                            onPressed: () => setState(() {
                              _selectedSubIds
                                ..clear()
                                ..addAll(
                                  _inactiveSubscriptions.map(
                                    (s) => s.subscriptionId,
                                  ),
                                );
                            }),
                            child: Text(l10n.selectAll),
                          ),
                          TextButton(
                            onPressed: () =>
                                setState(() => _selectedSubIds.clear()),
                            child: Text(l10n.clearSelection),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_inactiveSubscriptions.isEmpty && _error == null)
                  Material(
                    color: colorScheme.secondaryContainer.withValues(
                      alpha: 0.45,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        l10n.inactiveSubsNoneFound,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  )
                else if (_inactiveSubscriptions.isNotEmpty)
                  Container(
                    constraints: const BoxConstraints(maxHeight: 260),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: colorScheme.outlineVariant.withValues(
                          alpha: 0.6,
                        ),
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          for (final sub in _inactiveSubscriptions)
                            _SubscriptionRow(
                              subscription: sub,
                              locale: locale,
                              selected: _selectedSubIds.contains(
                                sub.subscriptionId,
                              ),
                              onToggle: (next) {
                                setState(() {
                                  if (next == true) {
                                    _selectedSubIds.add(sub.subscriptionId);
                                  } else {
                                    _selectedSubIds.remove(sub.subscriptionId);
                                  }
                                });
                              },
                              onOpenChannel: () => _openChannel(sub.channelUrl),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
              if (_error != null) ...<Widget>[
                const SizedBox(height: 10),
                Material(
                  color: colorScheme.errorContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            _error!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                        if (!busy)
                          TextButton(
                            onPressed: _scanSubscriptions,
                            child: Text(l10n.recheckAccount),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: busy ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: !busy && _selectedSubIds.isNotEmpty
              ? _unsubscribeSelected
              : null,
          child: Text(
            l10n.inactiveSubsUnsubscribeButton(_selectedSubIds.length),
          ),
        ),
      ],
    );
  }
}

class _SubscriptionRow extends StatelessWidget {
  const _SubscriptionRow({
    required this.subscription,
    required this.locale,
    required this.selected,
    required this.onToggle,
    required this.onOpenChannel,
  });

  final YouTubeSubscription subscription;
  final String locale;
  final bool selected;
  final ValueChanged<bool?> onToggle;
  final VoidCallback onOpenChannel;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final lastText = subscription.lastUploadAt != null
        ? l10n.inactiveSubsLastUpload(
            DateFormatUtils.formatShortDate(subscription.lastUploadAt!, locale),
          )
        : l10n.inactiveSubsNoUploads;
    final subLine =
        (subscription.lastVideoTitle != null &&
            subscription.lastVideoTitle!.isNotEmpty)
        ? '$lastText • ${subscription.lastVideoTitle}'
        : lastText;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Row(
        children: <Widget>[
          Checkbox(
            value: selected,
            onChanged: onToggle,
            visualDensity: VisualDensity.compact,
          ),
          CircleAvatar(
            radius: 16,
            backgroundColor: colorScheme.primaryContainer,
            backgroundImage: subscription.thumbnailUrl != null
                ? NetworkImage(subscription.thumbnailUrl!)
                : null,
            child: subscription.thumbnailUrl == null
                ? Text(
                    subscription.channelTitle.isNotEmpty
                        ? subscription.channelTitle[0].toUpperCase()
                        : '?',
                    style: theme.textTheme.labelMedium,
                  )
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => onToggle(!selected),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      subscription.channelTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      subLine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.inactiveSubsOpenChannelTooltip,
            icon: const Icon(Icons.open_in_new, size: 18),
            onPressed: onOpenChannel,
          ),
        ],
      ),
    );
  }
}
