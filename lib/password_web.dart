import 'dart:convert';
import 'dart:js_interop';
import 'dart:math';
import 'dart:typed_data';

@JS('crypto.subtle')
external _Subtle get _subtle;

extension type _Subtle(JSObject _) implements JSObject {
  external JSPromise<JSObject> importKey(String format, JSUint8Array data,
      String algorithm, bool extractable, JSArray<JSString> usages);
  external JSPromise<JSArrayBuffer> deriveBits(JSObject options, JSObject key, int length);
}

Future<String> passwordHash(String password, [String? existing]) async {
  final random = Random.secure();
  final salt = existing?.split(':').first ??
      base64Encode(List.generate(16, (_) => random.nextInt(256)));
  final key = await _subtle.importKey('raw',
      Uint8List.fromList(utf8.encode(password)).toJS, 'PBKDF2', false,
      ['deriveBits'.toJS].toJS).toDart;
  final options = {'name':'PBKDF2','hash':'SHA-256','iterations':100000,
    'salt':base64Decode(salt).toJS}.jsify() as JSObject;
  final bytes = await _subtle.deriveBits(options, key, 256).toDart;
  return '$salt:${base64Encode(bytes.toDart.asUint8List())}';
}
