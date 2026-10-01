import 'package:atcha/design/design.dart';
import 'package:flutter/material.dart';

/// Gallery pages rendered by component_gallery_test.dart. Content is sample
/// copy only; components take it as data.

void _noop() {}

class GalleryScaffold extends StatelessWidget {
  const GalleryScaffold({
    super.key,
    required this.title,
    required this.children,
    this.bottom,
    this.scroll = false,
  });

  final String title;
  final List<Widget> children;
  final Widget? bottom;
  final bool scroll;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final content = Padding(
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.gutter,
        AtchaSpace.lg,
        AtchaSpace.gutter,
        AtchaSpace.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Eyebrow.parts(['Galeri', title]),
          const SizedBox(height: AtchaSpace.xl),
          ...children,
        ],
      ),
    );
    return Scaffold(
      backgroundColor: colors.backgroundPrimary,
      bottomNavigationBar: bottom,
      body: SafeArea(
        bottom: bottom == null,
        child: scroll
            ? SingleChildScrollView(child: content)
            : OverflowBox(
                alignment: Alignment.topCenter,
                maxHeight: double.infinity,
                child: content,
              ),
      ),
    );
  }
}

const _gap = SizedBox(height: AtchaSpace.md);
const _section = SizedBox(height: AtchaSpace.x2l);

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AtchaSpace.md),
    child: Text(
      text,
      style: context.type.caption.copyWith(color: context.colors.textTertiary),
    ),
  );
}

class ButtonsPage extends StatelessWidget {
  const ButtonsPage({super.key, this.focusNode});

  /// Focused in the states golden to show the ring.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return GalleryScaffold(
      title: 'Butonlar',
      children: [
        const _Label('Primary · secondary · tertiary · destructive'),
        const AtchaButton.primary(label: 'Cevapla', onPressed: _noop),
        _gap,
        const AtchaButton.secondary(label: 'Davet kodum var', onPressed: _noop),
        _gap,
        const Center(
          child: AtchaButton.tertiary(label: 'Şimdilik geç', onPressed: _noop),
        ),
        _gap,
        const AtchaButton.destructive(
          label: 'Bağlantıyı kaldır',
          onPressed: _noop,
        ),
        _section,
        const _Label('Loading · disabled · focused'),
        const AtchaButton.primary(
          label: 'Gönder',
          onPressed: _noop,
          loading: true,
        ),
        _gap,
        const AtchaButton.primary(label: 'Gönder', onPressed: null),
        _gap,
        AtchaButton.secondary(
          label: 'Kodu paylaş',
          icon: AtchaIcons.share,
          onPressed: _noop,
          focusNode: focusNode,
        ),
        _section,
        const _Label('Chip · segmented · icon'),
        const Wrap(
          spacing: AtchaSpace.sm,
          runSpacing: AtchaSpace.sm,
          children: [
            AtchaChip(label: 'Evde', selected: true, onPressed: _noop),
            AtchaChip(label: 'Ücretsiz', selected: false, onPressed: _noop),
            AtchaChip(label: 'Kısa', selected: false, onPressed: _noop),
            AtchaChip(label: 'Dışarıda', selected: false, onPressed: null),
          ],
        ),
        _gap,
        SegmentedControl<int>(
          segments: const [
            Segment(value: 0, label: 'Hepsi'),
            Segment(value: 1, label: 'Keşifler'),
            Segment(value: 2, label: 'Anılar'),
          ],
          selected: 1,
          onChanged: (_) {},
        ),
        _gap,
        const Row(
          children: [
            AtchaIconButton(
              icon: AtchaIcons.close,
              semanticLabel: 'Kapat',
              onPressed: _noop,
            ),
            SizedBox(width: AtchaSpace.sm),
            AtchaIconButton(
              icon: AtchaIcons.add,
              semanticLabel: 'Ekle',
              outlined: true,
              onPressed: _noop,
            ),
            SizedBox(width: AtchaSpace.sm),
            AtchaIconButton(
              icon: AtchaIcons.copy,
              semanticLabel: 'Kopyala',
              onPressed: _noop,
            ),
            Spacer(),
            CountBadge(count: 3),
            SizedBox(width: AtchaSpace.md),
            CountBadge.dot(),
          ],
        ),
      ],
    );
  }
}

const you = AnswerSide(name: 'Sen', role: AvatarRole.you);
const partner = AnswerSide(name: 'Hilal', role: AvatarRole.partner);

