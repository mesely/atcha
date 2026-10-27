import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/text/tr_case.dart';
import '../../../design/art/art.dart';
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
  const ProfileScreen({super.key});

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
    final action = await showAtchaBottomSheet<String>(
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
            final name = ref.watch(sessionProvider).value?.me.firstName ?? '';
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: SizedBox(
                      width: double.infinity,
                      height: 260,
                      child: image == null
                          ? Center(child: _Portrait(name: name, size: 180))
                          : InteractiveViewer(
                              child: Image(
                                image: image,
                                fit: BoxFit.contain,
                                errorBuilder: (c, error, stack) => Center(
                                  child: _Portrait(name: name, size: 180),
                                ),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AtButton(
                    label: context.l10n.profileChangePhoto,
                    kind: AtButtonKind.ghost,
                    icon: AtIcons.edit,
                    onPressed: () => Navigator.of(c).pop('photo'),
                  ),
                  const SizedBox(height: 18),
                  // Hilo and Selo: the pair as profile pictures.
                  _CharacterRow(
                    onPicked: (character) =>
                        Navigator.of(c).pop(character.name),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'photo') {
      await _pickPhoto();
    } else if (action != null) {
      await _useCharacter(AtchaCharacter.values.byName(action));
    }
  }

  /// Hilo or Selo as your picture: the bundled portrait goes through the
  /// same upload as a photo, so your partner sees it too.
  Future<void> _useCharacter(AtchaCharacter character) async {
    final l10n = context.l10n;
    setState(() => _error = null);
    try {
      final data = await rootBundle.load(character.asset);
      final bytes = data.buffer.asUint8List();
      setState(() {
        _uploading = true;
        _preview = bytes;
      });
      await ref
          .read(avatarRepositoryProvider)
          .setAvatar(ProcessedPhoto(bytes: bytes, width: 512, height: 512));
      await _refreshSession();
      if (!mounted) return;
      setState(() => _uploading = false);
      unawaited(AtchaHaptics.success());
      Toast.show(
        context,
        l10n.profilePhotoUpdated,
        kind: ToastKind.success,
        bottomOffset: AtchaSpace.x3l,
      );
    } on Object catch (e) {
      _failed(mapError(e).message(l10n));
    }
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
    final at = context.at;
    final session = ref.watch(sessionProvider).value;
    if (session == null) {
      return const AtPage(children: [Center(child: AtchaSpinner())]);
    }
    final stored = ref.watch(myAvatarImageProvider);
    final preview = _preview == null ? null : MemoryImage(_preview!);
    final hasPhoto = session.avatarPath != null;
    final image = _uploading ? preview : (hasPhoto ? stored ?? preview : null);
    final busy = _uploading || _removing;
    final partner = session.isConnected ? session.partner?.firstName : null;

    return AtPage(
      notice: _notice,
      title: l10n.profileTitle,
      children: [
        AtPaper(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
          tapes: const [AtTapeSpec(AtHue.lav, right: 34, tilt: 3)],
          child: Column(
            children: [
              _AvatarStage(
                key: const ValueKey('settings-edit-photo'),
                name: session.me.firstName,
                image: image,
                uploading: _uploading,
                onEdit: busy ? null : _viewPhoto,
              ),
              const SizedBox(height: 16),
              Semantics(
                header: true,
                child: Text(
                  session.displayName,
                  textAlign: TextAlign.center,
                  style: AtType.h2.copyWith(
                    fontSize: 28,
                    height: 34 / 28,
                    color: at.ink,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _uploading
                    ? l10n.profileUploading
                    : partner == null || partner.isEmpty
                    ? l10n.profilePhotoPrivacySolo
                    : l10n.profilePhotoPrivacy(partner),
                textAlign: TextAlign.center,
                style: AtType.cap.copyWith(color: at.ink2),
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: context.motion.base,
          curve: context.motion.curve,
          child: _error == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: _ErrorNote(message: _error!),
                ),
        ),
        const SizedBox(height: 22),
        AtButton(
          label: hasPhoto ? l10n.profileChangePhoto : l10n.profileAddPhoto,
          kind: AtButtonKind.canvas,
          icon: AtIcons.camera,
          onPressed: busy ? null : _pickPhoto,
        ),
        const SizedBox(height: 26),
        _CharacterRow(onPicked: busy ? null : _useCharacter),
        if (hasPhoto) ...[
          const SizedBox(height: 8),
          Center(
            child: AtLink(
              l10n.profileRemovePhoto,
              onPressed: busy ? null : _removePhoto,
            ),
          ),
        ],
        const SizedBox(height: 28),
        AtEyebrow(l10n.profileSectionAbout),
        AtRow(
          key: const ValueKey('settings-edit-name'),
          hue: AtHue.lav,
          icon: AtIcons.user,
          title: l10n.settingsName,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * .4,
                ),
                child: Text(
                  session.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AtType.small.copyWith(color: at.ivory2),
                ),
              ),
              const SizedBox(width: 4),
              AtIcon(AtIcons.chevR, size: 20, color: at.ivory3),
            ],
          ),
          onPressed: busy ? null : () => _editName(session),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: AtIcon(AtIcons.info, size: 16, color: at.ivory3),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.profilePhotoClean,
                style: AtType.cap.copyWith(color: at.ivory3),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// "Or pick a character": Hilo and Selo as round choices.
class _CharacterRow extends StatelessWidget {
  const _CharacterRow({required this.onPicked});

  final ValueChanged<AtchaCharacter>? onPicked;

  @override
  Widget build(BuildContext context) {
    final picked = onPicked;
    final at = context.at;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.l10n.profilePickCharacter,
          style: AtType.cap.copyWith(color: at.ivory2),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final character in AtchaCharacter.values) ...[
              _CharacterChoice(
                character: character,
                onPressed: picked == null ? null : () => picked(character),
              ),
              if (character != AtchaCharacter.values.last)
                const SizedBox(width: 40),
            ],
          ],
        ),
      ],
    );
  }
}

/// One of the pair as a round choice.
class _CharacterChoice extends StatelessWidget {
  const _CharacterChoice({required this.character, required this.onPressed});

  final AtchaCharacter character;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AtchaPressable(
      key: ValueKey('profile-character-${character.name}'),
      onPressed: onPressed,
      semanticLabel: context.l10n.profileUseCharacter(character.displayName),
      excludeChildSemantics: true,
      builder: (context, state) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 84,
            height: 84,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: at.paper, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x6614020A),
                  offset: Offset(0, 6),
                  blurRadius: 10,
                  spreadRadius: -4,
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(character.asset, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            character.displayName,
            style: AtType.cap.copyWith(
              color: at.ivory,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// A round portrait: the photo, or the first letter on felt when there is
/// none, with a paper ring.
class _Portrait extends StatelessWidget {
  const _Portrait({
    super.key,
    required this.name,
    required this.size,
    this.image,
  });

  final String name;
  final double size;
  final ImageProvider? image;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final initial = name.trim().isEmpty ? '·' : trUpper(name.trim()[0]);
    final letter = Text(
      initial,
      style: AtType.h2.copyWith(
        fontSize: size * .42,
        height: 1,
        color: at.hue(AtHue.lav).ink,
      ),
      textScaler: TextScaler.noScaling,
    );
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: at.hue(AtHue.lav).felt,
        border: Border.all(color: at.paper, width: size >= 100 ? 4 : 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x6614020A),
            offset: Offset(0, 6),
            blurRadius: 10,
            spreadRadius: -4,
          ),
        ],
      ),
      child: ClipOval(
        child: SizedBox.expand(
          child: Stack(
            alignment: Alignment.center,
            fit: StackFit.expand,
            children: [
              // The initial holds the place while a photo loads, and stays
              // when it cannot.
              Center(child: letter),
              if (image case final photo?)
                Image(
                  image: photo,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  gaplessPlayback: true,
                  errorBuilder: (context, error, stack) =>
                      const SizedBox.shrink(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The big portrait with its camera button.
class _AvatarStage extends StatelessWidget {
  const _AvatarStage({
    super.key,
    required this.name,
    required this.image,
    required this.uploading,
    required this.onEdit,
  });

  final String name;
  final ImageProvider? image;
  final bool uploading;
  final VoidCallback? onEdit;

  static const double _size = 128;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    return SizedBox(
      width: _size + 12,
      height: _size + 8,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          GestureDetector(
            onTap: onEdit,
            child: Semantics(
              label: l10n.profilePhotoLabel,
              image: true,
              child: AnimatedSwitcher(
                duration: context.motion.base,
                child: _Portrait(
                  key: ValueKey(image),
                  name: name,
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
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x8C120408),
              ),
              child: const AtchaSpinner(color: Color(0xFFFFEFE4), size: 28),
            ),
          Positioned(
            right: 0,
            bottom: 0,
            child: AtchaPressable(
              onPressed: onEdit,
              semanticLabel: l10n.profileEditPhotoLabel,
              borderRadius: BorderRadius.circular(24),
              builder: (context, state) => Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: at.ink,
                  border: Border.all(color: at.paper, width: 3),
                ),
                child: const Center(
                  child: AtIcon(
                    AtIcons.camera,
                    size: 20,
                    color: Color(0xFFFFEFE4),
                  ),
                ),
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
    final at = context.at;
    return Semantics(
      liveRegion: true,
      child: AtFelt(
        flat: true,
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AtIcon(AtIcons.info, size: 18, color: at.hue(AtHue.nar).deep),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: AtType.small.copyWith(color: at.ivory),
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
          AtField(
            controller: _controller,
            hint: l10n.settingsName,
            semanticLabel: l10n.settingsName,
            onPaper: false,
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
          AtButton(
            label: l10n.commonSave,
            onPressed: valid ? () => Navigator.of(context).pop(text) : null,
          ),
        ],
      ),
    );
  }
}
