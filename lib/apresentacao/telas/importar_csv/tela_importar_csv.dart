import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../provedores/provedor_clientes.dart';

class TelaImportarCsv extends ConsumerStatefulWidget {
  const TelaImportarCsv({super.key});

  @override
  ConsumerState<TelaImportarCsv> createState() => _TelaImportarCsvState();
}

class _TelaImportarCsvState extends ConsumerState<TelaImportarCsv> {
  bool _carregando = false;
  String? _mensagem;

  Future<void> _selecionarArquivo() async {
    setState(() {
      _carregando = true;
      _mensagem = null;
    });

    final resultado = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
      withData: true,
    );

    if (resultado == null || resultado.files.single.bytes == null) {
      setState(() => _carregando = false);
      return;
    }

    final bytes = resultado.files.single.bytes!;
    final total = await ref.read(provedorClientes).importarCsv(bytes);

    setState(() {
      _carregando = false;
      _mensagem = '$total clientes importados com sucesso.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Importar CSV')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Selecione um arquivo CSV com clientes.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _carregando ? null : _selecionarArquivo,
              icon: const Icon(Icons.upload_file),
              label: Text(_carregando ? 'Carregando...' : 'Selecionar CSV'),
            ),
            if (_mensagem != null) ...[
              const SizedBox(height: 12),
              Text(_mensagem!),
            ],
          ],
        ),
      ),
    );
  }
}
