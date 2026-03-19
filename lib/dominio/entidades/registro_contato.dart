import 'package:intl/intl.dart';

enum TipoContato { whatsapp, presencial, ligacao }

enum ResultadoContato { atendeu, naoRespondeu, remarcar, semInteresse }

class RegistroContato {
  RegistroContato({
    required this.id,
    required this.idCliente,
    required this.tipo,
    required this.resultado,
    required this.dataHora,
    this.observacao,
  });

  final String id;
  final String idCliente;
  final TipoContato tipo;
  final ResultadoContato resultado;
  final DateTime dataHora;
  final String? observacao;

  String get descricao {
    final tipoTexto = switch (tipo) {
      TipoContato.whatsapp => 'WhatsApp',
      TipoContato.presencial => 'Presencial',
      TipoContato.ligacao => 'Ligacao',
    };

    final resultadoTexto = switch (resultado) {
      ResultadoContato.atendeu => 'Atendeu',
      ResultadoContato.naoRespondeu => 'Nao respondeu',
      ResultadoContato.remarcar => 'Remarcar',
      ResultadoContato.semInteresse => 'Sem interesse',
    };

    return '$tipoTexto • $resultadoTexto';
  }

  String get dataFormatada {
    return DateFormat('dd/MM/yyyy HH:mm').format(dataHora);
  }
}
