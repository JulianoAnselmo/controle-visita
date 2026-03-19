import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../servicos/servico_conectividade.dart';

final conexaoProvider = StreamProvider<bool>((ref) {
  return ref.read(servicoConectividadeProvider).observarConexao();
});
