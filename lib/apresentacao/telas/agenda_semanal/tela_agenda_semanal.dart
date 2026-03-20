import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../componentes/menu_conta_appbar.dart';
import '../../../dominio/entidades/agenda_semanal.dart';
import '../../../nucleo/tema/tema_app.dart';
import '../../../provedores/provedor_agenda.dart';
import '../../../provedores/provedor_clientes.dart';

class TelaAgendaSemanal extends ConsumerWidget {
  const TelaAgendaSemanal({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agenda = ref.watch(provedorAgenda);
    final estado = ref.watch(provedorClientes);
    final cidades = estado.cidadesDisponiveis;
    final agendaCompleta = agenda.agendaCompleta;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Roteiro semanal'),
        elevation: 0,
        actions: const [MenuContaAppBar()],
      ),
      body: cidades.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.map_outlined, size: 56, color: Colors.grey[350]),
                    const SizedBox(height: 14),
                    const Text(
                      'Cadastre cidades primeiro',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 6),
                     Text(
                      'Acesse o menu > Configuracoes > Gerenciar cidades',
                      style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: DiaSemana.values.length,
              itemBuilder: (context, index) {
                final dia = DiaSemana.values[index];
                final cidadesDoDia = agendaCompleta[dia] ?? [];
                final ehHoje = dia == DiaSemana.deHoje();

                // Conta clientes do dia
                final totalClientes = cidadesDoDia.isEmpty
                    ? 0
                    : estado.clientes
                        .where((c) => cidadesDoDia.any((cd) =>
                            cd.toLowerCase() == c.cidade.toLowerCase()))
                        .length;

                return _CartaoDia(
                  dia: dia,
                  cidadesDoDia: cidadesDoDia,
                  todasCidades: cidades,
                  ehHoje: ehHoje,
                  totalClientes: totalClientes,
                  aoVincular: (cidade) async {
                    await ref
                        .read(provedorAgenda)
                        .vincularCidade(dia, cidade);
                  },
                  aoDesvincular: (cidade) async {
                    await ref
                        .read(provedorAgenda)
                        .desvincularCidade(dia, cidade);
                  },
                );
              },
            ),
    );
  }
}

class _CartaoDia extends StatelessWidget {
  const _CartaoDia({
    required this.dia,
    required this.cidadesDoDia,
    required this.todasCidades,
    required this.ehHoje,
    required this.totalClientes,
    required this.aoVincular,
    required this.aoDesvincular,
  });

  final DiaSemana dia;
  final List<String> cidadesDoDia;
  final List<String> todasCidades;
  final bool ehHoje;
  final int totalClientes;
  final Future<void> Function(String cidade) aoVincular;
  final Future<void> Function(String cidade) aoDesvincular;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: ehHoje
            ? const BorderSide(color: TemaApp.primaria, width: 2)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: ehHoje
                        ? TemaApp.primaria
                        : TemaApp.primaria.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    dia.rotulo.substring(0, 3),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: ehHoje ? Colors.white : TemaApp.primaria,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            dia.rotulo,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 15),
                          ),
                          if (ehHoje) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: TemaApp.emDia.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Hoje',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: TemaApp.emDia,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        cidadesDoDia.isEmpty
                            ? 'Sem cidades vinculadas'
                            : '${cidadesDoDia.join(", ")} - $totalClientes clientes',
                        style:
                            TextStyle(fontSize: 12, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
                _BotaoAdicionarCidade(
                  cidadesDisponiveis: todasCidades
                      .where((c) => !cidadesDoDia.contains(c))
                      .toList(),
                  aoSelecionar: aoVincular,
                ),
              ],
            ),
            if (cidadesDoDia.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: cidadesDoDia.map((cidade) {
                  return Chip(
                    label: Text(cidade, style: const TextStyle(fontSize: 12)),
                    deleteIcon: const Icon(Icons.close, size: 14),
                    onDeleted: () => aoDesvincular(cidade),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    backgroundColor: TemaApp.secundaria.withOpacity(0.08),
                    side: BorderSide(
                        color: TemaApp.secundaria.withOpacity(0.25)),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BotaoAdicionarCidade extends StatelessWidget {
  const _BotaoAdicionarCidade({
    required this.cidadesDisponiveis,
    required this.aoSelecionar,
  });

  final List<String> cidadesDisponiveis;
  final Future<void> Function(String) aoSelecionar;

  @override
  Widget build(BuildContext context) {
    if (cidadesDisponiveis.isEmpty) {
      return const SizedBox(width: 40);
    }

    return PopupMenuButton<String>(
      icon: const Icon(Icons.add_circle_outline, color: TemaApp.primaria),
      tooltip: 'Vincular cidade',
      onSelected: aoSelecionar,
      itemBuilder: (context) {
        return cidadesDisponiveis.map((cidade) {
          return PopupMenuItem<String>(
            value: cidade,
            child: Row(
              children: [
                const Icon(Icons.location_city,
                    size: 18, color: TemaApp.primaria),
                const SizedBox(width: 8),
                Text(cidade),
              ],
            ),
          );
        }).toList();
      },
    );
  }
}
