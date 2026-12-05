import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../sms/sms_parser.dart';
import 'receipt_parser.dart';

/// Takes or picks a receipt photo, reads it on the device (no upload) and
/// opens a new transaction prefilled from it. Nothing is saved until the
/// user confirms the form.
Future<void> scanReceipt(BuildContext context) async {
  final l = AppLocalizations.of(context);
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(l.takePhoto),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l.chooseFromGallery),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
        ],
      ),
    ),
  );
  if (source == null) return;
  ParsedSms? receipt;
  try {
    final photo = await ImagePicker().pickImage(source: source);
    if (photo == null) return; // cancelled
    final recognizer = TextRecognizer();
    try {
      final result = await recognizer.processImage(
        InputImage.fromFilePath(photo.path),
      );
      receipt = parseReceipt(
        receiptText([
          for (final b in result.blocks)
            for (final line in b.lines) (line.boundingBox, line.text),
        ]),
      );
    } finally {
      await recognizer.close();
    }
  } on PlatformException {
    // Camera or photos access denied, or the image could not be read.
  }
  if (!context.mounted) return;
  if (receipt == null) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l.receiptUnreadable)));
    return;
  }
  context.push('/transactions/new', extra: receipt);
}
