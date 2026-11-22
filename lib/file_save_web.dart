import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

Future<bool> saveFile(String name, Uint8List bytes, String mime) async {
  try {
    final opts = JSObject()..['type'] = mime.toJS;
    final blob = (globalContext['Blob'] as JSFunction).callAsConstructor<JSObject>([bytes.toJS].toJS, opts);
    final url = (globalContext['URL'] as JSObject).callMethod<JSString>('createObjectURL'.toJS, blob);
    final doc = globalContext['document'] as JSObject;
    final a = doc.callMethod<JSObject>('createElement'.toJS, 'a'.toJS)
      ..['href'] = url
      ..['download'] = name.toJS;
    final body = doc['body'] as JSObject;
    body.callMethod('appendChild'.toJS, a);
    a.callMethod('click'.toJS);
    a.callMethod('remove'.toJS);
    // the browser has taken the file; the address can go a little later
    Timer(const Duration(seconds: 30), () => (globalContext['URL'] as JSObject).callMethod('revokeObjectURL'.toJS, url));
    return true;
  } catch (_) {
    return false;
  }
}
