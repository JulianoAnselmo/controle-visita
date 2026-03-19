import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../dominio/entidades/agenda_semanal.dart';
import '../nucleo/servicos/servico_preferencias.dart';

final provedorAgenda = ChangeNotifierProvider((ref) {
  final preferencias = ref.watch(servicoPreferenciasProvider);
  return EstadoAgenda(preferencias);
});

class EstadoAgenda extends ChangeNotifier {
  EstadoAgenda(this._preferencias) {
    recarregar();
  }

  final ServicoPreferencias _preferencias;
  final List<VinculoDiaCidade> _vinculos = [];

  /// Recarrega vinculos do SharedPreferences
  void recarregar() {
    _vinculos.clear();
    _vinculos.addAll(_preferencias.obterAgendaSemanal());
    notifyListeners();
  }

  /// Todas as cidades vinculadas a um dia
  List<String> cidadesDoDia(DiaSemana dia) {
    return _vinculos
        .where((v) => v.dia == dia)
        .map((v) => v.cidade)
        .toList();
  }

  /// Todos os dias vinculados a uma cidade
  List<DiaSemana> diasDaCidade(String cidade) {
    return _vinculos
        .where((v) => v.cidade.toLowerCase() == cidade.toLowerCase())
        .map((v) => v.dia)
        .toList();
  }

  /// Mapa completo: dia -> [cidades]
  Map<DiaSemana, List<String>> get agendaCompleta {
    final mapa = <DiaSemana, List<String>>{};
    for (final dia in DiaSemana.values) {
      mapa[dia] = cidadesDoDia(dia);
    }
    return mapa;
  }

  /// Cidades do dia de hoje
  List<String> get cidadesDeHoje => cidadesDoDia(DiaSemana.deHoje());

  /// Adiciona vinculo (se ja existir, ignora)
  Future<void> vincularCidade(DiaSemana dia, String cidade) async {
    final jaExiste = _vinculos.any(
      (v) => v.dia == dia && v.cidade.toLowerCase() == cidade.toLowerCase(),
    );
    if (jaExiste) return;

    _vinculos.add(VinculoDiaCidade(dia: dia, cidade: cidade));
    await _preferencias.salvarAgendaSemanal(_vinculos);
    notifyListeners();
  }

  /// Remove vinculo especifico
  Future<void> desvincularCidade(DiaSemana dia, String cidade) async {
    _vinculos.removeWhere(
      (v) => v.dia == dia && v.cidade.toLowerCase() == cidade.toLowerCase(),
    );
    await _preferencias.salvarAgendaSemanal(_vinculos);
    notifyListeners();
  }

  /// Remove todos vinculos de uma cidade
  Future<void> removerTodosVinculos(String cidade) async {
    _vinculos.removeWhere(
      (v) => v.cidade.toLowerCase() == cidade.toLowerCase(),
    );
    await _preferencias.salvarAgendaSemanal(_vinculos);
    notifyListeners();
  }

  /// Verifica se uma cidade esta vinculada a um dia
  bool estaVinculada(DiaSemana dia, String cidade) {
    return _vinculos.any(
      (v) => v.dia == dia && v.cidade.toLowerCase() == cidade.toLowerCase(),
    );
  }
}
