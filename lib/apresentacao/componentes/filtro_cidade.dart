import 'package:flutter/material.dart';

class FiltroCidade extends StatelessWidget {
  const FiltroCidade({
    super.key,
    required this.cidades,
    required this.cidadeSelecionada,
    required this.aoSelecionar,
  });

  final List<String> cidades;
  final String? cidadeSelecionada;
  final ValueChanged<String?> aoSelecionar;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: cidadeSelecionada,
      decoration: const InputDecoration(labelText: 'Cidade'),
      items: cidades
          .map(
            (cidade) => DropdownMenuItem(
              value: cidade,
              child: Text(cidade),
            ),
          )
          .toList(),
      onChanged: aoSelecionar,
    );
  }
}
