/// Representa os dias da semana em portugues
enum DiaSemana {
  segunda(1, 'Segunda'),
  terca(2, 'Terca'),
  quarta(3, 'Quarta'),
  quinta(4, 'Quinta'),
  sexta(5, 'Sexta'),
  sabado(6, 'Sabado'),
  domingo(7, 'Domingo');

  const DiaSemana(this.weekday, this.rotulo);

  /// Corresponde a DateTime.monday (1) .. DateTime.sunday (7)
  final int weekday;
  final String rotulo;

  /// Retorna o DiaSemana correspondente ao DateTime.weekday de hoje
  static DiaSemana deHoje() {
    final weekday = DateTime.now().weekday;
    return DiaSemana.values.firstWhere((d) => d.weekday == weekday);
  }

  static DiaSemana? deWeekday(int weekday) {
    for (final d in DiaSemana.values) {
      if (d.weekday == weekday) return d;
    }
    return null;
  }
}

/// Vinculo entre um dia da semana e uma cidade
class VinculoDiaCidade {
  const VinculoDiaCidade({required this.dia, required this.cidade});

  final DiaSemana dia;
  final String cidade;

  Map<String, dynamic> toJson() => {
        'dia': dia.name,
        'cidade': cidade,
      };

  factory VinculoDiaCidade.fromJson(Map<String, dynamic> json) {
    final diaNome = json['dia'] as String;
    final dia = DiaSemana.values.firstWhere(
      (d) => d.name == diaNome,
      orElse: () => DiaSemana.segunda,
    );
    return VinculoDiaCidade(dia: dia, cidade: json['cidade'] as String);
  }
}
