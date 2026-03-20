import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../componentes/cabecalho_secao.dart';
import '../../componentes/menu_conta_appbar.dart';
import '../../../dominio/entidades/cliente.dart';
import '../../../dominio/entidades/lembrete.dart';
import '../../../nucleo/tema/tema_app.dart';
import '../../../provedores/provedor_clientes.dart';
import '../../../provedores/provedor_lembretes.dart';

class TelaLembretes extends ConsumerWidget {
  const TelaLembretes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(provedorLembretes);
    final clientes = ref.watch(provedorClientes);
    final pendentes = estado.lembretesPendentes;
    final concluidos = estado.lembretesConcluidos;
    final agora = DateTime.now();
    final atrasados =
        pendentes.where((lembrete) => lembrete.dataHora.isBefore(agora)).toList();
    final futuros =
        pendentes.where((lembrete) => !lembrete.dataHora.isBefore(agora)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lembretes'),
        elevation: 0,
        actions: const [MenuContaAppBar()],
      ),
      body: (pendentes.isEmpty && concluidos.isEmpty)
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.alarm_off, size: 48, color: Colors.grey[350]),
                  const SizedBox(height: 8),
                  Text(
                    'Nenhum lembrete cadastrado',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Crie um lembrete para nao perder prazos',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 80),
              children: [
                if (atrasados.isNotEmpty) ...[
                  CabecalhoSecao(
                    titulo: 'Atrasados',
                    total: atrasados.length,
                    cor: TemaApp.atrasado,
                  ),
                  const SizedBox(height: 6),
                  ...atrasados.map((lembrete) {
                    final cliente = clientes.obterPorId(lembrete.idCliente);
                    return _CardLembrete(
                      lembrete: lembrete,
                      nomeCliente: cliente?.nomeFantasia ?? 'Cliente removido',
                      atrasado: true,
                      onConclusao: (valor) => ref
                          .read(provedorLembretes)
                          .concluirLembrete(lembrete.id, valor),
                      onRemover: () => ref
                          .read(provedorLembretes)
                          .removerLembrete(lembrete.id),
                      onAcao: (acao) => _executarAcao(
                        context,
                        ref,
                        lembrete,
                        acao,
                      ),
                      onAbrirCliente: () =>
                          context.push('/cliente/${lembrete.idCliente}'),
                    );
                  }),
                ],
                if (futuros.isNotEmpty) ...[
                  CabecalhoSecao(
                    titulo: 'Pendentes',
                    total: futuros.length,
                    cor: TemaApp.hojeColor,
                  ),
                  const SizedBox(height: 6),
                  ...futuros.map((lembrete) {
                    final cliente = clientes.obterPorId(lembrete.idCliente);
                    return _CardLembrete(
                      lembrete: lembrete,
                      nomeCliente: cliente?.nomeFantasia ?? 'Cliente removido',
                      atrasado: false,
                      onConclusao: (valor) => ref
                          .read(provedorLembretes)
                          .concluirLembrete(lembrete.id, valor),
                      onRemover: () => ref
                          .read(provedorLembretes)
                          .removerLembrete(lembrete.id),
                      onAcao: (acao) => _executarAcao(
                        context,
                        ref,
                        lembrete,
                        acao,
                      ),
                      onAbrirCliente: () =>
                          context.push('/cliente/${lembrete.idCliente}'),
                    );
                  }),
                ],
                if (concluidos.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  CabecalhoSecao(
                    titulo: 'Concluidos',
                    total: concluidos.length,
                    cor: TemaApp.emDia,
                  ),
                  const SizedBox(height: 6),
                  ...concluidos.map((lembrete) {
                    final cliente = clientes.obterPorId(lembrete.idCliente);
                    return _CardLembrete(
                      lembrete: lembrete,
                      nomeCliente: cliente?.nomeFantasia ?? 'Cliente removido',
                      atrasado: false,
                      onConclusao: (valor) => ref
                          .read(provedorLembretes)
                          .concluirLembrete(lembrete.id, valor),
                      onRemover: () => ref
                          .read(provedorLembretes)
                          .removerLembrete(lembrete.id),
                      onAcao: (acao) => _executarAcao(
                        context,
                        ref,
                        lembrete,
                        acao,
                      ),
                      onAbrirCliente: () =>
                          context.push('/cliente/${lembrete.idCliente}'),
                    );
                  }),
                ],
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirNovoLembrete(context, ref),
        icon: const Icon(Icons.add_alarm_outlined),
        label: const Text('Novo lembrete'),
      ),
    );
  }

  Future<void> _abrirNovoLembrete(BuildContext context, WidgetRef ref) async {
    final clientes = ref.read(provedorClientes).clientes;
    if (clientes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cadastre ao menos um cliente primeiro.')),
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _NovoLembreteBottomSheet(clientes: clientes),
    );
  }

  Future<void> _executarAcao(
    BuildContext context,
    WidgetRef ref,
    Lembrete lembrete,
    _AcaoLembrete acao,
  ) async {
    switch (acao) {
      case _AcaoLembrete.adiar1h:
        await ref
            .read(provedorLembretes)
            .adiarLembrete(lembrete.id, const Duration(hours: 1));
        break;
      case _AcaoLembrete.adiarAmanha:
        await ref
            .read(provedorLembretes)
            .adiarLembrete(lembrete.id, const Duration(days: 1));
        break;
      case _AcaoLembrete.adiarSemana:
        await ref
            .read(provedorLembretes)
            .adiarLembrete(lembrete.id, const Duration(days: 7));
        break;
      case _AcaoLembrete.reagendar:
        final data = await showDatePicker(
          context: context,
          initialDate: lembrete.dataHora,
          firstDate: DateTime.now().subtract(const Duration(days: 1)),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (data == null || !context.mounted) return;
        final hora = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(lembrete.dataHora),
        );
        if (hora == null || !context.mounted) return;
        final novaData = DateTime(
          data.year,
          data.month,
          data.day,
          hora.hour,
          hora.minute,
        );
        await ref.read(provedorLembretes).reagendarLembrete(
              lembrete.id,
              novaData,
            );
        break;
      case _AcaoLembrete.abrirCliente:
        if (!context.mounted) return;
        context.push('/cliente/${lembrete.idCliente}');
        break;
      case _AcaoLembrete.excluir:
        await ref.read(provedorLembretes).removerLembrete(lembrete.id);
        break;
    }
  }
}

