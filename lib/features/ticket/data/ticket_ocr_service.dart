import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class TicketOcrService {
  final ImagePicker _picker = ImagePicker();
  final TextRecognizer _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  Future<String?> leerTicket() async {
    final foto = await _picker.pickImage(source: ImageSource.camera, imageQuality: 90);
    if (foto == null) return null;
    final resultado = await _recognizer.processImage(InputImage.fromFilePath(foto.path));
    return resultado.text;
  }

  Future<void> cerrar() => _recognizer.close();
}
