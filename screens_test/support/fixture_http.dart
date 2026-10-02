import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

/// Host of the fake signed URLs the screenshot world hands out.
const fixtureHost = 'fixtures.atcha.test';

/// The fake signed URL for a fixture image in `screens_test/fixtures/photos`.
String fixturePhotoUrl(String fileName) =>
    'https://$fixtureHost/photos/$fileName';

/// Serves `https://fixtures.atcha.test/photos/<file>` from
/// `screens_test/fixtures/photos/` and answers 404 to everything else, so
/// `NetworkImage` (and any `HttpClient` user) shows real photos in renders
/// without touching the network. Files are read once, synchronously, up
/// front: responses never wait on real I/O inside a widget test.
class FixtureHttpOverrides extends HttpOverrides {
  FixtureHttpOverrides(Directory photos)
    : _files = {
        if (photos.existsSync())
          for (final f in photos.listSync().whereType<File>())
            f.uri.pathSegments.last: f.readAsBytesSync(),
      };

  final Map<String, Uint8List> _files;

  List<String> get photoNames => _files.keys.toList()..sort();

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      _FixtureClient(_files);
}

class _FixtureClient implements HttpClient {
  _FixtureClient(this._files);

  final Map<String, Uint8List> _files;

  @override
  bool autoUncompress = true;

  Future<HttpClientRequest> _open(Uri url) async {
    Uint8List? body;
    if (url.host == fixtureHost && url.pathSegments.length == 2) {
      body = _files[url.pathSegments.last];
    }
    return _FixtureRequest(url, body);
  }

  @override
  Future<HttpClientRequest> getUrl(Uri url) => _open(url);

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) => _open(url);

  @override
  Future<HttpClientRequest> get(String host, int port, String path) =>
      _open(Uri(scheme: 'https', host: host, port: port, path: path));

  @override
  void close({bool force = false}) {}

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}

class _FixtureRequest implements HttpClientRequest {
  _FixtureRequest(this.uri, this._body);

  @override
  final Uri uri;
  final Uint8List? _body;

  @override
  final HttpHeaders headers = _NoHeaders();

  @override
  Future<HttpClientResponse> close() async => _FixtureResponse(_body);

  @override
  Future<HttpClientResponse> get done => close();

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}

class _FixtureResponse extends Stream<List<int>> implements HttpClientResponse {
  _FixtureResponse(this._body);

  final Uint8List? _body;

  @override
  int get statusCode => _body == null ? HttpStatus.notFound : HttpStatus.ok;

  @override
  int get contentLength => _body?.length ?? 0;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  HttpHeaders get headers => _NoHeaders();

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream<List<int>>.fromIterable([?_body]).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}

class _NoHeaders implements HttpHeaders {
  @override
  Object? noSuchMethod(Invocation invocation) => null;
}