class _NovoLembreteBottomSheet extends ConsumerStatefulWidget {
  const _NovoLembreteBottomSheet({required this.clientes});

  final List<Cliente> clientes;

  @override
  ConsumerState<_NovoLembreteBottomSheet> createState() =>
      _NovoLembreteBottomSheetState();
}

class _NovoLembreteBottomSheetState
    extends ConsumerState<_NovoLembreteBottomSheet> {
  late String? _idCliente;
  late DateTime _dataHora;
  final _tituloCtrl = TextEditingController();
  final _descricaoCtrl = TextEditingController();

  Cliente get _clienteSelecionado {
    return widget.clientes.firstWhere(
      (cliente) => cliente.id == _idCliente,
      orElse: () => widget.clientes.first,
    );
  }

  @override
  void initState() {
    super.initState();
    _idCliente = widget.clientes.first.id;
    _dataHora = DateTime.now().add(const Duration(minutes: 5));
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _descricaoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formatado = DateFormat('dd/MM/yyyy HH:mm').format(_dataHora);

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Novo lembrete',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _abrirBuscaCliente,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Cliente',
                  prefixIcon: Icon(Icons.person_outline),
                  suffixIcon: Icon(Icons.search),
                ),
                child: Text(_clienteSelecionado.nomeFantasia),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _tituloCtrl,
              decoration: const InputDecoration(
                labelText: 'Titulo',
                prefixIcon: Icon(Icons.notifications_active_outlined),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _descricaoCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Descricao (opcional)',
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                final data = await showDatePicker(
                  context: context,
                  initialDate: _dataHora,
                  firstDate: DateTime.now().subtract(const Duration(days: 1)),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (data == null || !context.mounted) return;

                final hora = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(_dataHora),
                );
                if (hora == null || !context.mounted) return;

                setState(() {
                  _dataHora = DateTime(
                    data.year,
                    data.month,
                    data.day,
                    hora.hour,
                    hora.minute,
                  );
                });
              },
              icon: const Icon(Icons.schedule_outlined),
              label: Text(formatado),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: () async {
                final navigator = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);
                final titulo = _tituloCtrl.text.trim();
                if (_idCliente == null || titulo.isEmpty) {
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Informe cliente e titulo do lembrete.'),
                    ),
                  );
                  return;
                }

                if (_dataHora.isBefore(DateTime.now())) {
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Escolha uma data/hora futura.'),
                    ),
                  );
                  return;
                }

                await ref.read(provedorLembretes).criarLembrete(
                      idCliente: _idCliente!,
                      titulo: titulo,
                      descricao: _descricaoCtrl.text,
                      dataHora: _dataHora,
                    );

                if (!mounted) return;
                navigator.pop();
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Lembrete criado com sucesso.'),
                  ),
                );
              },
              icon: const Icon(Icons.check),
              label: const Text('Salvar lembrete'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _abrirBuscaCliente() async {
    final selecionado = await showModalBottomSheet<Cliente>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _BuscaClienteSheet(
        clientes: widget.clientes,
        idSelecionado: _idCliente,
      ),
    );

    if (!mounted || selecionado == null) return;
    setState(() => _idCliente = selecionado.id);
  }
}

