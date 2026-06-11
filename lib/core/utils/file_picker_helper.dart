import 'package:file_picker/file_picker.dart';

class FilePickerHelper {
  static Future<PlatformFile?> pickFinanceFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['csv', 'xlsx', 'xls', 'pdf'],
      withData: true,
    );
    return result?.files.single;
  }
}
