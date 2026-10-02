import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design/design.dart';
import '../../session/presentation/session_controller.dart';
import 'settings_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _busy = false;

  Future<void> _editName(SessionSnapshot session) async {
    final l10n = context.l10n;
    final controller = TextEditingController(text: session.displayName);
    final name = await showAtchaBottomSheet<String>(
      context,
      title: l10n.settingsNameSheet,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) {
          final valid = controller.text.trim().isNotEmpty && controller.text.trim().length <= 40;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: controller,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                style: context.type.body.copyWith(color: context.colors.textPrimary),
                onChanged: (_) => setSheet(() {}),
                decoration: InputDecoration(
                  hintText: l10n.settingsNameHint,
                ),
                onFieldSubmitted: valid ? (v) => Navigator.pop(context, v) : null,
              ),
              const SizedBox(height: AtchaSpace.x2l),
              AtchaButton.primary(
                label: l10n.commonSave,
                onPressed: valid ? () => Navigator.pop(context, controller.text) : null,
              ),
            ],
          );
        },
      ),
    );
    if (name == null || name.trim() == session.displayName || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(settingsRepositoryProvider).updateName(name.trim());
      await ref.read(sessionProvider.notifier).refresh();
    } catch (e) {
      // Ignored for now
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = ref.watch(sessionProvider).value;

    if (session == null) {
      return AtchaPage(
        children: [
          AtchaPageTitle(title: 'Profil'),
          const SizedBox(height: AtchaSpace.x2l),
          Skeleton(child: SkeletonBox.lines(6, height: 18)),
        ],
      );
    }

    final couple = session.couple;
    final partner = session.partner?.firstName ?? '';

    return AtchaPage(
      title: 'Profil',
      children: [
        AtchaPageTitle(title: 'Profil'),
        
        const SizedBox(height: AtchaSpace.x2l),
        
        Center(
          child: Column(
            children: [
              AtchaPressable(
                onPressed: _busy ? null : () {}, // wave 2: implement avatar picker
                borderRadius: AtchaRadius.pillAll,
                builder: (context, state) => Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Avatar(
                      initial: session.displayName,
                      role: AvatarRole.you,
                      size: 96,
                    ),
                    Container(
                      padding: const EdgeInsets.all(AtchaSpace.xs),
                      decoration: BoxDecoration(
                        color: context.colors.textPrimary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: context.colors.wine900,
                          width: 3,
                        ),
                      ),
                      child: Icon(
                        AtchaIcons.camera,
                        size: 16,
                        color: context.colors.wine900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AtchaSpace.md),
              Text(
                session.displayName,
                style: context.type.title2.copyWith(color: context.colors.textPrimary),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: AtchaSpace.x3l),
        
        SectionHeader(title: l10n.settingsSectionYou),
        AtchaListTile(
          leading: AtchaIcons.profile,
          title: l10n.settingsName,
          value: session.displayName,
          onPressed: _busy ? null : () => _editName(session),
        ),
        
        const SizedBox(height: AtchaSpace.x2l),
        
        SectionHeader(title: l10n.settingsSectionPartner),
        if (session.isConnected) ...[
          AtchaListTile(
            leading: AtchaIcons.us,
            title: l10n.settingsConnectedWith(
              partner.isEmpty ? l10n.partnerFallbackName : partner,
            ),
          ),
        ] else
          AtchaListTile(
            leading: AtchaIcons.link,
            title: l10n.settingsInvite,
            onPressed: () {},
          ),
      ],
    );
  }
}
