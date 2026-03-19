import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../componentes/cartao_cliente.dart';
import '../../../provedores/provedor_clientes.dart';

class TelaClientes extends ConsumerWidget {
  const TelaClientes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(provedorClientes);
    final clientes = estado.clientesFiltrados;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clientes'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Busca
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Buscar por nome...',
                prefixIcon: const Icon(Icons.search, size: 20),
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
              ),
              onChanged: (valor) {
                ref.read(provedorClientes).definirBusca(valor);
              },
            ),
          ),

          // Filtro cidades (chips horizontais)
          if (estado.cidadesDisponiveis.isNotEmpty)
            SizedBox(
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

  Widget _chip(String label, bool selecionado, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: selecionado,
        onSelected: (_) => onTap(),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
