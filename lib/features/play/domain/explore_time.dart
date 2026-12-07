import '../../question/domain/activity_item.dart';

/// The minutes of a round of [roundSize] questions: a quick pick of two
/// sides takes about 36 seconds a question in the "Eşleşme" family and 24 in
/// the "Hangimiz" one (the catalogue carries the size of a round, not its
/// minutes; five questions read "3 dk" and "2 dk").
int roundMinutes(CompareMode mode, int roundSize) {
  final seconds = mode == CompareMode.who ? 24 : 36;
  final minutes = (roundSize * seconds / 60).round();
  return minutes < 1 ? 1 : minutes;
}