class _BuscaClienteSheet extends StatefulWidget {
  const _BuscaClienteSheet({
    required this.clientes,
    required this.idSelecionado,
  });

  final List<Cliente> clientes;
  final String? idSelecionado;

  @override
  State<_BuscaClienteSheet> createState() => _BuscaClienteSheetState();
}

class _BuscaClienteSheetState extends State<_BuscaClienteSheet> {
  final _buscaCtrl = TextEditingController();

  @override
  void dispose() {
    _buscaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _buscaCtrl,
            autofocus: true,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Buscar cliente',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 360,
            child: Builder(
              builder: (context) {
                final termo = _buscaCtrl.text.trim().toLowerCase();
                final filtrados = widget.clientes.where((cliente) {
                  if (termo.isEmpty) return true;
                  return cliente.razaoSocial.toLowerCase().contains(termo) ||
                      cliente.nomeFantasia.toLowerCase().contains(termo);
                }).toList();

                if (filtrados.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 18),
                      child: Text('Nenhum cliente encontrado.'),
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  itemCount: filtrados.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, index) {
                    final cliente = filtrados[index];
                    final selecionado = cliente.id == widget.idSelecionado;

                    return ListTile(
                      leading: Icon(
                        selecionado
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                      ),
                      title: Text(cliente.nomeFantasia),
                      subtitle: Text(cliente.cidade),
                      onTap: () => Navigator.pop(context, cliente),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CardLembrete extends StatelessWidget {
  const _CardLembrete({
    required this.lembrete,
    required this.nomeCliente,
    required this.atrasado,
    required this.onConclusao,
    required this.onRemover,
    required this.onAcao,
    required this.onAbrirCliente,
  });

  final Lembrete lembrete;
  final String nomeCliente;
  final bool atrasado;
  final ValueChanged<bool> onConclusao;
  final VoidCallback onRemover;
  final void Function(_AcaoLembrete acao) onAcao;
  final VoidCallback onAbrirCliente;

  @override
  Widget build(BuildContext context) {
    final data = DateFormat('dd/MM/yyyy HH:mm').format(lembrete.dataHora);
    final statusTexto = lembrete.concluido
        ? 'Concluido'
        : atrasado
            ? 'Atrasado'
            : 'Pendente';
    final statusCor = lembrete.concluido
        ? TemaApp.emDia
        : atrasado
            ? TemaApp.atrasado
            : TemaApp.hojeColor;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: lembrete.concluido,
              onChanged: (valor) => onConclusao(valor ?? false),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          nomeCliente,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: statusCor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          statusTexto,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: statusCor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    lembrete.titulo,
                    style: TextStyle(
                      fontSize: 13,
                      decoration: lembrete.concluido
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.schedule, size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        data,
                        style: TextStyle(
                          color: atrasado && !lembrete.concluido
                              ? TemaApp.atrasado
                              : Colors.grey[600],
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  if (lembrete.descricao != null &&
                      lembrete.descricao!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      lembrete.descricao!,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ],
              ),
            ),
            PopupMenuButton<_AcaoLembrete>(
              tooltip: 'Acoes',
              onSelected: onAcao,
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: _AcaoLembrete.adiar1h,
                  child: Text('Adiar 1h'),
                ),
                PopupMenuItem(
                  value: _AcaoLembrete.adiarAmanha,
                  child: Text('Adiar para amanha'),
                ),
                PopupMenuItem(
                  value: _AcaoLembrete.adiarSemana,
                  child: Text('Adiar 7 dias'),
                ),
                PopupMenuItem(
                  value: _AcaoLembrete.reagendar,
                  child: Text('Reagendar...'),
                ),
                PopupMenuItem(
                  value: _AcaoLembrete.abrirCliente,
                  child: Text('Abrir cliente'),
                ),
                PopupMenuDivider(),
                PopupMenuItem(
                  value: _AcaoLembrete.excluir,
                  child: Text('Excluir'),
                ),
              ],
              child: const Icon(Icons.more_vert),
            ),
          ],
        ),
      ),
    );
  }
}

enum _AcaoLembrete {
  adiar1h,
  adiarAmanha,
  adiarSemana,
  reagendar,
  abrirCliente,
  excluir,
}
