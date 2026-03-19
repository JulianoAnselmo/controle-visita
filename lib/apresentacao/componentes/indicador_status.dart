import 'package:flutter/material.dart';

class IndicadorStatus extends StatelessWidget {
  const IndicadorStatus({
    super.key,
    required this.atrasados,
    required this.hoje,
    required this.emDia,
  });

  final int atrasados;
  final int hoje;
  final int emDia;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _item('Atrasados', atrasados, const Color(0xFFD32F2F)),
        const SizedBox(width: 8),
        _item('Hoje', hoje, const Color(0xFFF57C00)),
        const SizedBox(width: 8),
        _item('Em dia', emDia, const Color(0xFF388E3C)),
      ],
    );
  }

  Expanded _item(String titulo, int valor, Color cor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: cor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: cor.withOpacity(0.4)),
        ),
        child: Column(
          children: [
            Text(
              valor.toString(),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: cor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              titulo,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
