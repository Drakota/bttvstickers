import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Emote images never finish loading, so tests don't depend on the network
class _PendingHttpClient extends Fake implements HttpClient {
  @override
  set autoUncompress(bool value) {}

  @override
  Future<HttpClientRequest> getUrl(Uri url) =>
      Completer<HttpClientRequest>().future;
}

class PendingHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _PendingHttpClient();
}
