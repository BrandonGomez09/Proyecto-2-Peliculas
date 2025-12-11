import 'package:http/http.dart' as http;

class HttpClient {
  // Instancia privada y estática.
  static final HttpClient _instance = HttpClient._internal();
  late final http.Client client;

  factory HttpClient() {
    return _instance;
  }

  // Constructor privado.
  HttpClient._internal() {
    client = http.Client();
  }

  // Método para cerrar el cliente cuando ya no se necesite.
  void dispose() {
    client.close();
  }
}