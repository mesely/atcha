import '../../../../design/design.dart';
import '../../domain/review_items.dart';

/// The icon and hue a topic of the review wears on its row (a tile of the
/// board's own thread-line icons): what the topic is about, never how it
/// went.
({String icon, AtHue hue}) constructTile(ReviewConstruct c) => switch (c) {
  ReviewConstruct.understanding => (icon: AtIcons.talk, hue: AtHue.rose),
  ReviewConstruct.appreciation => (icon: AtIcons.gift, hue: AtHue.saffron),
  ReviewConstruct.time => (icon: AtIcons.clock, hue: AtHue.cini),
  ReviewConstruct.support => (icon: AtIcons.hand, hue: AtHue.coral),
  ReviewConstruct.repair => (icon: AtIcons.link, hue: AtHue.kraft),
  ReviewConstruct.closeness => (icon: AtIcons.heart, hue: AtHue.nar),
  ReviewConstruct.autonomy => (icon: AtIcons.user, hue: AtHue.lav),
  ReviewConstruct.load => (icon: AtIcons.sprout, hue: AtHue.sage),
  ReviewConstruct.outside => (icon: AtIcons.globe, hue: AtHue.kraft),
  ReviewConstruct.digital => (icon: AtIcons.bell, hue: AtHue.cini),
  ReviewConstruct.future => (icon: AtIcons.flag, hue: AtHue.lav),
  ReviewConstruct.play => (icon: AtIcons.puzzle, hue: AtHue.coral),
  ReviewConstruct.reflection => (icon: AtIcons.book, hue: AtHue.kraft),
  ReviewConstruct.context => (icon: AtIcons.calendar, hue: AtHue.saffron),
};
