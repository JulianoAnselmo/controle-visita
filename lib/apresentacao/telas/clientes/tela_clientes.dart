import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../componentes/cartao_cliente.dart';
import '../../componentes/menu_conta_appbar.dart';
import '../../../nucleo/tema/tema_app.dart';
import '../../../dominio/entidades/cliente.dart';
import '../../../provedores/provedor_clientes.dart';

enum _OrdenacaoClientes { nome, proximoContato, status }

class TelaClientes extends ConsumerStatefulWidget {
  const TelaClientes({super.key});

  @override
  ConsumerState<TelaClientes> createState() => _TelaClientesState();
}

class _TelaClientesState extends ConsumerState<TelaClientes> {
  _OrdenacaoClientes _ordenacao = _OrdenacaoClientes.nome;

  @override
  Widget build(BuildContext context) {
    final estado = ref.watch(provedorClientes);
    final clientes = _aplicarFiltros(estado.clientesFiltrados);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clientes'),
        elevation: 0,
        actions: const [MenuContaAppBar()],
      ),
      body: Column(
        children: [
          // Busca
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Buscar por razao social ou nome fantasia...',
                prefixIcon: const Icon(Icons.search, size: 20),
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (valor) {
                ref.read(provedorClientes).definirBusca(valor);
              },
            ),
          ),

          // Filtro cidades (chips horizontais)
          if (estado.cidadesDisponiveis.isNotEmpty)
            _GrupoFiltros(
              titulo: 'Cidades',
              child: SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _chip(
                      'Todas',
                      estado.cidadeSelecionada == null,
                      () => ref.read(provedorClientes).selecionarCidade(null),
                    ),
                    ...estado.cidadesDisponiveis.map((cidade) {
                      return _chip(
                        cidade,
                        estado.cidadeSelecionada == cidade,
                        () =>
                            ref.read(provedorClientes).selecionarCidade(cidade),
                      );
                    }),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 4),

          // Contador
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  '${clientes.length} clientes',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                PopupMenuButton<_OrdenacaoClientes>(
                  tooltip: 'Ordenar',
                  initialValue: _ordenacao,
                  onSelected: (valor) => setState(() => _ordenacao = valor),
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: _OrdenacaoClientes.nome,
                      child: Text('Ordenar por nome fantasia'),
                    ),
                    PopupMenuItem(
                      value: _OrdenacaoClientes.proximoContato,
                      child: Text('Ordenar por proximo contato'),
                    ),
                    PopupMenuItem(
                      value: _OrdenacaoClientes.status,
                      child: Text('Ordenar por status'),
                    ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.swap_vert, size: 16, color: Colors.grey[700]),
                        const SizedBox(width: 4),
                        Text(
                          _rotuloOrdenacao,
                          style:
                              TextStyle(fontSize: 12, color: Colors.grey[700]),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // Lista
          Expanded(
            child: clientes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.person_search_outlined,
                            size: 48, color: Colors.grey[350]),
                        const SizedBox(height: 8),
                        Text(
                          'Nenhum cliente encontrado',
                          style: TextStyle(
                              color: Colors.grey[500], fontSize: 15),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: clientes.length,
                    itemBuilder: (context, index) {
                      final cliente = clientes[index];
                      return CartaoCliente(
                        cliente: cliente,
                        onTap: () =>
                            context.push('/cliente/${cliente.id}'),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/cliente/novo'),
        tooltip: 'Novo cliente',
        child: const Icon(Icons.person_add),
      ),
    );
  }

  List<Cliente> _aplicarFiltros(List<Cliente> base) {
    final filtrados = [...base];

    switch (_ordenacao) {
      case _OrdenacaoClientes.nome:
        filtrados.sort((a, b) =>
            a.nomeFantasia.toLowerCase().compareTo(b.nomeFantasia.toLowerCase()));
      case _OrdenacaoClientes.proximoContato:
        filtrados.sort((a, b) => a.proximoContato.compareTo(b.proximoContato));
      case _OrdenacaoClientes.status:
        const ordem = {
          StatusContato.atrasado: 0,
          StatusContato.hoje: 1,
          StatusContato.emDia: 2,
        };
        filtrados.sort((a, b) {
          final cmp = (ordem[a.status] ?? 99).compareTo(ordem[b.status] ?? 99);
          if (cmp != 0) return cmp;
          return a.nomeFantasia
              .toLowerCase()
              .compareTo(b.nomeFantasia.toLowerCase());
        });
    }

    return filtrados;
  }

  String get _rotuloOrdenacao {
    return switch (_ordenacao) {
      _OrdenacaoClientes.nome => 'Fantasia',
      _OrdenacaoClientes.proximoContato => 'Proximo',
      _OrdenacaoClientes.status => 'Status',
    };
  }

  Widget _chip(String label, bool selecionado, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: selecionado,
        onSelected: (_) => onTap(),
        visualDensity: VisualDensity.compact,
        selectedColor: TemaApp.primaria.withOpacity(0.12),
        checkmarkColor: TemaApp.primaria,
      ),
    );
  }
}

class _GrupoFiltros extends StatelessWidget {
  const _GrupoFiltros({required this.titulo, required this.child});

  final String titulo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
          child: Text(
            titulo,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.grey[700],
            ),
          ),
        ),
        child,
      ],
    );
  }
}
