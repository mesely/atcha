import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../memories/data/photo_picker.dart';
import '../../memories/data/photo_processor.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../data/avatar_repository.dart';
import '../data/settings_repository.dart';

/// Your name and your photo. The photo is picked from the library,
/// re-encoded on the device with every metadata block removed (location
/// included), then uploaded to your private folder; only your partner can
/// read it.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, this.compact = false});

  final bool compact;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _uploading = false;
  bool _removing = false;
  String? _error;
  String? _notice;

  /// The photo just picked: shown while it uploads, and until the stored
  /// copy has loaded.
  Uint8List? _preview;

  Future<void> _refreshSession() =>
      ref.read(sessionProvider.notifier).refresh();

  Future<void> _viewPhoto() async {
    final action = await showAtchaBottomSheet<bool>(
      context,
      title: context.l10n.profileTitle,
      builder: (c) => UncontrolledProviderScope(
        container: ProviderScope.containerOf(context),
        child: Consumer(
          builder: (c, ref, _) {
            final path = ref.watch(sessionProvider).value?.avatarPath;
            final url = path == null
                ? null
                : ref.watch(avatarUrlProvider(path)).value;
            final image = url == null
                ? ref.watch(myAvatarImageProvider)
                : NetworkImage(url);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: AtchaRadius.lgAll,
                  child: SizedBox(
                    width: double.infinity,
                    height: 280,
                    child: image == null
                        ? Center(
                            child: Avatar(
                              initial: ref
                                  .watch(sessionProvider)
                                  .value
                                  ?.me
                                  .firstName,
                              size: 180,
                            ),
                          )
                        : InteractiveViewer(
                            child: Image(
                              image: image,
                              fit: BoxFit.contain,
                              errorBuilder: (c, error, stack) => Center(
                                child: Avatar(
                                  initial: ref
                                      .watch(sessionProvider)
                                      .value
                                      ?.me
                                      .firstName,
                                  size: 180,
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                AtchaButton.secondary(
                  label: context.l10n.profileChangePhoto,
                  icon: AtchaIcons.edit,
                  onPressed: () => Navigator.of(c).pop(true),
                ),
              ],
            );
          },
        ),
      ),
    );
    if (action == true && mounted) await _pickPhoto();
  }

  Future<void> _pickPhoto() async {
    final l10n = context.l10n;
    setState(() => _error = null);
    List<Uint8List> picked;
    try {
      picked = await ref.read(photoPickerProvider).pick(limit: 1);
    } on PhotoPermissionDenied {
      if (mounted) setState(() => _error = l10n.profilePhotoDenied);
      return;
    } on Object {
      if (mounted) setState(() => _error = l10n.profilePhotoUnreadable);
      return;
    }
    if (picked.isEmpty || !mounted) return;
    setState(() {
      _uploading = true;
      _preview = picked.first;
    });
    try {
      // Re-encoded and stripped before anything leaves the phone.
      final photo = await ref
          .read(photoProcessorProvider)
          .process(picked.first);
      await ref.read(avatarRepositoryProvider).setAvatar(photo);
      await _refreshSession();
      if (!mounted) return;
      setState(() => _uploading = false);
      unawaited(AtchaHaptics.success());
      if (widget.compact) {
        setState(() => _notice = l10n.profilePhotoUpdated);
        return;
      }
      Toast.show(
        context,
        l10n.profilePhotoUpdated,
        kind: ToastKind.success,
        bottomOffset: AtchaSpace.x3l,
      );
    } on PhotoProcessingException catch (e) {
      _failed(switch (e.problem) {
        PhotoProblem.unreadable => l10n.profilePhotoUnreadable,
        PhotoProblem.tooLarge => l10n.profilePhotoTooLarge,
      });
    } on Object catch (e) {
      _failed(mapError(e).message(l10n));
    }
  }

  void _failed(String message) {
    if (!mounted) return;
    unawaited(AtchaHaptics.warning());
    setState(() {
      _uploading = false;
      _preview = null;
      _error = message;
    });
  }

  Future<void> _removePhoto() async {
    final l10n = context.l10n;
    final ok = await showAtchaConfirm(
      context,
      title: l10n.profileRemoveTitle,
      message: l10n.profileRemoveBody,
      confirmLabel: l10n.profileRemoveConfirm,
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() {
      _removing = true;
      _error = null;
    });
    try {
      await ref.read(avatarRepositoryProvider).clearAvatar();
      await _refreshSession();
      if (!mounted) return;
      setState(() {
        _removing = false;
        _preview = null;
      });
      Toast.show(
        context,
        l10n.profilePhotoRemoved,
        bottomOffset: AtchaSpace.x3l,
      );
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _removing = false;
        _error = mapError(e).message(l10n);
      });
    }
  }

  Future<void> _editName(SessionSnapshot s) async {
    final l10n = context.l10n;
    final name = await showAtchaBottomSheet<String>(
      context,
      title: l10n.settingsNameSheet,
      builder: (context) => _NameSheet(initial: s.displayName),
    );
    if (name == null || name == s.displayName) return;
    setState(() => _notice = null);
    try {
      await ref.read(settingsRepositoryProvider).updateDisplayName(name);
      await _refreshSession();
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(context.l10n));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final session = ref.watch(sessionProvider).value;
    if (session == null) {
      return const AtchaPage(children: [Center(child: AtchaSpinner())]);
    }
    final stored = ref.watch(myAvatarImageProvider);
    final preview = _preview == null ? null : MemoryImage(_preview!);
    final hasPhoto = session.avatarPath != null;
    final image = _uploading ? preview : (hasPhoto ? stored ?? preview : null);
    final busy = _uploading || _removing;
    final partner = session.isConnected ? session.partner?.firstName : null;
    final largeText = MediaQuery.textScalerOf(context).scale(10) > 13;

    if (widget.compact) {
      return GlassSurface(
        padding: const EdgeInsets.all(AtchaSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AtchaPressable(
                  key: const ValueKey('settings-edit-photo'),
                  semanticLabel: l10n.profileEditPhotoLabel,
                  onPressed: busy ? null : _viewPhoto,
                  builder: (context, state) => Avatar(
                    initial: session.me.firstName,
                    image: image,
                    size: 64,
                  ),
                ),
                const SizedBox(width: AtchaSpace.md),
                Expanded(
                  child: AtchaPressable(
                    key: const ValueKey('settings-edit-name'),
                    semanticLabel: l10n.settingsNameSheet,
                    onPressed: busy ? null : () => _editName(session),
                    builder: (context, state) => ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              session.displayName,
                              style: type.title2.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: AtchaSpace.sm),
                          Icon(
                            AtchaIcons.edit,
                            size: 18,
                            color: colors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (busy)
              const Padding(
                padding: EdgeInsets.only(top: AtchaSpace.sm),
                child: AtchaSpinner(),
              ),
            if (hasPhoto)
              AtchaButton.tertiary(
                label: l10n.profileRemovePhoto,
                compact: true,
                onPressed: busy ? null : _removePhoto,
              ),
            if (_error ?? _notice case final message?) ...[
              const SizedBox(height: AtchaSpace.sm),
              _ErrorNote(message: message),
            ],
          ],
        ),
      );
    }

    return AtchaPage(
      notice: _notice,
      title: l10n.profileTitle,
      children: [
        const SizedBox(height: AtchaSpace.xl),
        Center(
          child: _AvatarStage(
            name: session.me.firstName,
            image: image,
            uploading: _uploading,
            onEdit: busy ? null : _viewPhoto,
          ),
        ),
        const SizedBox(height: AtchaSpace.xl),
        Text(
          session.displayName,
          textAlign: TextAlign.center,
          style: type.title2.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: AtchaSpace.xs),
        Text(
          _uploading
              ? l10n.profileUploading
              : partner == null || partner.isEmpty
              ? l10n.profilePhotoPrivacySolo
              : l10n.profilePhotoPrivacy(partner),
          textAlign: TextAlign.center,
          style: type.subhead.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.xl),
        AnimatedSize(
          duration: context.motion.base,
          curve: context.motion.curve,
          child: _error == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(bottom: AtchaSpace.lg),
                  child: _ErrorNote(message: _error!),
                ),
        ),
        AtchaButton.secondary(
          label: hasPhoto ? l10n.profileChangePhoto : l10n.profileAddPhoto,
          icon: AtchaIcons.addPhoto,
          compact: true,
          onPressed: busy ? null : _pickPhoto,
        ),
        if (hasPhoto) ...[
          const SizedBox(height: AtchaSpace.xs),
          AtchaButton.tertiary(
            label: l10n.profileRemovePhoto,
            icon: AtchaIcons.delete,
            compact: true,
            expand: true,
            loading: _removing,
            onPressed: busy ? null : _removePhoto,
          ),
        ],
        const SizedBox(height: AtchaSpace.x2l),
        AtchaListGroup(
          title: l10n.profileSectionAbout,
          children: [
            AtchaListTile(
              leading: AtchaIcons.profile,
              title: l10n.settingsName,
              value: largeText ? null : session.displayName,
              subtitle: largeText ? session.displayName : null,
              onPressed: busy ? null : () => _editName(session),
            ),
          ],
        ),
        const SizedBox(height: AtchaSpace.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1, left: AtchaSpace.xs),
              child: Icon(
                AtchaIcons.privacy,
                size: AtchaIcons.scaled(context, 16),
                color: colors.textTertiary,
              ),
            ),
            const SizedBox(width: AtchaSpace.sm),
            Expanded(
              child: Text(
                l10n.profilePhotoClean,
                style: type.footnote.copyWith(color: colors.textTertiary),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The big avatar on a soft glow, with the camera badge.
class _AvatarStage extends StatelessWidget {
  const _AvatarStage({
    required this.name,
    required this.image,
    required this.uploading,
    required this.onEdit,
  });

  final String name;
  final ImageProvider? image;
  final bool uploading;
  final VoidCallback? onEdit;

  static const double _size = 136;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return SizedBox(
      width: _size + AtchaSpace.x3l,
      height: _size + AtchaSpace.x3l,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The glow the photo sits on.
          Container(
            width: _size + AtchaSpace.x3l,
            height: _size + AtchaSpace.x3l,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  colors.rose.withValues(alpha: 0.28),
                  colors.rose.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          GestureDetector(
            onTap: onEdit,
            child: Semantics(
              label: l10n.profilePhotoLabel,
              image: true,
              child: AnimatedSwitcher(
                duration: context.motion.base,
                child: Avatar(
                  key: ValueKey(image),
                  initial: name,
                  image: image,
                  size: _size,
                ),
              ),
            ),
          ),
          if (uploading)
            Container(
              width: _size,
              height: _size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.photoScrim(0.55),
              ),
              child: AtchaSpinner(color: colors.onPhoto, size: 28),
            ),
          Positioned(
            right: AtchaSpace.lg,
            bottom: AtchaSpace.lg,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: colors.backgroundPrimary, width: 3),
              ),
              child: AtchaIconButton(
                icon: AtchaIcons.camera,
                style: AtchaIconButtonStyle.filled,
                semanticLabel: l10n.profileEditPhotoLabel,
                onPressed: onEdit,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorNote extends StatelessWidget {
  const _ErrorNote({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return Semantics(
      liveRegion: true,
      child: GlassSurface(
        tint: colors.terracotta.withValues(alpha: 0.10),
        padding: const EdgeInsets.all(AtchaSpace.md + 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              AtchaIcons.warning,
              size: AtchaIcons.scaled(context, 18),
              color: colors.terracotta,
            ),
            const SizedBox(width: AtchaSpace.sm + 2),
            Expanded(
              child: Text(
                message,
                style: type.subhead.copyWith(color: colors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The name field, owning its controller so it outlives the sheet's exit.
class _NameSheet extends StatefulWidget {
  const _NameSheet({required this.initial});

  final String initial;

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = _controller.text.trim();
    final valid = text.isNotEmpty && text.length <= 40;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AtchaTextField(
            controller: _controller,
            label: l10n.settingsName,
            maxLength: 40,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              if (valid) Navigator.of(context).pop(text);
            },
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AtchaSpace.xl),
          AtchaButton.primary(
            label: l10n.commonSave,
            onPressed: valid ? () => Navigator.of(context).pop(text) : null,
          ),
        ],
      ),
    );
  }
}
