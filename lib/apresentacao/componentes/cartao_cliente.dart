import 'package:flutter/material.dart';

import '../../dominio/entidades/cliente.dart';
import '../../dominio/entidades/registro_contato.dart';
import '../../nucleo/tema/tema_app.dart';

class CartaoCliente extends StatelessWidget {
  const CartaoCliente({
    super.key,
    required this.cliente,
    this.onTap,
    this.aoMarcarAtendido,
    this.aoMarcarNaoRespondeu,
    this.aoDesmarcar,
    this.mostrarCheckRapido = false,
    this.atendidoOverride,
  });

  final Cliente cliente;
  final VoidCallback? onTap;
  final void Function(TipoContato tipo)? aoMarcarAtendido;
  final VoidCallback? aoMarcarNaoRespondeu;
  final VoidCallback? aoDesmarcar;
  final bool mostrarCheckRapido;
  /// Se fornecido, usa este valor em vez de cliente.atendidoHoje
  final bool? atendidoOverride;

  @override
  Widget build(BuildContext context) {
    final cor = cliente.status == StatusContato.atrasado
        ? TemaApp.atrasado
        : cliente.status == StatusContato.hoje
            ? TemaApp.hojeColor
            : TemaApp.emDia;

    final jaAtendido = atendidoOverride ?? cliente.atendidoHoje;
    final ultimoContato =
        cliente.historico.isEmpty ? null : cliente.historico.first;
    final statusTexto = jaAtendido
        ? 'Concluido'
        : cliente.tentativaNaData(DateTime.now())
            ? 'Tentativa'
            : cliente.statusRotulo;
    final corStatus = jaAtendido
        ? TemaApp.emDia
        : cliente.tentativaNaData(DateTime.now())
            ? Colors.orange
            : cor;

    final conteudo = Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: jaAtendido ? 0 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: jaAtendido
            ? BorderSide(color: TemaApp.emDia.withOpacity(0.4), width: 1)
            : BorderSide.none,
      ),
      color: jaAtendido ? TemaApp.emDia.withOpacity(0.04) : Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              // Icone circular
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: jaAtendido
                      ? TemaApp.emDia.withOpacity(0.12)
                      : cor.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  jaAtendido ? Icons.check_circle : _iconeAtendimento(),
                  color: jaAtendido ? TemaApp.emDia : cor,
                  size: 22,
                ),
              ),
               const SizedBox(width: 12),

              // Nome + cidade + tipo marcado
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cliente.nomeFantasia,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: jaAtendido ? Colors.grey[500] : Colors.grey[850],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      cliente.razaoSocial,
                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          cliente.cidade,
                          style:
                              TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                        if (ultimoContato != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.grey.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _tipoDoUltimoRegistro(),
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey[700],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: corStatus.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            statusTexto,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: corStatus,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Proximo: ${_dataCurta(cliente.proximoContato)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Acao: botao check ou desfazer ou chip status
              if (mostrarCheckRapido && jaAtendido)
                _BotaoDesfazer(onTap: aoDesmarcar)
              else if (mostrarCheckRapido && !jaAtendido)
                _BotaoCheckGrande(
                  onTap: () => _mostrarOpcoes(context),
                  cor: cor,
                )
              else
                const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );

    // Swipe
    if (!mostrarCheckRapido || jaAtendido) return conteudo;

    return Dismissible(
      key: ValueKey('check_${cliente.id}'),
      confirmDismiss: (direcao) async {
        if (direcao == DismissDirection.startToEnd) {
          final tipo = cliente.tipoAtendimento == TipoAtendimento.presencial
              ? TipoContato.presencial
              : TipoContato.whatsapp;
          aoMarcarAtendido?.call(tipo);
        } else {
          aoMarcarNaoRespondeu?.call();
        }
        return false;
      },
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        decoration: BoxDecoration(
          color: TemaApp.emDia,
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        child: const Row(
          children: [
            Icon(Icons.check, color: Colors.white, size: 26),
            SizedBox(width: 8),
            Text('Atendido',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15)),
          ],
        ),
      ),
      secondaryBackground: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.grey[400],
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text('Nao respondeu',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15)),
            SizedBox(width: 8),
            Icon(Icons.phone_missed, color: Colors.white, size: 26),
          ],
        ),
      ),
      child: conteudo,
    );
  }

  void _mostrarOpcoes(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  cliente.nomeFantasia,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Como foi o contato?',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
                const SizedBox(height: 20),

                // Opcoes - sempre mostrar todas
                _OpcaoBottomSheet(
                  icone: Icons.storefront,
                  cor: TemaApp.primaria,
                  titulo: 'Presencialmente',
                  subtitulo: 'Visitei o cliente pessoalmente',
                  onTap: () {
                    Navigator.pop(ctx);
                    aoMarcarAtendido?.call(TipoContato.presencial);
                  },
                ),
                _OpcaoBottomSheet(
                  icone: Icons.chat,
                  cor: const Color(0xFF25D366),
                  titulo: 'WhatsApp',
                  subtitulo: 'Contato realizado pelo WhatsApp',
                  onTap: () {
                    Navigator.pop(ctx);
                    aoMarcarAtendido?.call(TipoContato.whatsapp);
                  },
                ),
                _OpcaoBottomSheet(
                  icone: Icons.phone,
                  cor: Colors.orange,
                  titulo: 'Ligacao',
                  subtitulo: 'Contato por telefone',
                  onTap: () {
                    Navigator.pop(ctx);
                    aoMarcarAtendido?.call(TipoContato.ligacao);
                  },
                ),
                const Divider(height: 24),
                _OpcaoBottomSheet(
                  icone: Icons.phone_missed,
                  cor: Colors.grey,
                  titulo: 'Nao respondeu',
                  subtitulo: 'Tentei contato mas sem resposta',
                  onTap: () {
                    Navigator.pop(ctx);
                    aoMarcarNaoRespondeu?.call();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _tipoDoUltimoRegistro() {
    if (cliente.historico.isEmpty) return '';
    // Pega o registro mais recente
    final ultimo = cliente.historico.first;
    return switch (ultimo.tipo) {
      TipoContato.presencial => 'Presencialmente',
      TipoContato.whatsapp => 'WhatsApp',
      TipoContato.ligacao => 'Ligacao',
    };
  }

  String _dataCurta(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    return '$dia/$mes';
  }

  IconData _iconeAtendimento() {
    switch (cliente.tipoAtendimento) {
      case TipoAtendimento.presencial:
        return Icons.store_outlined;
      case TipoAtendimento.whatsapp:
        return Icons.chat_outlined;
      case TipoAtendimento.ambos:
        return Icons.people_outlined;
    }
  }
}

// --- Botao check grande (circulo) ---
class _BotaoCheckGrande extends StatelessWidget {
  const _BotaoCheckGrande({required this.onTap, required this.cor});

  final VoidCallback onTap;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: cor.withOpacity(0.1),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(Icons.check, size: 24, color: cor),
        ),
      ),
    );
  }
}

// --- Botao desfazer ---
class _BotaoDesfazer extends StatelessWidget {
  const _BotaoDesfazer({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: TemaApp.emDia.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: TemaApp.emDia.withOpacity(0.25)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.undo, size: 14, color: TemaApp.emDia),
            SizedBox(width: 4),
            Text(
              'Desfazer',
              style: TextStyle(
                  color: TemaApp.emDia,
                  fontWeight: FontWeight.w600,
                  fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}


// --- Opcao do bottom sheet ---
class _OpcaoBottomSheet extends StatelessWidget {
  const _OpcaoBottomSheet({
    required this.icone,
    required this.cor,
    required this.titulo,
    required this.subtitulo,
    required this.onTap,
  });

  final IconData icone;
  final Color cor;
  final String titulo;
  final String subtitulo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: cor.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icone, color: cor, size: 20),
      ),
      title: Text(titulo,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      subtitle:
          Text(subtitulo, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      visualDensity: VisualDensity.compact,
    );
  }
}
