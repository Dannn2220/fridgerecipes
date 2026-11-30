import 'dart:io';

import 'package:google_mlkit_translation/google_mlkit_translation.dart';

class TranslationService {
  Future<List<String>> traducirTextos(List<String> textos) async {
    // ML Kit solo se utiliza en Android. En Windows se conserva el texto original.
    if (!Platform.isAndroid || textos.isEmpty) {
      return textos;
    }

    final traductor = OnDeviceTranslator(
      sourceLanguage: TranslateLanguage.english,
      targetLanguage: TranslateLanguage.spanish,
    );

    try {
      final traducidos = <String>[];

      for (final texto in textos) {
        if (texto.trim().isEmpty) {
          traducidos.add(texto);
          continue;
        }

        try {
          traducidos.add(await traductor.translateText(texto));
        } catch (_) {
          // Si falla una traducción, mostramos el texto original.
          traducidos.add(texto);
        }
      }

      return traducidos;
    } finally {
      await traductor.close();
    }
  }
}
