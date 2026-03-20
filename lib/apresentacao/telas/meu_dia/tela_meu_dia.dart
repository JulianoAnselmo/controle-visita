import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../componentes/cabecalho_secao.dart';
import '../../componentes/menu_conta_appbar.dart';
import '../../componentes/cartao_cliente.dart';
import '../../../dominio/entidades/agenda_semanal.dart';
import '../../../dominio/entidades/cliente.dart';
import '../../../nucleo/tema/tema_app.dart';
import '../../../provedores/provedor_agenda.dart';
import '../../../provedores/provedor_clientes.dart';

class TelaMeuDia extends ConsumerStatefulWidget {
  const TelaMeuDia({super.key});

  @override
  ConsumerState<TelaMeuDia> createState() => _TelaMeuDiaState();
}

class _TelaMeuDiaState extends ConsumerState<TelaMeuDia> {
  DateTime _dataSelecionada = DateTime.now();

  bool get _ehHoje {
    final hoje = DateTime.now();
    return _dataSelecionada.year == hoje.year &&
        _dataSelecionada.month == hoje.month &&
        _dataSelecionada.day == hoje.day;
  }

  void _irParaDiaAnterior() {
    setState(() {
      _dataSelecionada = _dataSelecionada.subtract(const Duration(days: 1));
    });
  }

  void _irParaProximoDia() {
    setState(() {
      _dataSelecionada = _dataSelecionada.add(const Duration(days: 1));
    });
  }

  void _irParaHoje() {
    setState(() {
      _dataSelecionada = DateTime.now();
    });
  }

