import 'package:csv/csv.dart';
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
  List<List<dynamic>> _linhas = const [];
  int _importados = 0;
  int _ignorados = 0;
  String? _erro;

  Future<void> _selecionarArquivo() async {
    setState(() {
      _carregando = true;
      _mensagem = null;
      _linhas = const [];
      _erro = null;
      _importados = 0;
      _ignorados = 0;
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
    final conteudo = String.fromCharCodes(bytes);
    final linhas = const CsvToListConverter().convert(conteudo);

    if (linhas.isEmpty || linhas.length == 1) {
      setState(() {
        _carregando = false;
        _erro = 'Arquivo sem dados validos.';
      });
      return;
    }

    setState(() {
      _carregando = false;
      _linhas = linhas;
    });
  }

  Future<void> _confirmarImportacao() async {
    if (_linhas.isEmpty) return;
    setState(() {
      _carregando = true;
      _mensagem = null;
      _erro = null;
    });

    final bytes = _linhas
        .map((linha) => linha.map((item) => item.toString()).toList())
        .toList();

    final total = await ref.read(provedorClientes).importarCsvBytes(bytes);

    setState(() {
      _carregando = false;
      _importados = total.importados;
      _ignorados = total.ignorados;
      _mensagem = 'Importacao concluida.';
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
            const SizedBox(height: 6),
            Text(
              'Colunas esperadas: Razao Social, Nome Fantasia, CNPJ, Cidade, WhatsApp, Periodicidade, Endereco (opcional), Telefone (opcional).',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _carregando ? null : _selecionarArquivo,
              icon: const Icon(Icons.upload_file),
              label: Text(_carregando ? 'Carregando...' : 'Selecionar CSV'),
            ),
            if (_erro != null) ...[
              const SizedBox(height: 12),
              Text(
                _erro!,
                style: const TextStyle(color: Colors.red),
              ),
            ],
            if (_linhas.isNotEmpty) ...[
              const SizedBox(height: 16),
              _PreviewImportacao(linhas: _linhas),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _carregando ? null : _confirmarImportacao,
                icon: const Icon(Icons.check_circle_outline),
                label: Text(
                    _carregando ? 'Importando...' : 'Confirmar importacao'),
              ),
            ],
            if (_mensagem != null) ...[
              const SizedBox(height: 12),
              Text(_mensagem!),
              const SizedBox(height: 6),
              Text('Importados: $_importados'),
              Text('Ignorados: $_ignorados'),
            ],
          ],
        ),
      ),
    );
  }
}

class _PreviewImportacao extends StatelessWidget {
  const _PreviewImportacao({required this.linhas});

  final List<List<dynamic>> linhas;

  @override
  Widget build(BuildContext context) {
    final cabecalho = linhas.first.map((e) => e.toString()).toList();
    final dados = linhas.skip(1).take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Preview (primeiras 5 linhas)',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: cabecalho
                .map((titulo) => DataColumn(label: Text(titulo)))
                .toList(),
            rows: dados.map((linha) {
              return DataRow(
                cells: linha
                    .map((item) => DataCell(Text(item.toString())))
                    .toList(),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
