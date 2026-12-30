export 'native_share_stub.dart'
    if (dart.library.js_interop) 'native_share_web.dart'
    if (dart.library.io) 'native_share_io.dart';
