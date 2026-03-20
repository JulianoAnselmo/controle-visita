class Lembrete {
  Lembrete({
    required this.id,
    required this.idCliente,
    required this.titulo,
    required this.dataHora,
    required this.concluido,
    required this.atualizadoEm,
    this.descricao,
  });

  final String id;
  final String idCliente;
  final String titulo;
  final String? descricao;
  final DateTime dataHora;
  final bool concluido;
  final DateTime atualizadoEm;

  bool get estaNoPassado => dataHora.isBefore(DateTime.now());
}