class QuestionPage extends StatelessWidget {
  const QuestionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GalleryScaffold(
      title: 'Soru',
      children: [
        QuestionCard(
          eyebrow: const ['Bugün', 'Derin'],
          prompt:
              'Birlikte geçirdiğimiz en sıradan ama en güzel gün hangisiydi?',
          body: Text(
            'Cevabın, Hilal de cevaplayana kadar gizli kalır.',
            style: context.type.bodySmall.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          footer: const AtchaButton.primary(label: 'Cevapla', onPressed: _noop),
        ),
        _section,
        const QuestionCard(
          eyebrow: ['Bugün', 'Hafif'],
          prompt: 'Bir pazar sabahı için ideal plan?',
          hero: false,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnswerQuote(
                side: you,
                text: 'Geç kalkmak, uzun bir kahvaltı ve sahilde yürüyüş.',
                maxLines: 1,
                trailing: AtchaButton.tertiary(
                  label: 'Düzenle',
                  compact: true,
                  onPressed: _noop,
                ),
              ),
              SizedBox(height: AtchaSpace.md),
              StatusLine(
                kind: StatusKind.failed,
                detail: 'Bağlantı yok. İnternete bağlanınca tekrar dene.',
                onRetry: _noop,
              ),
              SizedBox(height: AtchaSpace.xl),
              Padding(
                padding: EdgeInsetsDirectional.only(start: AtchaSpace.x3l),
                child: LockedAnswer(side: partner),
              ),
              SizedBox(height: AtchaSpace.xl),
              LockedAnswer(side: you, answered: false),
            ],
          ),
        ),
      ],
    );
  }
}

class RevealReadyPage extends StatelessWidget {
  const RevealReadyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GalleryScaffold(
      title: 'Açılmaya hazır',
      children: [
        QuestionCard(
          eyebrow: const ['Bugün', 'Derin'],
          prompt: 'Bana en çok ne zaman güvendiğini hissettin?',
          inverse: true,
          accentHairline: true,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LockedAnswer(side: you),
              const SizedBox(height: AtchaSpace.lg),
              const Padding(
                padding: EdgeInsetsDirectional.only(start: AtchaSpace.x3l),
                child: LockedAnswer(side: partner),
              ),
              const SizedBox(height: AtchaSpace.xl),
              Text(
                'İkiniz de cevapladınız.',
                style: context.type.body.copyWith(
                  color: context.colors.textOnInverseSecondary,
                ),
              ),
            ],
          ),
          footer: const AtchaButton.primary(
            label: 'Cevapları aç',
            onPressed: _noop,
          ),
        ),
        _section,
        for (final kind in StatusKind.values)
          SizedBox(
            height: AtchaSpace.minTarget,
            child: StatusLine(kind: kind, onRetry: _noop),
          ),
      ],
    );
  }
}

class RevealPage extends StatelessWidget {
  const RevealPage({super.key, this.animate = false});

  final bool animate;

  @override
  Widget build(BuildContext context) {
    return GalleryScaffold(
      title: 'Açıldı',
      children: [
        Eyebrow.parts(const ['Bugün', 'Derin']),
        const SizedBox(height: AtchaSpace.lg),
        Text(
          'Bana en çok ne zaman güvendiğini hissettin?',
          style: context.type.headline.copyWith(
            color: context.colors.textPrimary,
          ),
        ),
        const SizedBox(height: AtchaSpace.x2l),
        RevealPair(
          you: you,
          yourAnswer: 'Annemlerle ilk tanıştığın akşam, masanın altından elimi tuttuğunda.',
          partner: partner,
          partnerAnswer: 'Hastaneden çıktığım gün. Hiçbir şey sormadan geldin.',
          animate: animate,
          // The selected reaction below is this screen's accent.
          accentRule: false,
        ),
        const SizedBox(height: AtchaSpace.x3l),
        ReactionBar(
          selected: AtchaReaction.didntKnow,
          onChanged: (_) {},
          partnerName: 'Hilal',
          partnerReaction: AtchaReaction.meToo,
        ),
      ],
    );
  }
}

class InputsPage extends StatefulWidget {
  const InputsPage({super.key});

  @override
  State<InputsPage> createState() => _InputsPageState();
}

class _InputsPageState extends State<InputsPage> {
  final _area = TextEditingController(
    text: 'Pazar sabahı, kahve ve hiçbir plan. Telefonlar sessizde.',
  );
  final _name = TextEditingController(text: 'Selman');

