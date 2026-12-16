import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/book_counting.dart';
import '../../core/constants/user_role.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/shared.dart';
import '../auth/data/user_repository.dart';
import '../auth/domain/app_user.dart';
import '../auth/providers/auth_providers.dart';
import '../devotee/domain/milestone_badges.dart';
import '../sankirtan/domain/book_issue.dart';
import '../sankirtan/domain/distribution_entry.dart';
import '../sankirtan/providers/sankirtan_providers.dart';
import 'data/admin_repository.dart';

class DevoteeDetailScreen extends ConsumerStatefulWidget {
  const DevoteeDetailScreen({super.key, required this.devoteeUid});

  final String devoteeUid;

  @override
  ConsumerState<DevoteeDetailScreen> createState() =>
      _DevoteeDetailScreenState();
}

class _DevoteeDetailScreenState extends ConsumerState<DevoteeDetailScreen> {
  bool _isBusy = false;

  String _roleLabel(AppLocalizations l10n, UserRole role) {
    return switch (role) {
      UserRole.devotee => l10n.roleDevotee,
      UserRole.teamLeader => l10n.roleTeamLeader,
      UserRole.admin => l10n.roleAdmin,
    };
  }

  Future<void> _updateRole(AppUser target, UserRole newRole) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isBusy = true);
    try {
      await ref.read(userRepositoryProvider).updateMemberRoleAndStatus(
            centreId: target.centreId,
            targetUid: target.uid,
            newRole: newRole,
          );
      if (mounted) showSuccessFeedback(context, l10n.profileSavedMessage);
    } on UserFailure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.code == UserFailureCode.lastAdminProtected
                ? l10n.lastAdminError
                : l10n.errorGeneric,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _toggleActive(AppUser target) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isBusy = true);
    try {
      await ref.read(userRepositoryProvider).updateMemberRoleAndStatus(
            centreId: target.centreId,
            targetUid: target.uid,
            newActive: !target.active,
          );
      if (mounted) showSuccessFeedback(context, l10n.profileSavedMessage);
    } on UserFailure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.code == UserFailureCode.lastAdminProtected
                ? l10n.lastAdminError
                : l10n.errorGeneric,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _editPersonalTarget(AppUser target) async {
    final l10n = AppLocalizations.of(context)!;
    final ctrl = TextEditingController(
      text: target.personalDailyTarget?.toString() ?? '',
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.parchmentCard,
        title: Text(l10n.personalTargetLabel),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: l10n.personalTargetLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancelButton),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.confirmButton),
          ),
        ],
      ),
    );
    if (saved != true) {
      ctrl.dispose();
      return;
    }
    final parsed = int.tryParse(ctrl.text.trim());
    ctrl.dispose();
    await ref.read(adminRepositoryProvider).setPersonalDailyTarget(
          uid: target.uid,
          target: parsed,
        );
    if (mounted) showSuccessFeedback(context, l10n.profileSavedMessage);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final users = ref.watch(allCentreUsersProvider).asData?.value ?? const [];
    final devotee = users.where((u) => u.uid == widget.devoteeUid).firstOrNull;
    final entries = ref.watch(centreEntriesProvider).asData?.value ?? const [];
    final openIssues = ref.watch(openIssuesProvider).asData?.value ?? const [];
    final teams = ref.watch(centreTeamsProvider).asData?.value ?? const [];
    final catalog = ref.watch(centreCatalogProvider).asData?.value ?? const [];
    final marathon = ref.watch(activeMarathonProvider).asData?.value;

    if (devotee == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.devoteesTabTitle)),
        body: PaperBackground(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: EmptyState(message: l10n.emptyTitle),
          ),
        ),
      );
    }

    final catalogById = {for (final b in catalog) b.id: b};
    final nowIst = IstDateHelper.nowIst();
    final todayKey = IstDateHelper.dateKey(nowIst);
    final weekStartKey = IstDateHelper.dateKey(
      nowIst.subtract(Duration(days: nowIst.weekday - 1)),
    );

    var todayBooks = 0;
    var weekBooks = 0;
    var marathonBooks = 0;
    var allTimeBooks = 0;
    var sb = 0;
    var kb = 0;
    var bg = 0;
    var medium = 0;
    var small = 0;

    final devoteeEntries = entries
        .where((e) => e.devoteeId == devotee.uid)
        .toList();

    for (final e in devoteeEntries) {
      if (e.status != EntryStatus.valid) continue;
      allTimeBooks += e.books;
      if (e.dateKey == todayKey) todayBooks += e.books;
      if (e.dateKey.compareTo(weekStartKey) >= 0 &&
          e.dateKey.compareTo(todayKey) <= 0) {
        weekBooks += e.books;
      }
      if (marathon != null &&
          e.dateKey.compareTo(marathon.startDateKey) >= 0 &&
          e.dateKey.compareTo(marathon.endDateKey) <= 0) {
        marathonBooks += e.books;
      }

      final code = catalogById[e.bookId]?.code;
      if (e.category == BookCategory.mahaBig ||
          code == 'sb_canto1' ||
          code == 'sb_set') {
        sb += e.books;
      } else if (code == 'kb') {
        kb += e.books;
      } else if (code == 'bg') {
        bg += e.books;
      } else if (e.category == BookCategory.medium) {
        medium += e.books;
      } else if (e.category == BookCategory.small) {
        small += e.books;
      }
    }

    final devoteeIssues = openIssues
        .where((i) => i.devoteeId == devotee.uid && i.status == IssueStatus.open)
        .toList();
    final localeCode = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(devotee.name)),
      body: PaperBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SevaCard(
                child: Row(
                  children: [
                    GoldRingAvatar(
                      initials: devotee.initials,
                      imageProvider: devotee.photoUrl != null
                          ? NetworkImage(devotee.photoUrl!)
                          : null,
                      size: 62,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            devotee.name,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            devotee.phone,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            children: [
                              Chip(label: Text(_roleLabel(l10n, devotee.role))),
                              Chip(
                                label: Text(
                                  devotee.active
                                      ? l10n.activeBadge
                                      : l10n.inactiveBadge,
                                ),
                              ),
                            ],
                          ),
                          if (MilestoneHelper.earnedMilestones(allTimeBooks)
                              .isNotEmpty) ...[
                            const SizedBox(height: 8),
                            MilestoneLotusBadges(lifetimeBooks: allTimeBooks),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: BigNumberTile(
                      count: '$todayBooks',
                      label: l10n.todayLabel,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: BigNumberTile(
                      count: '$weekBooks',
                      label: l10n.thisWeekLabel,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: BigNumberTile(
                      count: '$marathonBooks',
                      label: l10n.marathonTotalLabel,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: BigNumberTile(
                      count: '$allTimeBooks',
                      label: l10n.allTimeLabel,
                      accentColor: AppColors.tulsiGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SevaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(title: l10n.breakdownTitle),
                    const SizedBox(height: 8),
                    Text(
                      '${l10n.sbShortLabel}: $sb  •  ${l10n.kbShortLabel}: $kb  •  ${l10n.bgShortLabel}: $bg',
                    ),
                    Text(
                      '${l10n.categoryMedium}: $medium  •  ${l10n.categorySmall}: $small',
                    ),
                  ],
                ),
              ),
              const HandDrawnDivider(ornament: DividerOrnament.lotus),
              SevaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<UserRole>(
                      initialValue: devotee.role,
                      decoration: InputDecoration(labelText: l10n.changeRoleLabel),
                      items: UserRole.values
                          .map(
                            (r) => DropdownMenuItem(
                              value: r,
                              child: Text(_roleLabel(l10n, r)),
                            ),
                          )
                          .toList(),
                      onChanged: _isBusy
                          ? null
                          : (r) {
                              if (r != null && r != devotee.role) {
                                _updateRole(devotee, r);
                              }
                            },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      initialValue: teams.any((t) => t.name == devotee.teamId)
                          ? devotee.teamId
                          : null,
                      decoration: InputDecoration(labelText: l10n.assignTeamLabel),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(l10n.noTeamLabel),
                        ),
                        ...teams.map(
                          (t) => DropdownMenuItem<String?>(
                            value: t.name,
                            child: Text(t.name),
                          ),
                        ),
                      ],
                      onChanged: (teamName) {
                        ref.read(adminRepositoryProvider).assignUserTeam(
                              uid: devotee.uid,
                              teamName: teamName,
                            );
                      },
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => _editPersonalTarget(devotee),
                      icon: const Icon(Icons.flag_outlined),
                      label: Text(
                        '${l10n.personalTargetLabel}: ${devotee.personalDailyTarget ?? '—'}',
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _isBusy ? null : () => _toggleActive(devotee),
                      icon: Icon(
                        devotee.active
                            ? Icons.person_off_outlined
                            : Icons.person_add_alt_outlined,
                        color: devotee.active
                            ? AppColors.error
                            : AppColors.tulsiGreen,
                      ),
                      label: Text(
                        devotee.active
                            ? l10n.deactivateButton
                            : l10n.reactivateButton,
                      ),
                    ),
                  ],
                ),
              ),
              if (devoteeIssues.isNotEmpty) ...[
                const HandDrawnDivider(ornament: DividerOrnament.tulsi),
                SectionHeader(title: l10n.issuedLabel),
                const SizedBox(height: 8),
                ...devoteeIssues.map(
                  (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SevaCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              catalogById[i.bookId]
                                      ?.displayNameForLocale(localeCode) ??
                                  i.bookId,
                            ),
                          ),
                          Text('${i.qtyPending}'),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              if (devoteeEntries.isNotEmpty) ...[
                const SizedBox(height: 12),
                SectionHeader(title: l10n.myEntriesTitle),
                const SizedBox(height: 8),
                ...devoteeEntries.take(10).map(
                      (e) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: SevaCard(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${e.dateKey} • ${catalogById[e.bookId]?.displayNameForLocale(localeCode) ?? e.bookId}',
                                ),
                              ),
                              Text('${e.books}'),
                            ],
                          ),
                        ),
                      ),
                    ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

