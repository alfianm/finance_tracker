import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

Future<String> saveCsvFile({
  required String fileName,
  required String contents,
}) async {
  final directory = await getApplicationDocumentsDirectory();
  final file = File(path.join(directory.path, fileName));
  await file.writeAsString(contents, flush: true);
  return file.path;
}
