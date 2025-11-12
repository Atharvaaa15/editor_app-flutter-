import 'package:file_picker/file_picker.dart';

Future<String?> pickVideoFile() async {
  try {
    final result = await FilePicker.platform.pickFiles(type: FileType.video);
    if (result != null && result.files.single.path != null) {
      return result.files.single.path!;
    } else {
      return null; // user canceled
    }
  } catch (e) {
    return null;
  }
}
