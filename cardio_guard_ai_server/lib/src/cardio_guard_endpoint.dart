
import 'dart:convert';
import 'dart:io';

import 'package:serverpod/serverpod.dart';

class CardioGuardEndpoint extends Endpoint {
  Future<String> assess(
    Session session,
    String payloadJson,
  ) async {
    final client = HttpClient();

    try {
      final uri = Uri.parse('http://127.0.0.1:8000/assess');

      final request = await client.postUrl(uri);

      request.headers.contentType = ContentType.json;
      request.write(payloadJson);

      final response = await request.close();
      final responseBody = await response
          .transform(utf8.decoder)
          .join();

      if (response.statusCode != 200) {
        throw Exception(
          'Prediction service returned status ${response.statusCode}',
        );
      }

      // Return the FastAPI response as JSON text.
      return responseBody;
    } finally {
      client.close();
    }
  }
}
