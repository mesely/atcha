# Linux Flutter verification

Run the existing widget tests and golden comparisons in an isolated Linux
container, using the same Flutter revision as the local SDK:

```sh
tool/flutter_linux/run.sh --reporter expanded
```

Pass normal `flutter test` arguments to select tests. Concurrency defaults to
two to fit alongside the local backend in Docker's memory allowance. Set `ATCHA_FLUTTER_SDK`
to a Git-backed Flutter checkout if `flutter` is not on the path.
`ATCHA_FLUTTER_CONCURRENCY=1` uses a single worker on memory-constrained hosts.

The default is Linux x86_64, matching the golden reference platform. On an
Apple Silicon machine Docker emulates x86_64, so it runs more slowly. Override
`ATCHA_FLUTTER_PLATFORM=linux/arm64` for a native run on Apple Silicon. Verify
unchanged reference goldens before relying on an alternate architecture.
ARM can differ by one color level in shader blends even when text and layout
match. Keep reference comparisons on x86_64 when this happens; do not refresh
unchanged references to accommodate the alternate architecture.

The script clones the SDK without its macOS engine cache and downloads Linux
artifacts through Flutter's normal tool. Its app copy, SDK, packages, and build
outputs live under ignored `tool/.stack/linux_flutter_<architecture>/`. Separate
SDK and build caches prevent binaries from one architecture leaking into another.
`ATCHA_FLUTTER_STATE` overrides this working directory;
`ATCHA_FLUTTER_PUB_CACHE` optionally shares a downloaded package cache. It leaves the original
app checkout, golden references, macOS build outputs, and backend containers
untouched. Remove this ignored directory to reclaim the runner's disk space.

If the source SDK revision changes, move its isolated `sdk` directory aside
before rerunning. The revision check prevents an old cached SDK from silently
validating newer app work.

Screenshot tests can also use this runner. `SCREENS_DEVICES`,
`SCREENS_TEXT_SCALE`, and `SCREENS_BRIGHTNESS` pass through to Linux; generated
PNGs remain in the isolated app's `screenshots/` directory by default. Set
`SCREENS_OUT` to a host directory to write renders directly there without a
second copy. For example:

```sh
ATCHA_FLUTTER_PLATFORM=linux/arm64 SCREENS_DEVICES=full \
  SCREENS_OUT="$PWD/screenshots/_linux/full" \
  tool/flutter_linux/run.sh screens_test/us_screens_test.dart
```