  @override
  void dispose() {
    _area.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GalleryScaffold(
      title: 'Girdi',
      children: [
        // Focused: one border.strong hairline, nothing doubled inside it.
        AtchaTextField(controller: _name, label: 'Adın', autofocus: true),
        _gap,
        const AtchaTextField(
          label: 'Davet kodu',
          hint: 'ATCH-4821',
          error: 'Bu davet artık geçerli değil.',
        ),
        _gap,
        AtchaTextArea(
          controller: _area,
          maxLength: 280,
          minLines: 3,
          hint: 'Cevabını yaz…',
        ),
        _section,
        const ChoiceOption(
          label: 'Evde film',
          selected: false,
          onPressed: _noop,
        ),
        _gap,
        const ChoiceOption(
          label: 'Uzun bir yürüyüş',
          detail: 'Sahil boyunca',
          selected: true,
          onPressed: _noop,
        ),
        _section,
        ScalePicker(
          value: 4,
          onChanged: (_) {},
          minLabel: 'Hiç',
          maxLabel: 'Çok',
        ),
      ],
    );
  }
}

class NavigationPage extends StatelessWidget {
  const NavigationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GalleryScaffold(
      title: 'Gezinme',
      bottom: AtchaNavBar(
        currentIndex: 0,
        onSelected: (_) {},
        destinations: [
          AtchaNavDestination(icon: AtchaIcons.today, label: l10n.navToday),
          AtchaNavDestination(icon: AtchaIcons.play, label: l10n.navPlay),
          AtchaNavDestination(
            icon: AtchaIcons.us,
            label: l10n.navUs,
            hasNews: true,
          ),
        ],
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Biz',
                style: context.type.headline.copyWith(
                  color: context.colors.textPrimary,
                ),
              ),
            ),
            const CoupleMark(
              yourName: 'Selman',
              partnerName: 'Hilal',
              onPressed: _noop,
            ),
          ],
        ),
        _section,
        const StepProgress(current: 2, total: 5),
        _gap,
        const Align(
          alignment: Alignment.centerLeft,
          child: ProgressDots(index: 2, total: 5),
        ),
        _section,
        const SectionHeader(
          title: 'Ayarlar',
          actionLabel: 'Düzenle',
          onAction: _noop,
        ),
        _gap,
        const AtchaListTile(
          title: 'Dil',
          leading: AtchaIcons.settings,
          value: 'Türkçe',
          onPressed: _noop,
        ),
        AtchaSwitchTile(
          title: 'Hatırlatma',
          subtitle: 'Günde en fazla bir kez',
          value: true,
          onChanged: (_) {},
        ),
        AtchaSwitchTile(
          title: 'Flörtöz sorular',
          value: false,
          onChanged: (_) {},
        ),
        const AtchaListTile(
          title: 'Hesabımı sil',
          destructive: true,
          onPressed: _noop,
          divider: false,
        ),
      ],
    );
  }
}

