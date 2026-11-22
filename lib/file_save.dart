import 'dart:typed_data';

import 'file_save_stub.dart' if (dart.library.js_interop) 'file_save_web.dart' as impl;

/// Hands [bytes] to the viewer as a file named [name], the browser's own
/// download. False where the app can't (outside the browser).
Future<bool> saveFile(String name, Uint8List bytes, String mime) => impl.saveFile(name, bytes, mime);
