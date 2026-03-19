import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../dominio/entidades/agenda_semanal.dart';
import '../../../dominio/entidades/cliente.dart';
import '../../../nucleo/tema/tema_app.dart';
import '../../../provedores/provedor_agenda.dart';
import '../../../provedores/provedor_clientes.dart';

class TelaCidades extends ConsumerStatefulWidget {
  const TelaCidades({super.key});

  @override
  ConsumerState<TelaCidades> createState() => _TelaCidadesState();
}

class _TelaCidadesState extends ConsumerState<TelaCidades> {
  final _cidadeController = TextEditingController();

  @override
  void dispose() {
    _cidadeController.dispose();
    super.dispose();
  }

  Future<void> _adicionarCidade() async {
    final cidade = _cidadeController.text.trim();
    if (cidade.isEmpty) return;

    await ref.read(provedorClientes).cadastrarCidade(cidade);
    _cidadeController.clear();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cidade cadastrada com sucesso.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = ref.watch(provedorClientes);
    final agenda = ref.watch(provedorAgenda);
    final cidades = estado.cidadesCadastradas;

    return Scaffold(
      appBar: AppBar(title: const Text('Cidades'), elevation: 0),
      body: Column(
        children: [
          // Adicionar cidade
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cidadeController,
                    decoration: const InputDecoration(
                      labelText: 'Nova cidade',
                      prefixIcon: Icon(Icons.add_location_alt_outlined),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _adicionarCidade(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _adicionarCidade,
                  child: const Text('Adicionar'),
                ),
              ],
            ),
          ),

          // Lista de cidades com clientes
          Expanded(
            child: cidades.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.location_city_outlined,
                            size: 48, color: Colors.grey[350]),
                        const SizedBox(height: 8),
                        Text(
                          'Nenhuma cidade cadastrada',
                          style: TextStyle(
                              color: Colors.grey[500], fontSize: 15),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: cidades.length,
                    itemBuilder: (context, index) {
                      final cidade = cidades[index];
                      final clientesDaCidade = estado.clientesFiltrados
                          .where((c) =>
                              c.cidade.toLowerCase() ==
                              cidade.toLowerCase())
                          .toList();
                      final diasDaCidade = agenda.diasDaCidade(cidade);

                      return _CartaoCidade(
                        cidade: cidade,
                        totalClientes: clientesDaCidade.length,
                        diasVinculados: diasDaCidade,
                        clientes: clientesDaCidade,
                        aoRemover: () async {
                          final confirmar = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Excluir cidade'),
                              content: Text(
                                clientesDaCidade.isEmpty
                                    ? 'Deseja excluir "$cidade"?'
                                    : 'Deseja excluir "$cidade"? Ela tem ${clientesDaCidade.length} clientes vinculados.',
                              ),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancelar'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Excluir',
                                      style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            ),
                          );
                          if (confirmar != true) return;

                          await ref
                              .read(provedorClientes)
                              .removerCidade(cidade);
                          await ref
                              .read(provedorAgenda)
                              .removerTodosVinculos(cidade);
                        },
                        aoTapCliente: (idCliente) {
                          context.push('/cliente/$idCliente');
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

class _CartaoCidade extends StatelessWidget {
  const _CartaoCidade({
    required this.cidade,
    required this.totalClientes,
    required this.diasVinculados,
    required this.clientes,
    required this.aoRemover,
    required this.aoTapCliente,
  });

  final String cidade;
  final int totalClientes;
  final List<DiaSemana> diasVinculados;
  final List clientes;
  final VoidCallback aoRemover;
  final void Function(String idCliente) aoTapCliente;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
          childrenPadding:
              const EdgeInsets.only(left: 16, right: 16, bottom: 12),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: TemaApp.primaria.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.location_city,
                color: TemaApp.primaria, size: 20),
          ),
          title: Text(
            cidade,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(
                '$totalClientes clientes',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              if (diasVinculados.isNotEmpty) ...[
                const SizedBox(height: 4),
                Wrap(
                  spacing: 4,
                  children: diasVinculados.map((dia) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: TemaApp.secundaria.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        dia.rotulo,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: TemaApp.primaria,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
          trailing: IconButton(
            icon: Icon(Icons.delete_outline, color: Colors.grey[400], size: 20),
            onPressed: aoRemover,
          ),
          children: [
            if (clientes.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Nenhum cliente nesta cidade',
                  style: TextStyle(
                      color: Colors.grey[500],
                      fontStyle: FontStyle.italic,
                      fontSize: 13),
                ),
              )
            else
              ...clientes.map((cliente) {
                return ListTile(
                  onTap: () => aoTapCliente(cliente.id),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  leading: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      cliente.tipoAtendimento == TipoAtendimento.presencial
                          ? Icons.store_outlined
                          : cliente.tipoAtendimento == TipoAtendimento.whatsapp
                              ? Icons.chat_outlined
                              : Icons.people_outlined,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  title: Text(
                    cliente.nome,
                    style: const TextStyle(fontSize: 14),
                  ),
                  subtitle: Text(
                    cliente.tipoAtendimentoRotulo,
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),
                  trailing: Icon(Icons.chevron_right,
                      size: 18, color: Colors.grey[400]),
                );
              }),
          ],
        ),
      ),
    );
  }
}