class SheetPage extends StatelessWidget {
  const SheetPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Stack(
      children: [
        const NavigationPage(),
        Positioned.fill(child: ColoredBox(color: colors.scrim)),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: AtchaBottomSheet(
              title: 'Selman & Hilal',
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '812 gündür birlikte · 146 soru',
                    style: context.type.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AtchaSpace.lg),
                  const AtchaListTile(title: 'Profil', onPressed: _noop),
                  const AtchaListTile(
                    title: 'Ayarlar',
                    onPressed: _noop,
                    divider: false,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class DialogPage extends StatelessWidget {
  const DialogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Stack(
      children: [
        const NavigationPage(),
        Positioned.fill(child: ColoredBox(color: colors.scrim)),
        const Center(
          child: Padding(
            padding: EdgeInsets.all(AtchaSpace.gutter),
            child: AtchaDialog(
              title: 'Bağlantıyı kaldır',
              message: 'Ortak alanınız 30 gün boyunca salt okunur kalır, sonra silinir. Bu süre içinde dışa aktarabilirsiniz.',
              confirmLabel: 'Bağlantıyı kaldır',
              destructive: true,
              typedConfirmation: 'ayrıl',
              onConfirm: _noop,
              onCancel: _noop,
            ),
          ),
        ),
      ],
    );
  }
}

class FeedbackPage extends StatelessWidget {
  const FeedbackPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const OfflineBanner(visible: true),
            Expanded(
              child: OverflowBox(
                alignment: Alignment.topCenter,
                maxHeight: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.all(AtchaSpace.gutter),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Eyebrow.parts(const ['Galeri', 'Geri bildirim']),
                      const SizedBox(height: AtchaSpace.xl),
                      const EmptyState(
                        title: 'Henüz bir anı yok.',
                        message: 'İlk fotoğrafınızı ya da notunuzu ekleyin; zaman çizginiz buradan başlar.',
                        actionLabel: 'Anı ekle',
                        onAction: _noop,
                      ),
                      _section,
                      const ErrorState(
                        message:
                            'Bağlantı yok. İnternete bağlanınca tekrar dene.',
                        onRetry: _noop,
                        compact: true,
                      ),
                      _section,
                      Skeleton(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SkeletonBox(width: 96, height: 10),
                            const SizedBox(height: AtchaSpace.lg),
                            SkeletonBox.lines(3, height: 14),
                          ],
                        ),
                      ),
                      _section,
                      const Center(
                        child: AtchaToast(
                          message: 'Davet bağlantısı kopyalandı',
                          kind: ToastKind.success,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TimelinePage extends StatelessWidget {
  const TimelinePage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget entry(DateTime date, String eyebrow, String text) => Padding(
      padding: const EdgeInsets.only(bottom: AtchaSpace.xl),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DateGutter(date: date, showWeekday: true),
          const SizedBox(width: AtchaSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Eyebrow(eyebrow),
                const SizedBox(height: AtchaSpace.sm),
                Text(
                  text,
                  style: context.type.quote.copyWith(color: colors.textPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return GalleryScaffold(
      title: 'Zaman',
      children: [
        entry(
          DateTime(2026, 10, 12),
          'Soru · Derin',
          'İlk tanıştığımız gün aklından ne geçiyordu?',
        ),
        entry(DateTime(2026, 9, 4), 'Anı', 'Kaş, eylül sonu.'),
        const MilestoneEntry(
          numeral: '812',
          label: 'gün birlikte',
          quote: 'Bir gün ikimiz de aynı cevabı vereceğiz, göreceksin.',
          quoteAttribution: 'Hilal, 4 Mart 2024',
        ),
        // Consecutive: shares the rule above, carries its own date.
        const MilestoneEntry(
          numeral: '100',
          label: 'soruyu birlikte cevapladınız',
          date: '2 Eylül 2026',
          accent: false,
          ruleAbove: false,
        ),
        _section,
        const Row(
          children: [
            Expanded(child: MediaTile(semanticLabel: 'Fotoğraf')),
            SizedBox(width: AtchaSpace.sm),
            Expanded(
              child: MediaTile(semanticLabel: 'Fotoğraf', loading: true),
            ),
            SizedBox(width: AtchaSpace.sm),
            Expanded(child: MediaTile(semanticLabel: 'Fotoğraf', moreCount: 6)),
          ],
        ),
      ],
    );
  }
}

/// A realistic Today (state 2: you answered, partner hasn't) to judge the
/// system as a whole: header, one hero card, one quiet line, nav.
class TodayCompositionPage extends StatelessWidget {
  const TodayCompositionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    return Scaffold(
      bottomNavigationBar: AtchaNavBar(
        currentIndex: 0,
        onSelected: (_) {},
        destinations: [
          AtchaNavDestination(icon: AtchaIcons.today, label: l10n.navToday),
          AtchaNavDestination(icon: AtchaIcons.play, label: l10n.navPlay),
          AtchaNavDestination(icon: AtchaIcons.us, label: l10n.navUs),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AtchaSpace.gutter,
            AtchaSpace.sm,
            AtchaSpace.gutter,
            AtchaSpace.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Eyebrow('Perşembe, 1 Ekim'),
                        const SizedBox(height: AtchaSpace.xs),
                        Text(
                          'Bugün',
                          style: type.headline.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const CoupleMark(
                    yourName: 'Selman',
                    partnerName: 'Hilal',
                    onPressed: _noop,
                  ),
                ],
              ),
              const SizedBox(height: AtchaSpace.xl),
              QuestionCard(
                eyebrow: const ['Bugün', 'Derin'],
                prompt: 'Birlikte geçirdiğimiz en sıradan ama en güzel gün hangisiydi?',
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const LockedAnswer(side: partner, answered: false),
                    const SizedBox(height: AtchaSpace.lg),
                    Text(
                      'Cevabın hazır. Hilal de cevaplayınca ikisi birlikte açılacak.',
                      style: type.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
                footer: const AtchaButton.secondary(
                  label: 'Düzenle',
                  onPressed: _noop,
                  compact: true,
                ),
              ),
              const SizedBox(height: AtchaSpace.xl),
              const AtchaListTile(
                title: 'Beklerken: Hilal ne yazdı, tahmin et.',
                leading: AtchaIcons.didntKnow,
                onPressed: _noop,
                divider: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
