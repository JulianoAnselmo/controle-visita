import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final servicoConectividadeProvider = Provider<ServicoConectividade>((ref) {
  return ServicoConectividade();
});

class ServicoConectividade {
  final _conectividade = Connectivity();

  Stream<bool> observarConexao() {
    return _conectividade.onConnectivityChanged.map((dynamic resultados) {
      if (resultados is List<ConnectivityResult>) {
        return !resultados.contains(ConnectivityResult.none);
      }

      if (resultados is ConnectivityResult) {
        return resultados != ConnectivityResult.none;
      }

      return false;
    });
  }
}
