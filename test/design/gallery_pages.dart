import 'package:atcha/design/design.dart';
import 'package:flutter/material.dart';

/// Gallery pages rendered by component_gallery_test.dart. Content is sample
/// copy only; components take it as data.

void _noop() {}

/// The frame of a gallery page: a title, an optional lead, sections.
class GalleryScaffold extends StatelessWidget {
  const GalleryScaffold({
    super.key,
    required this.title,
    required this.children,
    this.lead,
    this.bottom,
    this.backdrop,
  });

  final String title;
  final String? lead;
  final List<Widget> children;
  final Widget? bottom;
  final AtchaBackdropVariant? backdrop;

  @override
  Widget build(BuildContext context) {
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
          Text(
            title,
            style: context.type.title1.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
          if (lead != null) ...[
            const SizedBox(height: AtchaSpace.xs),
            Text(
              lead!,
              style: context.type.subhead.copyWith(
                color: context.colors.textTertiary,
              ),
            ),
          ],
          const SizedBox(height: AtchaSpace.x2l),
          ...children,
        ],
      ),
    );
    Widget page = Scaffold(
      bottomNavigationBar: bottom,
      body: SafeArea(
        bottom: bottom == null,
        child: OverflowBox(
          alignment: Alignment.topCenter,
          maxHeight: double.infinity,
          child: content,
        ),
      ),
    );
    if (backdrop != null) page = AtchaBackdrop(variant: backdrop!, child: page);
    return page;
  }
}

const _gap = SizedBox(height: AtchaSpace.md);
const _section = SizedBox(height: AtchaSpace.x2l);

