import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/user_role.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/shared.dart';
import '../auth/domain/app_user.dart';
import '../auth/providers/auth_providers.dart';
import '../sankirtan/domain/distribution_entry.dart';
import '../sankirtan/providers/sankirtan_providers.dart';
import 'data/admin_repository.dart';

class DevoteesTab extends ConsumerStatefulWidget {
  const DevoteesTab({super.key});

  @override
  ConsumerState<DevoteesTab> createState() => _DevoteesTabState();
}

class _DevoteesTabState extends ConsumerState<DevoteesTab> {
  String _search = '';
  UserRole? _roleFilter;
  String? _teamFilter;

  String _roleLabel(AppLocalizations l10n, UserRole role) {
    return switch (role) {
      UserRole.devotee => l10n.roleDevotee,
      UserRole.teamLeader => l10n.roleTeamLeader,
      UserRole.admin => l10n.roleAdmin,
    };
  }

  Future<void> _openCreateTeamDialog(List<AppUser> users) async {
    final l10n = AppLocalizations.of(context)!;
    final admin = ref.read(currentUserProvider).asData?.value;
    if (admin == null) return;

    final nameCtrl = TextEditingController();
    String? leaderUid;
    final selectedMembers = <String>{};

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDlgState) {
            return AlertDialog(
              backgroundColor: AppColors.parchmentCard,
              title: Text(l10n.createTeamButton),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: nameCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.teamNameLabel,
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String?>(
                        initialValue: leaderUid,
                        decoration: InputDecoration(
                          labelText: l10n.roleTeamLeader,
                        ),
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text(l10n.noTeamLabel),
                          ),
                          ...users.map(
                            (u) => DropdownMenuItem<String?>(
                              value: u.uid,
                              child: Text(u.name),
                            ),
                          ),
                        ],
                        onChanged: (v) => setDlgState(() => leaderUid = v),
                      ),
                      const SizedBox(height: 12),
                      ...users.map(
                        (u) => CheckboxListTile(
                          dense: true,
                          value: selectedMembers.contains(u.uid),
                          title: Text(u.name),
                          onChanged: (checked) {
                            setDlgState(() {
                              if (checked == true) {
                                selectedMembers.add(u.uid);
                              } else {
                                selectedMembers.remove(u.uid);
                              }
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(l10n.cancelButton),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty) return;
                    await ref.read(adminRepositoryProvider).createTeam(
                          centreId: admin.centreId,
                          name: nameCtrl.text,
                          leaderUid: leaderUid,
                          memberUids: selectedMembers.toList(),
                        );
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: Text(l10n.confirmButton),
                ),
              ],
            );
          },
        );
      },
    );
    nameCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final centre = ref.watch(currentCentreProvider).asData?.value;
    final users = ref.watch(allCentreUsersProvider).asData?.value ?? const [];
    final teams = ref.watch(centreTeamsProvider).asData?.value ?? const [];
    final entries = ref.watch(centreEntriesProvider).asData?.value ?? const [];

    final q = _search.trim().toLowerCase();
    final filtered = users.where((u) {
      if (_roleFilter != null && u.role != _roleFilter) return false;
      if (_teamFilter != null && u.teamId != _teamFilter) return false;
      if (q.isNotEmpty &&
          !u.name.toLowerCase().contains(q) &&
          !u.phone.toLowerCase().contains(q)) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    // Compute team totals from valid entries
    final userTeamMap = {for (final u in users) u.uid: u.teamId};
    final teamTotals = <String, int>{};
    for (final e in entries) {
      if (e.status != EntryStatus.valid) continue;
      final tid = userTeamMap[e.devoteeId];
      if (tid != null && tid.isNotEmpty) {
        teamTotals[tid] = (teamTotals[tid] ?? 0) + e.books;
      }
    }

    return Scaffold(
      body: PaperBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (centre != null) ...[
                SevaCard(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.inviteDevoteesTitle,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            centre.code,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: AppColors.saffronBrown,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          final msg = l10n.inviteMessageTemplate(
                            AppConstants.appName,
                            centre.code,
                          );
                          SharePlus.instance.share(ShareParams(text: msg));
                        },
                        icon: const Icon(Icons.share_rounded, size: 18),
                        label: Text(l10n.shareInviteButton),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              SectionHeader(
                title: l10n.teamsSectionTitle,
                trailing: TextButton.icon(
                  onPressed: () => _openCreateTeamDialog(users),
                  icon: const Icon(Icons.group_add_outlined, size: 18),
                  label: Text(l10n.createTeamButton),
                ),
              ),
              if (teams.isNotEmpty) ...[
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: teams.map((t) {
                      final total = teamTotals[t.name] ?? 0;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('${t.name} ($total)'),
                          selected: _teamFilter == t.name,
                          onSelected: (selected) {
                            setState(
                              () => _teamFilter = selected ? t.name : null,
                            );
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
              const HandDrawnDivider(ornament: DividerOrnament.lotus),
              TextField(
                onChanged: (v) => setState(() => _search = v),
                decoration: InputDecoration(
                  hintText: l10n.searchDevoteeHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text(l10n.allCategories),
                      selected: _roleFilter == null,
                      onSelected: (_) => setState(() => _roleFilter = null),
                    ),
                    const SizedBox(width: 8),
                    ...UserRole.values.map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(_roleLabel(l10n, r)),
                          selected: _roleFilter == r,
                          onSelected: (_) => setState(() => _roleFilter = r),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (filtered.isEmpty)
                EmptyState(message: l10n.emptyTitle)
              else
                ...filtered.map(
                  (u) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SevaCard(
                      padding: const EdgeInsets.all(14),
                      onTap: () =>
                          context.push('${AppRoutes.devoteeDetail}/${u.uid}'),
                      child: Row(
                        children: [
                          GoldRingAvatar(
                            initials: u.initials,
                            imageProvider: u.photoUrl != null
                                ? NetworkImage(u.photoUrl!)
                                : null,
                            size: 46,
                            showGoldRing: u.role == UserRole.admin,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  u.name,
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  [
                                    _roleLabel(l10n, u.role),
                                    if (u.teamId != null &&
                                        u.teamId!.isNotEmpty)
                                      u.teamId!,
                                    if (!u.active) l10n.inactiveBadge,
                                  ].join(' • '),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: u.active
                                            ? AppColors.secondaryText
                                            : AppColors.error,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

