import 'package:flutter/material.dart';

import '../../nucleo/tema/tema_app.dart';

class CabecalhoSecao extends StatelessWidget {
  const CabecalhoSecao({
    super.key,
    required this.titulo,
    required this.total,
    this.cor,
  });

  final String titulo;
  final int total;
  final Color? cor;

  @override
  Widget build(BuildContext context) {
    final corBase = cor ?? TemaApp.primaria;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: corBase,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              titulo,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: Colors.grey[800],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: corBase.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$total',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: corBase,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