  @override
  Widget build(BuildContext context) {
    final agenda = ref.watch(provedorAgenda);
    final estado = ref.watch(provedorClientes);

    final diaSemana =
        DiaSemana.deWeekday(_dataSelecionada.weekday) ?? DiaSemana.segunda;
    final cidadesDoDia = agenda.cidadesDoDia(diaSemana);

    // Clientes das cidades do dia
    final todosClientesDoDia = cidadesDoDia.isEmpty
        ? <Cliente>[]
        : estado.clientes
            .where((c) => cidadesDoDia
                .any((cd) => cd.toLowerCase() == c.cidade.toLowerCase()))
            .toList();

    final pendentes = todosClientesDoDia
        .where((c) => !c.atendidoNaData(_dataSelecionada))
        .toList()
      ..sort((a, b) {
        // Atrasados primeiro, depois hoje, depois em dia
        final ordemStatus = {
          StatusContato.atrasado: 0,
          StatusContato.hoje: 1,
          StatusContato.emDia: 2,
        };
        final cmp = (ordemStatus[a.status] ?? 2)
            .compareTo(ordemStatus[b.status] ?? 2);
        if (cmp != 0) return cmp;
        return a.nomeFantasia
            .toLowerCase()
            .compareTo(b.nomeFantasia.toLowerCase());
      });
    final tentativasSemConclusao = pendentes
        .where((c) => c.tentativaNaData(_dataSelecionada))
        .toList();
    final pendentesSemTentativa = pendentes
        .where((c) => !c.tentativaNaData(_dataSelecionada))
        .toList();
    final atendidos = todosClientesDoDia
        .where((c) => c.atendidoNaData(_dataSelecionada))
        .toList()
      ..sort((a, b) => a.nomeFantasia
          .toLowerCase()
          .compareTo(b.nomeFantasia.toLowerCase()));

    // Verificar dias anteriores com pendencias (ultimos 7 dias)
    final diasComPendencias = _calcularDiasComPendencias(agenda, estado);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meu dia'),
        elevation: 0,
        actions: const [MenuContaAppBar()],
      ),
      body: Column(
        children: [
          // Navegacao de dias
          _NavegacaoDias(
            data: _dataSelecionada,
            diaSemana: diaSemana,
            ehHoje: _ehHoje,
            cidadesDoDia: cidadesDoDia,
            onAnterior: _irParaDiaAnterior,
            onProximo: _irParaProximoDia,
            onHoje: _irParaHoje,
          ),

          // Alertas de dias com pendencias
          if (_ehHoje && diasComPendencias.isNotEmpty)
            _AlertaPendencias(
              diasComPendencias: diasComPendencias,
              onTapDia: (data) {
                setState(() => _dataSelecionada = data);
              },
            ),

          // Conteudo
          Expanded(
            child: todosClientesDoDia.isEmpty
                ? _EstadoVazio(cidadesDoDia: cidadesDoDia)
                : ListView(
                    padding: const EdgeInsets.only(bottom: 16),
                    children: [
                      // Hero card
                      _HeroCard(
                        total: todosClientesDoDia.length,
                        atendidosCount: atendidos.length,
                        tentativasCount: tentativasSemConclusao.length,
                        ehPassado: _dataSelecionada.isBefore(DateTime(
                          DateTime.now().year,
                          DateTime.now().month,
                          DateTime.now().day,
                        )),
                      ),
                      _ResumoDia(
                        pendentes: pendentesSemTentativa.length,
                        tentativas: tentativasSemConclusao.length,
                        atendidos: atendidos.length,
                      ),

                      const SizedBox(height: 4),

                      // Pendentes
                      if (pendentesSemTentativa.isNotEmpty) ...[
                        CabecalhoSecao(
                          titulo: 'Pendentes',
                          total: pendentesSemTentativa.length,
                          cor: TemaApp.hojeColor,
                        ),
                        ...pendentesSemTentativa.map((cliente) => _buildCartao(
                            context, ref, cliente,
                            mostrarCheck: true)),
                      ],

                      if (tentativasSemConclusao.isNotEmpty) ...[
                        CabecalhoSecao(
                          titulo: 'Tentativas sem conclusao',
                          total: tentativasSemConclusao.length,
                          cor: Colors.orange,
                        ),
                        ...tentativasSemConclusao.map((cliente) => _buildCartao(
                            context, ref, cliente,
                            mostrarCheck: true)),
                      ],

                      // Atendidos
                      if (atendidos.isNotEmpty) ...[
                        CabecalhoSecao(
                          titulo: 'Concluidos',
                          total: atendidos.length,
                          cor: TemaApp.emDia,
                        ),
                        ...atendidos.map((cliente) => _buildCartao(
                            context, ref, cliente,
                            mostrarCheck: true)),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  List<_PendenciaDia> _calcularDiasComPendencias(
    EstadoAgenda agenda,
    EstadoClientes estado,
  ) {
    final resultado = <_PendenciaDia>[];
    final hoje = DateTime.now();
    final hojeSemHora = DateTime(hoje.year, hoje.month, hoje.day);

    // Calcular segunda-feira desta semana
    final segundaFeira =
        hojeSemHora.subtract(Duration(days: hojeSemHora.weekday - 1));

    // Percorrer da segunda ate ontem (so dias anteriores ao hoje dentro da semana)
    for (var data = segundaFeira;
        data.isBefore(hojeSemHora);
        data = data.add(const Duration(days: 1))) {
      final dia = DiaSemana.deWeekday(data.weekday);
      if (dia == null) continue;

      final cidades = agenda.cidadesDoDia(dia);
      if (cidades.isEmpty) continue;

      final clientesDoDia = estado.clientes.where((c) =>
          cidades.any((cd) => cd.toLowerCase() == c.cidade.toLowerCase()));

      final pendentes =
          clientesDoDia.where((c) => !c.atendidoNaData(data)).length;

      if (pendentes > 0) {
        resultado.add(_PendenciaDia(
          data: data,
          dia: dia,
          pendentes: pendentes,
        ));
      }
    }

    return resultado;
  }

  Widget _buildCartao(
    BuildContext context,
    WidgetRef ref,
    Cliente cliente, {
    required bool mostrarCheck,
  }) {
    // Usa a data selecionada para verificar se atendido naquele dia
    final atendidoNoDia = cliente.atendidoNaData(_dataSelecionada);

    return CartaoCliente(
      cliente: cliente,
      mostrarCheckRapido: mostrarCheck,
      atendidoOverride: atendidoNoDia,
      onTap: () => context.push('/cliente/${cliente.id}'),
      aoMarcarAtendido: (tipo) async {
        await ref.read(provedorClientes).marcarAtendido(
              cliente.id,
              tipo: tipo,
              data: _ehHoje ? null : _dataSelecionada,
            );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${cliente.nomeFantasia} marcado como atendido'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      aoMarcarNaoRespondeu: () async {
        await ref.read(provedorClientes).marcarNaoRespondeu(
              cliente.id,
              data: _ehHoje ? null : _dataSelecionada,
            );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${cliente.nomeFantasia} - nao respondeu'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      aoDesmarcar: () async {
        await ref.read(provedorClientes).desmarcarAtendidoNaData(
              cliente.id,
              data: _dataSelecionada,
            );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${cliente.nomeFantasia} - desmarcado'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
    );
  }
}

// --- Modelo de pendencia ---
class _PendenciaDia {
  const _PendenciaDia({
    required this.data,
    required this.dia,
    required this.pendentes,
  });

  final DateTime data;
  final DiaSemana dia;
  final int pendentes;
}

// --- Navegacao de dias ---
class _NavegacaoDias extends StatelessWidget {
  const _NavegacaoDias({
    required this.data,
    required this.diaSemana,
    required this.ehHoje,
    required this.cidadesDoDia,
    required this.onAnterior,
    required this.onProximo,
    required this.onHoje,
  });

  final DateTime data;
  final DiaSemana diaSemana;
  final bool ehHoje;
  final List<String> cidadesDoDia;
  final VoidCallback onAnterior;
  final VoidCallback onProximo;
  final VoidCallback onHoje;

  @override
  Widget build(BuildContext context) {
    final dataFormatada = DateFormat('dd/MM').format(data);

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.12)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onAnterior,
                icon: const Icon(Icons.chevron_left),
                iconSize: 28,
                color: TemaApp.primaria,
                visualDensity: VisualDensity.compact,
              ),
              Expanded(
                child: GestureDetector(
                  onTap: ehHoje ? null : onHoje,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: ehHoje
                                  ? TemaApp.primaria
                                  : TemaApp.primaria.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              ehHoje
                                  ? 'Hoje - ${diaSemana.rotulo}'
                                  : '${diaSemana.rotulo} - $dataFormatada',
                              style: TextStyle(
                                color:
                                    ehHoje ? Colors.white : TemaApp.primaria,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        cidadesDoDia.isEmpty
                            ? 'Sem cidades neste dia'
                            : cidadesDoDia.join(' / '),
                        style: TextStyle(
                          fontSize: 12,
                          color: cidadesDoDia.isEmpty
                              ? Colors.grey[500]
                              : Colors.grey[700],
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: onProximo,
                icon: const Icon(Icons.chevron_right),
                iconSize: 28,
                color: TemaApp.primaria,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          if (!ehHoje)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: TextButton.icon(
                onPressed: onHoje,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 28),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                ),
                icon: const Icon(Icons.today, size: 16),
                label: const Text(
                  'Voltar para hoje',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// --- Alerta de pendencias ---
class _AlertaPendencias extends StatelessWidget {
  const _AlertaPendencias({
    required this.diasComPendencias,
    required this.onTapDia,
  });

  final List<_PendenciaDia> diasComPendencias;
  final void Function(DateTime data) onTapDia;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 0),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: TemaApp.atrasado.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: TemaApp.atrasado.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded,
                  size: 18, color: TemaApp.atrasado),
              const SizedBox(width: 6),
              Text(
                'Pendencias em dias anteriores',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: TemaApp.atrasado,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: diasComPendencias.map((p) {
              final dataStr = DateFormat('dd/MM').format(p.data);
              return InkWell(
                onTap: () => onTapDia(p.data),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: TemaApp.atrasado.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${p.dia.rotulo} $dataStr (${p.pendentes})',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: TemaApp.atrasado,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// --- Hero Card ---
class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.total,
    required this.atendidosCount,
    required this.tentativasCount,
    required this.ehPassado,
  });

  final int total;
  final int atendidosCount;
  final int tentativasCount;
  final bool ehPassado;

  @override
  Widget build(BuildContext context) {
    final progresso = total > 0 ? atendidosCount / total : 0.0;
    final faltam = total - atendidosCount;
    final completo = atendidosCount == total && total > 0;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: completo
              ? [TemaApp.emDia, TemaApp.emDia.withOpacity(0.8)]
              : ehPassado
                  ? [Colors.grey[600]!, Colors.grey[500]!]
                  : [TemaApp.primaria, TemaApp.secundaria],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: (completo
                    ? TemaApp.emDia
                    : ehPassado
                        ? Colors.grey
                        : TemaApp.primaria)
                .withOpacity(0.25),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            completo
                ? 'Todos atendidos!'
                : '$atendidosCount de $total concluido(s)',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (!completo)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                tentativasCount > 0
                    ? '$faltam pendentes, $tentativasCount com tentativa'
                    : '$faltam pendentes para concluir o dia',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progresso,
              minHeight: 7,
              backgroundColor: Colors.white.withOpacity(0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Titulo de secao ---

class _ResumoDia extends StatelessWidget {
  const _ResumoDia({
    required this.pendentes,
    required this.tentativas,
    required this.atendidos,
  });

  final int pendentes;
  final int tentativas;
  final int atendidos;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.12)),
      ),
      child: Row(
        children: [
          _ResumoItem(
            rotulo: 'Pendentes',
            valor: pendentes,
            cor: TemaApp.hojeColor,
          ),
          _ResumoItem(
            rotulo: 'Tentativas',
            valor: tentativas,
            cor: Colors.orange,
          ),
          _ResumoItem(
            rotulo: 'Concluidos',
            valor: atendidos,
            cor: TemaApp.emDia,
          ),
        ],
      ),
    );
  }
}

class _ResumoItem extends StatelessWidget {
  const _ResumoItem({
    required this.rotulo,
    required this.valor,
    required this.cor,
  });

  final String rotulo;
  final int valor;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            rotulo,
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
          const SizedBox(height: 4),
          Text(
            '$valor',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: cor,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Estado vazio ---
class _EstadoVazio extends StatelessWidget {
  const _EstadoVazio({required this.cidadesDoDia});

  final List<String> cidadesDoDia;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              cidadesDoDia.isEmpty
                  ? Icons.calendar_today_outlined
                  : Icons.people_outline,
              size: 56,
              color: Colors.grey[350],
            ),
            const SizedBox(height: 14),
            Text(
              cidadesDoDia.isEmpty
                  ? 'Sem cidades neste dia'
                  : 'Nenhum cliente nestas cidades',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            if (cidadesDoDia.isEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Ajuste o roteiro semanal nas configuracoes',
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
