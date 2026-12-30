export 'deep_links_stub.dart'
    if (dart.library.js_interop) 'deep_links_web.dart'
    if (dart.library.io) 'deep_links_io.dart';
