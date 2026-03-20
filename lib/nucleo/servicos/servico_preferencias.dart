import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../dominio/entidades/agenda_semanal.dart';

final servicoPreferenciasProvider = Provider<ServicoPreferencias>((ref) {
  return ServicoPreferencias();
});

class ServicoPreferencias {
  static const _chaveHorarioNotificacao = 'horario_notificacao';
  static const _chaveCidades = 'cidades_cadastradas';
  static const _chaveAgendaSemanal = 'agenda_semanal';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _obterPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<void> inicializar() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // --- Horario ---

  Future<void> salvarHorarioNotificacao(String horario) async {
    final prefs = await _obterPrefs();
    await prefs.setString(_chaveHorarioNotificacao, horario);
  }

  String obterHorarioNotificacao() {
    return _prefs?.getString(_chaveHorarioNotificacao) ?? '08:00';
  }

  // --- Cidades ---

  Future<void> salvarCidades(List<String> cidades) async {
    final prefs = await _obterPrefs();
    await prefs.setStringList(_chaveCidades, cidades);
  }

  List<String> obterCidades() {
    return _prefs?.getStringList(_chaveCidades) ?? <String>[];
  }

  // --- Agenda Semanal ---

  Future<void> salvarAgendaSemanal(List<VinculoDiaCidade> vinculos) async {
    final prefs = await _obterPrefs();
    final listaJson =
        vinculos.map((v) => jsonEncode(v.toJson())).toList();
    await prefs.setStringList(_chaveAgendaSemanal, listaJson);
  }

  List<VinculoDiaCidade> obterAgendaSemanal() {
    final listaJson =
        _prefs?.getStringList(_chaveAgendaSemanal) ?? <String>[];
    return listaJson.map((json) {
      final mapa = jsonDecode(json) as Map<String, dynamic>;
      return VinculoDiaCidade.fromJson(mapa);
    }).toList();
  }

  List<String> obterCidadesDoDia(DiaSemana dia) {
    final vinculos = obterAgendaSemanal();
    return vinculos
        .where((v) => v.dia == dia)
        .map((v) => v.cidade)
        .toList();
  }

  Future<void> limparDadosOperacionais() async {
    final prefs = await _obterPrefs();
    await prefs.remove(_chaveCidades);
    await prefs.remove(_chaveAgendaSemanal);
    await prefs.remove(_chaveHorarioNotificacao);
  }
}
