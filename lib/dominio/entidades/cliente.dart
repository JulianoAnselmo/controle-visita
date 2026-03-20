import 'registro_contato.dart';

enum TipoAtendimento { presencial, whatsapp, ambos }

enum TipoPeriodicidade { dias, semanaFixa }

enum StatusContato { atrasado, hoje, emDia }

class Cliente {
  Cliente({
    required this.id,
    required this.razaoSocial,
    required this.nomeFantasia,
    required this.cnpj,
    required this.cidade,
    required this.whatsapp,
    required this.tipoAtendimento,
    required this.periodicidadeTipo,
    required this.periodicidadeValor,
    required this.proximoContato,
    required this.historico,
    this.endereco,
    this.telefone,
  });

  final String id;
  final String razaoSocial;
  final String nomeFantasia;
  final String cnpj;
  final String cidade;
  final String whatsapp;
  final String? telefone;
  final String? endereco;
  final TipoAtendimento tipoAtendimento;
  final TipoPeriodicidade periodicidadeTipo;
  final String periodicidadeValor;
  final DateTime proximoContato;
  final List<RegistroContato> historico;

  String get nomeExibicao =>
      nomeFantasia.trim().isEmpty ? razaoSocial : nomeFantasia;

  bool combinaBusca(String termo) {
    final alvo = termo.trim().toLowerCase();
    if (alvo.isEmpty) return true;
    return razaoSocial.toLowerCase().contains(alvo) ||
        nomeFantasia.toLowerCase().contains(alvo);
  }

  StatusContato get status {
    final hoje = DateTime.now();
    final data = DateTime(hoje.year, hoje.month, hoje.day);
    final proximo =
        DateTime(proximoContato.year, proximoContato.month, proximoContato.day);

    if (proximo.isBefore(data)) return StatusContato.atrasado;
    if (proximo == data) return StatusContato.hoje;
    return StatusContato.emDia;
  }

  String get statusRotulo {
    switch (status) {
      case StatusContato.atrasado:
        return 'Atrasado';
      case StatusContato.hoje:
        return 'Hoje';
      case StatusContato.emDia:
        return 'Em dia';
    }
  }

  String get tipoAtendimentoRotulo {
    switch (tipoAtendimento) {
      case TipoAtendimento.presencial:
        return 'Presencial';
      case TipoAtendimento.whatsapp:
        return 'WhatsApp';
      case TipoAtendimento.ambos:
        return 'Ambos';
    }
  }

  /// Verifica se o cliente foi atendido hoje
  bool get atendidoHoje => atendidoNaData(DateTime.now());

  /// Verifica se houve contato concluido em uma data especifica
  bool atendidoNaData(DateTime data) {
    final dataSemHora = DateTime(data.year, data.month, data.day);
    return historico.any((r) {
      final dataRegistro = DateTime(
        r.dataHora.year,
        r.dataHora.month,
        r.dataHora.day,
      );
      return dataRegistro == dataSemHora && r.resultado == ResultadoContato.atendeu;
    });
  }

  /// Verifica se houve alguma tentativa de contato em uma data
  bool tentativaNaData(DateTime data) {
    final dataSemHora = DateTime(data.year, data.month, data.day);
    return historico.any((r) {
      final dataRegistro = DateTime(
        r.dataHora.year,
        r.dataHora.month,
        r.dataHora.day,
      );
      return dataRegistro == dataSemHora;
    });
  }

  /// Retorna pendencias de uma data: clientes que deveriam ter sido atendidos mas nao foram
  bool pendenteDaData(DateTime data) {
    final dataSemHora = DateTime(data.year, data.month, data.day);
    final hojeSemHora = DateTime.now();
    final hoje = DateTime(hojeSemHora.year, hojeSemHora.month, hojeSemHora.day);

    // So eh pendente se a data ja passou e nao foi atendido nela
    if (dataSemHora.isAfter(hoje)) return false;
    return !atendidoNaData(data);
  }
}