/// A quiet label above a group of specimens.
class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AtchaSpace.md),
    child: Text(
      text,
      style: context.type.footnote.copyWith(
        color: context.inkTertiary,
        fontWeight: FontWeight.w500,
      ),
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
      lead: 'Primary · secondary · tertiary · destructive · premium',
      children: [
        const AtchaButton.primary(label: 'Cevapla', onPressed: _noop),
        _gap,
        AtchaButton.secondary(
          label: 'Kodu paylaş',
          icon: AtchaIcons.share,
          onPressed: _noop,
          focusNode: focusNode,
        ),
        _gap,
        const Row(
          children: [
            Expanded(
              child: AtchaButton.destructive(
                label: 'Bağlantıyı kaldır',
                onPressed: _noop,
                compact: true,
              ),
            ),
            SizedBox(width: AtchaSpace.md),
            AtchaButton.tertiary(label: 'Şimdilik geç', onPressed: _noop),
          ],
        ),
        _gap,
        const AtchaButton.premium(
          label: 'Atcha+ ile devam et',
          icon: AtchaIcons.sparkle,
          onPressed: _noop,
        ),
        _section,
        const _Label('Yükleniyor · pasif'),
        const Row(
          children: [
            Expanded(
              child: AtchaButton.primary(
                label: 'Gönder',
                onPressed: _noop,
                loading: true,
              ),
            ),
            SizedBox(width: AtchaSpace.md),
            Expanded(
              child: AtchaButton.primary(label: 'Gönder', onPressed: null),
            ),
          ],
        ),
        _section,
        const _Label('İkon · yüzen'),
        const Row(
          children: [
            AtchaIconButton(
              icon: AtchaIcons.back,
              semanticLabel: 'Geri',
              style: AtchaIconButtonStyle.glass,
              onPressed: _noop,
            ),
            SizedBox(width: AtchaSpace.sm),
            AtchaIconButton(
              icon: AtchaIcons.save,
              semanticLabel: 'Kaydet',
              style: AtchaIconButtonStyle.glass,
              selected: true,
              onPressed: _noop,
            ),
            SizedBox(width: AtchaSpace.sm),
            AtchaIconButton(
              icon: AtchaIcons.add,
              semanticLabel: 'Ekle',
              style: AtchaIconButtonStyle.filled,
              onPressed: _noop,
            ),
            SizedBox(width: AtchaSpace.sm),
            AtchaIconButton(
              icon: AtchaIcons.more,
              semanticLabel: 'Daha fazla',
              onPressed: _noop,
            ),
            Spacer(),
            CountBadge(count: 3),
            SizedBox(width: AtchaSpace.md),
            CountBadge.dot(),
          ],
        ),
        _gap,
        const Wrap(
          spacing: AtchaSpace.md,
          runSpacing: AtchaSpace.md,
          children: [
            AtchaPillButton(
              label: 'Anı ekle',
              icon: AtchaIcons.addPhoto,
              onPressed: _noop,
            ),
            AtchaPillButton(
              label: 'Karıştır',
              icon: AtchaIcons.shuffle,
              glass: true,
              onPressed: _noop,
            ),
          ],
        ),
        _section,
        const PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Label('Kâğıt üzerinde'),
              AtchaButton.primary(label: 'Cevapları aç', onPressed: _noop),
              _gap,
              Row(
                children: [
                  Expanded(
                    child: AtchaButton.secondary(
                      label: 'Düzenle',
                      icon: AtchaIcons.edit,
                      compact: true,
                      onPressed: _noop,
                    ),
                  ),
                  SizedBox(width: AtchaSpace.md),
                  AtchaButton.tertiary(label: 'Vazgeç', onPressed: _noop),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ChoicesPage extends StatefulWidget {
  const ChoicesPage({super.key});

  @override
  State<ChoicesPage> createState() => _ChoicesPageState();
}

class _ChoicesPageState extends State<ChoicesPage> {
  @override
  Widget build(BuildContext context) {
    final world = context.colors.family(AtchaFamily.wouldYouRather);
    return GalleryScaffold(
      title: 'Seçimler',
      lead: 'Cevap kartları, filtreler, anahtarlar',
      children: [
        AnswerOptionTile(
          label: 'Bir dağ evinde sessiz bir hafta',
          leading: const Text('A'),
          selected: true,
          accent: world.ink,
          onPressed: _noop,
        ),
        _gap,
        AnswerOptionTile(
          label: 'Kalabalık bir şehirde üç gün',
          detail: 'Müzeler, sokak yemekleri, geç saatler',
          leading: const Text('B'),
          selected: false,
          accent: world.ink,
          onPressed: _noop,
        ),
        _section,
        SegmentedControl<int>(
          segments: const [
            Segment(value: 0, label: 'Hepsi'),
            Segment(value: 1, label: 'Anılar', icon: AtchaIcons.gallery),
            Segment(value: 2, label: 'Cevaplar'),
          ],
          selected: 1,
          onChanged: (_) {},
        ),
        _gap,
        const Wrap(
          spacing: AtchaSpace.sm,
          runSpacing: AtchaSpace.sm,
          children: [
            AtchaChip(
              label: 'Evde',
              icon: AtchaIcons.home,
              selected: true,
              onPressed: _noop,
            ),
            AtchaChip(
              label: 'Kahve',
              icon: AtchaIcons.coffee,
              selected: false,
              onPressed: _noop,
            ),
            AtchaChip(
              label: 'Kaydedilenler',
              selected: false,
              count: 12,
              onPressed: _noop,
            ),
            AtchaChip(label: 'Dışarıda', selected: false, onPressed: null),
          ],
        ),
        _section,
        Row(
          children: [
            const AtchaSwitch(value: true),
            const SizedBox(width: AtchaSpace.lg),
            const AtchaSwitch(value: false),
            const Spacer(),
            AtchaCheckbox(value: true, onChanged: (_) {}),
            AtchaCheckbox(value: false, onChanged: (_) {}),
            const SizedBox(width: AtchaSpace.sm),
            const AtchaRadio(selected: true, onPressed: _noop),
            const AtchaRadio(selected: false, onPressed: _noop),
          ],
        ),
        _section,
        ScalePicker(
          value: 4,
          onChanged: (_) {},
          minLabel: 'Hiç',
          maxLabel: 'Çok',
        ),
        _section,
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Hangisi daha çok sen?',
                style: context.type.title3.copyWith(
                  color: context.colors.onPaper,
                ),
              ),
              const SizedBox(height: AtchaSpace.lg),
              const AnswerOptionTile(
                label: 'Erken kalkan',
                selected: true,
                onPressed: _noop,
              ),
              _gap,
              const AnswerOptionTile(
                label: 'Gece kuşu',
                selected: false,
                onPressed: _noop,
              ),
            ],
          ),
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
  final _code = TextEditingController(text: '482');
  final _paper = TextEditingController();

  @override
  void dispose() {
    _area.dispose();
    _name.dispose();
    _code.dispose();
    _paper.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GalleryScaffold(
      title: 'Girdiler',
      lead: 'Şarap üzerinde ve kâğıt üzerinde',
      children: [
        // Focused: one bright edge and a soft halo, nothing doubled inside.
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
        _gap,
        AtchaDateField(
          label: 'Tanıştığınız gün',
          value: '14 Şubat 2022',
          onPressed: () {},
        ),
        _section,
        const _Label('Kod'),
        AtchaCodeField(controller: _code, semanticLabel: 'Doğrulama kodu'),
        _section,
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AtchaTextField(
                controller: _paper,
                label: 'Bir not bırak',
                hint: 'Ona ne söylemek istersin?',
                leading: AtchaIcons.letter,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class SurfacesPage extends StatelessWidget {
  const SurfacesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    Widget mood(AtchaBackdropVariant variant, String label) => Expanded(
      child: ClipRRect(
        borderRadius: AtchaRadius.mdAll,
        child: SizedBox(
          height: 132,
          child: AtchaBackdrop(
            variant: variant,
            child: Padding(
              padding: const EdgeInsets.all(AtchaSpace.md),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  label,
                  style: type.caption.copyWith(color: colors.textSecondary),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return GalleryScaffold(
      title: 'Yüzeyler',
      lead: 'Şarap, kâğıt, cam ve ışık',
      children: [
        Row(
          children: [
            mood(AtchaBackdropVariant.calm, 'Sakin'),
            const SizedBox(width: AtchaSpace.sm),
            mood(AtchaBackdropVariant.stage, 'Sahne'),
            const SizedBox(width: AtchaSpace.sm),
            mood(AtchaBackdropVariant.premium, 'Premium'),
          ],
        ),
        _section,
        PaperCard(
          stack: 2,
          tilt: -0.012,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Eyebrow.parts(const ['Bugün', 'Derin']),
              const SizedBox(height: AtchaSpace.md),
              Text(
                'Bana en çok ne zaman güvendiğini hissettin?',
                style: type.title2.copyWith(color: colors.onPaper),
              ),
              const SizedBox(height: AtchaSpace.lg),
              Text(
                'İkiniz de cevapladınız. Kart açılmayı bekliyor.',
                style: type.callout.copyWith(color: colors.onPaperSecondary),
              ),
            ],
          ),
        ),
        _section,
        Row(
          children: [
            Expanded(
              child: GlassSurface(
                padding: const EdgeInsets.all(AtchaSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(AtchaIcons.countdown, color: colors.rose, size: 22),
                    const SizedBox(height: AtchaSpace.md),
                    Text(
                      '12 gün',
                      style: type.headline.copyWith(color: colors.textPrimary),
                    ),
                    Text(
                      'Yıldönümünüze',
                      style: type.footnote.copyWith(color: colors.textTertiary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: AtchaCard(
                padding: const EdgeInsets.all(AtchaSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(AtchaIcons.quote, color: colors.champagne, size: 22),
                    const SizedBox(height: AtchaSpace.md),
                    Text(
                      '146 cevap',
                      style: type.headline.copyWith(color: colors.textPrimary),
                    ),
                    Text(
                      'Birlikte yazdınız',
                      style: type.footnote.copyWith(color: colors.textTertiary),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        _section,
        const _Label('Oyun aileleri'),
        AtchaGrid(
          minTileWidth: 150,
          children: [
            for (final (family, title, meta, icon) in [
              (AtchaFamily.predict, 'Tahmin et', '10 soru', AtchaIcons.predict),
              (
                AtchaFamily.whoMore,
                'Kim daha çok?',
                '12 soru',
                AtchaIcons.whoMore,
              ),
              (
                AtchaFamily.wouldYouRather,
                'Hangisini seçerdin?',
                '8 soru',
                AtchaIcons.wouldYouRather,
              ),
              (
                AtchaFamily.thisOrThat,
                'Bu mu, şu mu?',
                '20 soru',
                AtchaIcons.thisOrThat,
              ),
              (
                AtchaFamily.whatWouldYouDo,
                'Ne yapardın?',
                '6 senaryo',
                AtchaIcons.whatWouldYouDo,
              ),
              (
                AtchaFamily.redGreen,
                'Kırmızı, yeşil',
                '15 bayrak',
                AtchaIcons.redGreen,
              ),
              (AtchaFamily.guess, 'Bil bakalım', '10 soru', AtchaIcons.guess),
              (AtchaFamily.guides, 'Rehberler', '4 sohbet', AtchaIcons.guides),
            ])
              FeatureTile(
                title: title,
                subtitle: meta,
                icon: icon,
                world: colors.family(family),
                height: 132,
                locked: family == AtchaFamily.guides,
                onPressed: _noop,
              ),
          ],
        ),
      ],
    );
  }
}

class AvatarsPage extends StatelessWidget {
  const AvatarsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final colors = context.colors;
    return GalleryScaffold(
      title: 'Avatarlar',
      lead: 'Sen dolu fildişi, partnerin gül halka',
      children: [
        const Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Avatar(initial: 'Selman', size: 72),
            SizedBox(width: AtchaSpace.md),
            Avatar(initial: 'Hilal', role: AvatarRole.partner, size: 72),
            SizedBox(width: AtchaSpace.md),
            Avatar(initial: 'İlkay', role: AvatarRole.partner, size: 48),
            SizedBox(width: AtchaSpace.sm),
            Avatar(role: AvatarRole.partner, size: 48, waiting: true),
          ],
        ),
        _section,
        const _Label('Çift'),
        const Row(
          children: [
            PairedAvatars(yourName: 'Selman', partnerName: 'Hilal', size: 56),
            SizedBox(width: AtchaSpace.xl),
            PairedAvatars(yourName: 'Selman', partnerName: 'Hilal'),
            SizedBox(width: AtchaSpace.xl),
            PairedAvatars(yourName: 'Selman'),
          ],
        ),
        _section,
        PaperCard(
          child: Row(
            children: [
              const PairedAvatars(
                yourName: 'Selman',
                partnerName: 'Hilal',
                size: 44,
              ),
              const SizedBox(width: AtchaSpace.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selman & Hilal',
                      style: type.headline.copyWith(color: colors.onPaper),
                    ),
                    Text(
                      '812 gündür birlikte',
                      style: type.subhead.copyWith(
                        color: colors.onPaperSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _section,
        const _Label('İki daire'),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            AtchaMotif(size: 56, together: 0),
            AtchaMotif(size: 56, together: 0.5),
            AtchaMotif(size: 56),
          ],
        ),
      ],
    );
  }
}

class ShelvesPage extends StatelessWidget {
  const ShelvesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    return GalleryScaffold(
      title: 'Raflar',
      lead: 'Başlık, kayan raf, ızgara, sayılar',
      children: [
        SectionHeader(
          title: 'Temalar',
          subtitle: 'Bu hafta sizin için seçildi',
          actionLabel: l10n.commonSeeAll,
          onAction: _noop,
        ),
        const SizedBox(height: AtchaSpace.lg),
        SizedBox(
          height: 150,
          child: OverflowBox(
            maxWidth: MediaQuery.sizeOf(context).width,
            child: AtchaShelf.children(
              height: 150,
              itemWidth: 220,
              children: [
                FeatureTile(
                  title: 'İlk yıl',
                  subtitle: '24 soru',
                  icon: AtchaIcons.anniversary,
                  world: colors.family(AtchaFamily.whoMore),
                  badge: 'Yeni',
                  height: 150,
                  onPressed: _noop,
                ),
                FeatureTile(
                  title: 'Uzak mesafe',
                  subtitle: '18 soru',
                  icon: AtchaIcons.send,
                  world: colors.family(AtchaFamily.guess),
                  height: 150,
                  onPressed: _noop,
                ),
                FeatureTile(
                  title: 'Hayaller',
                  subtitle: '30 soru',
                  icon: AtchaIcons.sparkle,
                  world: colors.family(AtchaFamily.wouldYouRather),
                  height: 150,
                  onPressed: _noop,
                ),
              ],
            ),
          ),
        ),
        _section,
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Expanded(
              child: StatNumber(
                value: '1.236',
                label: 'gün birlikte',
                size: StatSize.large,
              ),
            ),
            const StatNumber(value: '146', label: 'cevap'),
            const SizedBox(width: AtchaSpace.xl),
            StatNumber(value: '8/10', label: 'tahmin', color: colors.champagne),
          ],
        ),
        _section,
        Row(
          children: [
            ProgressOrbit(
              progress: 0.7,
              partnerProgress: 0.4,
              size: 72,
              center: Text(
                '7/10',
                style: type
                    .tabular(type.subhead)
                    .copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            const SizedBox(width: AtchaSpace.xl),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ProgressDots(index: 2, total: 6),
                  const SizedBox(height: AtchaSpace.lg),
                  const AtchaProgressBar(value: 0.62),
                  const SizedBox(height: AtchaSpace.lg),
                  const StepProgress(current: 2, total: 5),
                  const SizedBox(height: AtchaSpace.lg),
                  ProgressDots(
                    index: 4,
                    total: 6,
                    color: colors.family(AtchaFamily.predict).ink,
                  ),
                ],
              ),
            ),
          ],
        ),
        _section,
        SectionHeader(
          title: 'Anılar',
          icon: AtchaIcons.gallery,
          actionLabel: l10n.commonSeeAll,
          onAction: _noop,
        ),
        const SizedBox(height: AtchaSpace.lg),
        const AtchaGrid(
          minTileWidth: 96,
          spacing: AtchaSpace.sm,
          children: [
            MediaTile(semanticLabel: 'Fotoğraf'),
            MediaTile(semanticLabel: 'Fotoğraf', loading: true),
            MediaTile(semanticLabel: 'Fotoğraf', moreCount: 6),
          ],
        ),
      ],
    );
  }
}

class TypePage extends StatelessWidget {
  const TypePage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final t = context.type;
    Widget row(
      String name,
      TextStyle style,
      String sample, {
      Color? color,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: AtchaSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(
              sample,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style.copyWith(color: color ?? colors.textPrimary),
            ),
          ),
          const SizedBox(width: AtchaSpace.md),
          Text(
            '$name ${style.fontSize!.round()}/${(style.fontSize! * style.height!).round()}',
            style: t.caption.copyWith(color: colors.textTertiary),
          ),
        ],
      ),
    );
    return GalleryScaffold(
      title: 'Tipografi',
      lead: 'Inter her şey için; Fraunces yalnızca anlar için',
      children: [
        row('display', t.display, 'Bugün'),
        row('title1', t.title1, 'Oyna'),
        row('title2', t.title2, 'Birlikte hikâyeniz'),
        row('title3', t.title3, 'Temalar'),
        row('headline', t.headline, 'Hangisini seçerdin?'),
        row('body', t.body, 'Cevabın, o da cevaplayana kadar gizli.'),
        row(
          'callout',
          t.callout,
          'Her gün bir soru, iki cevap.',
          color: colors.textSecondary,
        ),
        row('subhead', t.subhead, 'Pazar · 3 dk', color: colors.textSecondary),
        row(
          'footnote',
          t.footnote,
          'Cevaplar uçtan uca özel.',
          color: colors.textTertiary,
        ),
        row('caption', t.caption, '2 saat önce', color: colors.textTertiary),
        row(
          'overline',
          t.overline,
          'BUGÜN · DERİN',
          color: colors.textTertiary,
        ),
        row('button', t.button, 'Devam et'),
        row('number', t.tabular(t.number), '1.236'),
        _section,
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('812', style: t.heroNumeral.copyWith(color: colors.onPaper)),
              Text(
                'gün birlikte',
                style: t.subhead.copyWith(color: colors.onPaperSecondary),
              ),
              const SizedBox(height: AtchaSpace.xl),
              Text(
                'İkiniz de aynı yeri seçtiniz.',
                style: t.moment.copyWith(color: colors.onPaper),
              ),
              const SizedBox(height: AtchaSpace.sm),
              Text(
                'moment 38/44 · heroNumeral 112 — yalnızca dört anda',
                style: t.caption.copyWith(color: colors.onPaperTertiary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class IconsPage extends StatelessWidget {
  const IconsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    const regular = [
      AtchaIcons.today,
      AtchaIcons.play,
      AtchaIcons.us,
      AtchaIcons.heart,
      AtchaIcons.meToo,
      AtchaIcons.didntKnow,
      AtchaIcons.letsTalk,
      AtchaIcons.reactions,
      AtchaIcons.games,
      AtchaIcons.themes,
      AtchaIcons.guides,
      AtchaIcons.insights,
      AtchaIcons.dateIdeas,
      AtchaIcons.camera,
      AtchaIcons.gallery,
      AtchaIcons.calendar,
      AtchaIcons.countdown,
      AtchaIcons.gift,
      AtchaIcons.sparkle,
      AtchaIcons.crown,
      AtchaIcons.lock,
      AtchaIcons.chat,
      AtchaIcons.bookmark,
      AtchaIcons.share,
      AtchaIcons.settings,
      AtchaIcons.notifications,
      AtchaIcons.search,
      AtchaIcons.filter,
      AtchaIcons.edit,
      AtchaIcons.delete,
      AtchaIcons.add,
      AtchaIcons.close,
      AtchaIcons.back,
      AtchaIcons.chevron,
      AtchaIcons.check,
      AtchaIcons.copy,
      AtchaIcons.link,
      AtchaIcons.location,
      AtchaIcons.send,
      AtchaIcons.retry,
      AtchaIcons.waiting,
      AtchaIcons.failed,
      AtchaIcons.offline,
      AtchaIcons.privacy,
      AtchaIcons.flirty,
      AtchaIcons.coffee,
      AtchaIcons.wine,
      AtchaIcons.film,
    ];
    const selected = [
      AtchaIcons.today,
      AtchaIcons.play,
      AtchaIcons.us,
      AtchaIcons.heart,
      AtchaIcons.save,
      AtchaIcons.star,
      AtchaIcons.notifications,
    ];
    const duo = [
      AtchaIcons.predict,
      AtchaIcons.whoMore,
      AtchaIcons.wouldYouRather,
      AtchaIcons.thisOrThat,
      AtchaIcons.whatWouldYouDo,
      AtchaIcons.redGreen,
      AtchaIcons.guess,
      AtchaIcons.guides,
    ];
    const families = AtchaFamily.values;
    return GalleryScaffold(
      title: 'İkonlar',
      lead: 'Phosphor: düz arayüz, dolu seçili, çift ton karolar',
      children: [
        Wrap(
          spacing: AtchaSpace.lg + 2,
          runSpacing: AtchaSpace.lg,
          children: [
            for (final icon in regular)
              Icon(icon, size: 24, color: colors.textPrimary),
          ],
        ),
        _section,
        const _Label('Seçili: dolu'),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final icon in selected) ...[
              Icon(icon, size: 24, color: colors.textTertiary),
              Icon(
                AtchaIcons.fillOf(icon),
                size: 24,
                color: colors.textPrimary,
              ),
            ],
          ],
        ),
        _section,
        const _Label('Çift ton: oyun aileleri'),
        Wrap(
          spacing: AtchaSpace.md,
          runSpacing: AtchaSpace.md,
          children: [
            for (var i = 0; i < duo.length; i++)
              IconBadge(
                icon: duo[i],
                color: colors.family(families[i]).ink,
                size: 64,
              ),
          ],
        ),
        _section,
        Row(
          children: [
            AtchaIcon(
              AtchaIcons.crown,
              variant: AtchaIconVariant.duotone,
              color: colors.champagne,
              size: 40,
            ),
            const SizedBox(width: AtchaSpace.md),
            Text(
              'Atcha+',
              style: type.title3.copyWith(color: colors.champagne),
            ),
          ],
        ),
      ],
    );
  }
}

const you = AnswerSide(name: 'Sen', role: AvatarRole.you, initial: 'Selman');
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
            style: context.type.subhead.copyWith(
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
      backdrop: AtchaBackdropVariant.stage,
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
        Text(
          'İkiniz de aynı akşamı hatırladınız.',
          style: context.type.moment.copyWith(
            color: context.colors.textPrimary,
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        Text(
          'Bana en çok ne zaman güvendiğini hissettin?',
          style: context.type.callout.copyWith(
            color: context.colors.textSecondary,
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

class NavigationPage extends StatelessWidget {
  const NavigationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GalleryScaffold(
      title: 'Ayarlar',
      bottom: AtchaNavBar(
        currentIndex: 2,
        onSelected: (_) {},
        destinations: [
          AtchaNavDestination(icon: AtchaIcons.today, label: l10n.navToday),
          AtchaNavDestination(
            icon: AtchaIcons.play,
            label: l10n.navPlay,
            hasNews: true,
          ),
          AtchaNavDestination(icon: AtchaIcons.us, label: l10n.navUs),
        ],
      ),
      children: [
        const AtchaListGroup(
          title: 'Hesap',
          children: [
            AtchaListTile(
              title: 'Profil',
              leading: AtchaIcons.profile,
              onPressed: _noop,
            ),
            AtchaListTile(
              title: 'Dil',
              leading: AtchaIcons.settings,
              value: 'Türkçe',
              onPressed: _noop,
            ),
            AtchaListTile(
              title: 'Atcha+',
              leading: AtchaIcons.crown,
              value: 'Aylık',
              onPressed: _noop,
            ),
          ],
        ),
        _section,
        AtchaListGroup(
          title: 'Bildirimler',
          children: [
            AtchaSwitchTile(
              title: 'Hatırlatma',
              subtitle: 'Günde en fazla bir kez',
              leading: AtchaIcons.notifications,
              value: true,
              onChanged: (_) {},
            ),
            AtchaSwitchTile(
              title: 'Flörtöz sorular',
              leading: AtchaIcons.flirty,
              value: false,
              onChanged: (_) {},
            ),
          ],
        ),
        _section,
        const AtchaListGroup(
          children: [
            AtchaListTile(
              title: 'Hesabımı sil',
              leading: AtchaIcons.deleteAccount,
              destructive: true,
              onPressed: _noop,
            ),
          ],
        ),
      ],
    );
  }
}

/// The nav bar as a floating pill on a wide screen, with a top bar.
class WideNavigationPage extends StatelessWidget {
  const WideNavigationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      extendBody: true,
      bottomNavigationBar: AtchaNavBar(
        currentIndex: 1,
        onSelected: (_) {},
        destinations: [
          AtchaNavDestination(icon: AtchaIcons.today, label: l10n.navToday),
          AtchaNavDestination(icon: AtchaIcons.play, label: l10n.navPlay),
          AtchaNavDestination(icon: AtchaIcons.us, label: l10n.navUs),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            AtchaTopBar(
              leading: const AtchaBackButton(onPressed: _noop),
              title: 'Temalar',
              actions: [
                AtchaIconButton(
                  icon: AtchaIcons.search,
                  semanticLabel: 'Ara',
                  style: AtchaIconButtonStyle.glass,
                  size: 40,
                  onPressed: () {},
                ),
              ],
            ),
            const SizedBox(height: AtchaSpace.xl),
            AtchaCenteredColumn.hub(
              child: AtchaGrid(
                minTileWidth: 200,
                children: [
                  for (final family in AtchaFamily.values.take(4))
                    FeatureTile(
                      title: family.name,
                      subtitle: '12 soru',
                      icon: AtchaIcons.sparkle,
                      world: context.colors.family(family),
                      height: 140,
                      onPressed: _noop,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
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
                  Row(
                    children: [
                      const PairedAvatars(
                        yourName: 'Selman',
                        partnerName: 'Hilal',
                        size: 40,
                      ),
                      const SizedBox(width: AtchaSpace.md),
                      Expanded(
                        child: Text(
                          '812 gündür birlikte · 146 soru',
                          style: context.type.subhead.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AtchaSpace.xl),
                  const AtchaListGroup(
                    children: [
                      AtchaListTile(
                        title: 'Profil',
                        leading: AtchaIcons.profile,
                        onPressed: _noop,
                      ),
                      AtchaListTile(
                        title: 'Ayarlar',
                        leading: AtchaIcons.settings,
                        onPressed: _noop,
                      ),
                    ],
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
                      Text(
                        'Geri bildirim',
                        style: context.type.title1.copyWith(
                          color: context.colors.textPrimary,
                        ),
                      ),
                      _section,
                      const EmptyState(
                        title: 'Henüz bir anı yok',
                        message: 'İlk fotoğrafınızı ya da notunuzu ekleyin; hikâyeniz buradan başlar.',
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
                        child: Row(
                          children: [
                            const SkeletonBox(
                              width: 56,
                              height: 56,
                              radius: AtchaRadius.mdAll,
                            ),
                            const SizedBox(width: AtchaSpace.lg),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SkeletonBox(width: 120, height: 12),
                                  const SizedBox(height: AtchaSpace.sm),
                                  SkeletonBox.lines(2, height: 10),
                                ],
                              ),
                            ),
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
                      _section,
                      const EmptyState(
                        title: 'Kaydedilen cevap yok',
                        message: 'Bir cevabı kaydedince burada saklanır.',
                        icon: AtchaIcons.bookmark,
                        centered: true,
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

/// A realistic Today (you answered, your partner hasn't) to judge the
/// system as a whole: header, the stage with a paper card, one quiet line,
/// the glass nav.
class TodayCompositionPage extends StatelessWidget {
  const TodayCompositionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    return AtchaBackdrop.stage(
      child: Scaffold(
        extendBody: true,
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
              AtchaSpace.x5l + AtchaSpace.xl,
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
                          Text(
                            'Perşembe, 1 Ekim',
                            style: type.subhead.copyWith(
                              color: colors.textTertiary,
                            ),
                          ),
                          Text(
                            'Bugün',
                            style: type.title1.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const PairedAvatars(
                      yourName: 'Selman',
                      partnerName: 'Hilal',
                      onPressed: _noop,
                    ),
                  ],
                ),
                const SizedBox(height: AtchaSpace.x2l),
                PaperCard(
                  stack: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Eyebrow.parts(const ['Günün sorusu', 'Derin']),
                      const SizedBox(height: AtchaSpace.md),
                      Text(
                        'Birlikte geçirdiğimiz en sıradan ama en güzel gün hangisiydi?',
                        style: type.title2.copyWith(color: colors.onPaper),
                      ),
                      const SizedBox(height: AtchaSpace.xl),
                      const LockedAnswer(side: partner, answered: false),
                      const SizedBox(height: AtchaSpace.lg),
                      Text(
                        'Cevabın hazır. Hilal de cevaplayınca ikisi birlikte açılacak.',
                        style: type.subhead.copyWith(
                          color: colors.onPaperSecondary,
                        ),
                      ),
                      const SizedBox(height: AtchaSpace.xl),
                      const AtchaButton.secondary(
                        label: 'Cevabını düzenle',
                        icon: AtchaIcons.edit,
                        onPressed: _noop,
                        compact: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AtchaSpace.xl),
                const StatusLine(
                  kind: StatusKind.waiting,
                  label: 'Hilal henüz cevaplamadı',
                ),
                const SizedBox(height: AtchaSpace.x2l),
                SectionHeader(
                  title: 'Beklerken',
                  actionLabel: l10n.commonSeeAll,
                  onAction: _noop,
                ),
                const SizedBox(height: AtchaSpace.lg),
                Row(
                  children: [
                    Expanded(
                      child: FeatureTile(
                        title: 'Hilal ne yazdı?',
                        subtitle: 'Tahmin et',
                        icon: AtchaIcons.predict,
                        world: colors.family(AtchaFamily.predict),
                        height: 132,
                        onPressed: _noop,
                      ),
                    ),
                    const SizedBox(width: AtchaSpace.md),
                    Expanded(
                      child: FeatureTile(
                        title: 'Bu mu, şu mu?',
                        subtitle: '3 dk',
                        icon: AtchaIcons.thisOrThat,
                        world: colors.family(AtchaFamily.thisOrThat),
                        height: 132,
                        onPressed: _noop,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
