import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../dados/repositorios/repositorio_clientes.dart';
import '../../dados/repositorios/repositorio_lembretes.dart';
import '../../provedores/provedor_agenda.dart';
import '../../provedores/provedor_clientes.dart';
import 'servico_notificacao.dart';
import 'servico_preferencias.dart';

final servicoLimpezaDadosProvider = Provider<ServicoLimpezaDados>((ref) {
  final repositorioClientes = ref.watch(repositorioClientesProvider);
  final repositorioLembretes = ref.watch(repositorioLembretesProvider);
  final preferencias = ref.watch(servicoPreferenciasProvider);
  final notificacao = ref.watch(servicoNotificacaoProvider);
  return ServicoLimpezaDados(
    ref,
    repositorioClientes,
    repositorioLembretes,
    preferencias,
    notificacao,
  );
});

class ServicoLimpezaDados {
  ServicoLimpezaDados(
    this._ref,
    this._repositorioClientes,
    this._repositorioLembretes,
    this._preferencias,
    this._notificacao,
  );

  final Ref _ref;
  final RepositorioClientes _repositorioClientes;
  final RepositorioLembretes _repositorioLembretes;
  final ServicoPreferencias _preferencias;
  final ServicoNotificacao _notificacao;

  Future<void> limparBaseOperacional() async {
    await _repositorioLembretes.limparTudo();
    await _repositorioClientes.limparTudo();
    await _preferencias.limparDadosOperacionais();
    await _notificacao.cancelarTodas();

    _ref.read(provedorClientes).recarregarCidades();
    _ref.read(provedorAgenda).recarregar();
  }
}
