import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../dominio/entidades/registro_contato.dart';
import '../../../provedores/provedor_clientes.dart';

class TelaRegistrarContato extends ConsumerStatefulWidget {
  const TelaRegistrarContato({super.key, required this.idCliente});

  final String idCliente;

  @override
  ConsumerState<TelaRegistrarContato> createState() =>
      _TelaRegistrarContatoState();
}

class _TelaRegistrarContatoState extends ConsumerState<TelaRegistrarContato> {
  final _formKey = GlobalKey<FormState>();
  TipoContato _tipo = TipoContato.whatsapp;
  ResultadoContato _resultado = ResultadoContato.atendeu;
  final _observacaoController = TextEditingController();

  @override
  void dispose() {
    _observacaoController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    await ref.read(provedorClientes).registrarContato(
          widget.idCliente,
          tipo: _tipo,
          resultado: _resultado,
          observacao: _observacaoController.text.trim(),
        );

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar contato')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<TipoContato>(
                value: _tipo,
                decoration: const InputDecoration(labelText: 'Tipo de contato'),
                items: const [
                  DropdownMenuItem(
                    value: TipoContato.whatsapp,
                    child: Text('WhatsApp'),
                  ),
                  DropdownMenuItem(
                    value: TipoContato.presencial,
                    child: Text('Presencial'),
                  ),
                  DropdownMenuItem(
                    value: TipoContato.ligacao,
                    child: Text('Ligacao'),
                  ),
                ],
                onChanged: (valor) {
                  if (valor != null) setState(() => _tipo = valor);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ResultadoContato>(
                value: _resultado,
                decoration: const InputDecoration(labelText: 'Resultado'),
                items: const [
                  DropdownMenuItem(
                    value: ResultadoContato.atendeu,
                    child: Text('Atendeu'),
                  ),
                  DropdownMenuItem(
                    value: ResultadoContato.naoRespondeu,
                    child: Text('Nao respondeu'),
                  ),
                  DropdownMenuItem(
                    value: ResultadoContato.remarcar,
                    child: Text('Remarcar'),
                  ),
                  DropdownMenuItem(
                    value: ResultadoContato.semInteresse,
                    child: Text('Sem interesse'),
                  ),
                ],
                onChanged: (valor) {
                  if (valor != null) setState(() => _resultado = valor);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _observacaoController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Observacao (opcional)',
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _salvar,
                child: const Text('Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
