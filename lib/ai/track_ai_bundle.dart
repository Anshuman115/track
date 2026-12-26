import 'dart:io';

import 'package:path_provider/path_provider.dart';

const _fileName = 'track_ai_sms_bundle.txt';

/// Writes the prompt and SMS to one private cache file for the share sheet.
Future<String> writeAiBundle(String prompt) async {
  final file = await _bundle();
  await file.writeAsString(prompt);
  return file.path;
}

/// Removes the SMS bundle, and the copy the share sheet leaves behind.
Future<void> deleteAiBundles() async {
  final file = await _bundle();
  if (await file.exists()) await file.delete();
  final shared = Directory('${file.parent.path}/share_plus');
  if (await shared.exists()) await shared.delete(recursive: true);
}

Future<File> _bundle() async =>
    File('${(await getTemporaryDirectory()).path}/$_fileName');
