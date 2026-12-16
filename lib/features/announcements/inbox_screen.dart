import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/user_role.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/shared.dart';
import '../admin/data/admin_repository.dart';
import '../auth/providers/auth_providers.dart';
import '../sankirtan/providers/sankirtan_providers.dart';
import 'data/announcement_repository.dart';
import 'domain/announcement.dart';

class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});

  Future<void> _openComposeSheet(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final admin = ref.read(currentUserProvider).asData?.value;
    if (admin == null) return;

    final teams = ref.read(centreTeamsProvider).asData?.value ?? const [];
    final users = ref.read(centreUsersProvider).asData?.value ?? const [];

    final titleCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    var audience = AnnouncementAudience.all;
    String? selectedTeam = teams.isNotEmpty ? teams.first.name : null;
    final selectedUids = <String>{};

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.parchmentCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionHeader(title: l10n.newAnnouncementTitle),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.announcementTitleLabel,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: msgCtrl,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: l10n.announcementMessageLabel,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: Text(l10n.audienceAll),
                          selected: audience == AnnouncementAudience.all,
                          onSelected: (_) => setSheetState(
                            () => audience = AnnouncementAudience.all,
                          ),
                        ),
                        ChoiceChip(
                          label: Text(l10n.audienceTeam),
                          selected: audience == AnnouncementAudience.team,
                          onSelected: (_) => setSheetState(
                            () => audience = AnnouncementAudience.team,
                          ),
                        ),
                        ChoiceChip(
                          label: Text(l10n.audienceSelected),
                          selected: audience == AnnouncementAudience.selected,
                          onSelected: (_) => setSheetState(
                            () => audience = AnnouncementAudience.selected,
                          ),
                        ),
                      ],
                    ),
                    if (audience == AnnouncementAudience.team &&
                        teams.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: selectedTeam,
                        decoration: InputDecoration(labelText: l10n.assignTeamLabel),
                        items: teams
                            .map(
                              (t) => DropdownMenuItem(
                                value: t.name,
                                child: Text(t.name),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setSheetState(() => selectedTeam = v),
                      ),
                    ],
                    if (audience == AnnouncementAudience.selected) ...[
                      const SizedBox(height: 8),
                      ...users.map(
                        (u) => CheckboxListTile(
                          dense: true,
                          value: selectedUids.contains(u.uid),
                          title: Text(u.name),
                          onChanged: (checked) {
                            setSheetState(() {
                              if (checked == true) {
                                selectedUids.add(u.uid);
                              } else {
                                selectedUids.remove(u.uid);
                              }
                            });
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    PrimaryButton(
                      label: l10n.sendAnnouncementButton,
                      onPressed: () async {
                        if (titleCtrl.text.trim().isEmpty ||
                            msgCtrl.text.trim().isEmpty) {
                          return;
                        }
                        await ref
                            .read(announcementRepositoryProvider)
                            .createAnnouncement(
                              centreId: admin.centreId,
                              title: titleCtrl.text,
                              message: msgCtrl.text,
                              audience: audience,
                              teamId: audience == AnnouncementAudience.team
                                  ? selectedTeam
                                  : null,
                              targetUids:
                                  audience == AnnouncementAudience.selected
                                      ? selectedUids.toList()
                                      : const [],
                              createdByUid: admin.uid,
                              createdByName: admin.name,
                            );
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        if (context.mounted) {
                          showSuccessFeedback(
                            context,
                            l10n.announcementSentMessage,
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    titleCtrl.dispose();
    msgCtrl.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(currentUserProvider).asData?.value;
    final announcementsAsync = ref.watch(inboxAnnouncementsProvider);
    final isAdmin = user?.role == UserRole.admin;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.inboxTitle)),
      body: PaperBackground(
        child: SafeArea(
          child: announcementsAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.gold),
            ),
            error: (_, _) => Padding(
              padding: const EdgeInsets.all(20),
              child: EmptyState(message: l10n.errorGeneric),
            ),
            data: (items) {
              if (items.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: EmptyState(message: l10n.noAnnouncementsMessage),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final a = items[index];
                  final unread = user != null && a.isUnreadBy(user.uid);
                  final whenText = a.createdAt != null
                      ? DateFormat('dd MMM, HH:mm')
                          .format(IstDateHelper.toIst(a.createdAt!))
                      : '';
                  return SevaCard(
                    onTap: () {
                      if (user != null && unread) {
                        ref
                            .read(announcementRepositoryProvider)
                            .markAsRead(announcementId: a.id, uid: user.uid);
                      }
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (unread) ...[
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.roseAccent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Expanded(
                              child: Text(
                                a.title,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            if (whenText.isNotEmpty)
                              Text(
                                whenText,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          a.message,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          a.createdByName,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.saffronBrown,
              foregroundColor: AppColors.parchmentCard,
              onPressed: () => _openComposeSheet(context, ref),
              icon: const Icon(Icons.campaign_outlined),
              label: Text(l10n.newAnnouncementTitle),
            )
          : null,
    );
  }
}

