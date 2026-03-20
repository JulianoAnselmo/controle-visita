import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../../componentes/cabecalho_secao.dart';
import '../../../dominio/entidades/agenda_semanal.dart';
import '../../../dominio/entidades/cliente.dart';
import '../../../dominio/entidades/lembrete.dart';
import '../../../dominio/entidades/registro_contato.dart';
import '../../../nucleo/tema/tema_app.dart';
import '../../../provedores/provedor_agenda.dart';
import '../../../provedores/provedor_clientes.dart';
import '../../../provedores/provedor_lembretes.dart';

class TelaDetalheCliente extends ConsumerWidget {
  const TelaDetalheCliente({
    super.key,
    required this.idCliente,
    this.editar = false,
  });

  final String idCliente;
  final bool editar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(provedorClientes);
    final estadoLembretes = ref.watch(provedorLembretes);
    if (idCliente.isEmpty) {
      return _TelaNovoCliente(estado: estado);
    }
    final cliente = estado.obterPorId(idCliente);

    if (cliente != null && editar) {
      return _TelaEditarCliente(estado: estado, cliente: cliente);
    }

    if (cliente == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Cliente')),
        body: const Center(child: Text('Cliente nao encontrado')),
      );
    }

    final cor = cliente.status == StatusContato.atrasado
        ? TemaApp.atrasado
        : cliente.status == StatusContato.hoje
            ? TemaApp.hojeColor
            : TemaApp.emDia;
    final lembretesCliente = estadoLembretes.lembretes
        .where((lembrete) => lembrete.idCliente == cliente.id)
        .toList()
      ..sort((a, b) => b.dataHora.compareTo(a.dataHora));
    final lembretesPendentes =
        lembretesCliente.where((lembrete) => !lembrete.concluido).length;
    final ultimoContato =
        cliente.historico.isEmpty ? null : cliente.historico.first.dataHora;
    final proximoContatoFormatado =
        DateFormat('dd/MM/yyyy').format(cliente.proximoContato);

    return Scaffold(
      appBar: AppBar(
        title: Text(cliente.nomeExibicao),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Editar',
            onPressed: () => context.push('/cliente/editar/${cliente.id}'),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Excluir',
            onPressed: () => _confirmarExclusao(context, ref, cliente),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Card info basica
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: cor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.person, color: cor, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cliente.nomeExibicao,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
                            if (cliente.razaoSocial != cliente.nomeExibicao) ...[
                              Text(
                                cliente.razaoSocial,
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[500]),
                              ),
                              const SizedBox(height: 2),
                            ],
                            Text(
                              '${cliente.cidade} - ${cliente.tipoAtendimentoRotulo}',
                              style: TextStyle(
                                  fontSize: 13, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: cor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          cliente.statusRotulo,
                          style: TextStyle(
                              color: cor,
                              fontWeight: FontWeight.w700,
                              fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  if (cliente.endereco != null &&
                      cliente.endereco!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined,
                            size: 16, color: Colors.grey[500]),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            cliente.endereco!,
                            style: TextStyle(
                                fontSize: 13, color: Colors.grey[600]),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: _InfoResumoCliente(
                      rotulo: 'CNPJ',
                      valor: cliente.cnpj.isEmpty ? '-' : cliente.cnpj,
                      icone: Icons.badge_outlined,
                      cor: Colors.indigo,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: _InfoResumoCliente(
                      rotulo: 'Proximo contato',
                      valor: proximoContatoFormatado,
                      icone: Icons.event_outlined,
                      cor: TemaApp.primaria,
                    ),
                  ),
                  Expanded(
                    child: _InfoResumoCliente(
                      rotulo: 'Ultimo contato',
                      valor: ultimoContato == null
                          ? 'Sem registro'
                          : DateFormat('dd/MM/yyyy').format(ultimoContato),
                      icone: Icons.history_toggle_off,
                      cor: Colors.orange,
                    ),
                  ),
                  Expanded(
                    child: _InfoResumoCliente(
                      rotulo: 'Lembretes',
                      valor: '$lembretesPendentes pendente(s)',
                      icone: Icons.alarm,
                      cor: lembretesPendentes > 0
                          ? TemaApp.atrasado
                          : TemaApp.emDia,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Card dias da semana vinculados
          _CardDiasVinculados(cidade: cliente.cidade),
          const SizedBox(height: 8),

          // Card acoes rapidas
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: _BotaoAcao(
                      icone: Icons.chat,
                      rotulo: 'WhatsApp',
                      cor: const Color(0xFF25D366),
                      onTap: () => _abrirWhatsapp(cliente.whatsapp),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _BotaoAcao(
                      icone: Icons.phone,
                      rotulo: 'Ligar',
                      cor: TemaApp.primaria,
                      onTap: () =>
                          _ligar(cliente.telefone ?? cliente.whatsapp),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _BotaoAcao(
                      icone: Icons.map_outlined,
                      rotulo: 'Maps',
                      cor: Colors.orange,
                      onTap: () => _abrirMapa(cliente.endereco),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          _SecaoHistorico(
            total: cliente.historico.length,
            registros: cliente.historico,
          ),

          const SizedBox(height: 18),
          CabecalhoSecao(
            titulo: 'Historico de lembretes',
            total: lembretesCliente.length,
            cor: TemaApp.secundaria,
          ),
          const SizedBox(height: 8),
          if (lembretesCliente.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: Text(
                  'Nenhum lembrete para este cliente',
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ),
            )
          else
            ...lembretesCliente.map(_ItemHistoricoLembrete.new),

          const SizedBox(height: 80),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/registrar-contato/${cliente.id}'),
        icon: const Icon(Icons.add),
        label: const Text('Registrar contato'),
      ),
    );
  }

  Future<void> _confirmarExclusao(
      BuildContext context, WidgetRef ref, Cliente cliente) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir cliente'),
        content: Text('Deseja excluir "${cliente.nomeExibicao}"? Todos os registros serao perdidos.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir',
                style: TextStyle(color: TemaApp.atrasado)),
          ),
        ],
      ),
    );

    if (confirmar == true && context.mounted) {
      await ref.read(provedorClientes).excluirCliente(cliente.id);
      if (context.mounted) context.pop();
    }
  }

  Future<void> _abrirWhatsapp(String numero) async {
    final uri = Uri.parse('https://wa.me/$numero');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _ligar(String numero) async {
    final uri = Uri.parse('tel:$numero');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _abrirMapa(String? endereco) async {
    if (endereco == null || endereco.isEmpty) return;
    final uri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=$endereco');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

class _ItemHistoricoLembrete extends StatelessWidget {
  const _ItemHistoricoLembrete(this.lembrete);

  final Lembrete lembrete;

  @override
  Widget build(BuildContext context) {
    final data = DateFormat('dd/MM/yyyy HH:mm').format(lembrete.dataHora);
    final statusCor = lembrete.concluido
        ? Colors.green[700]!
        : lembrete.estaNoPassado
            ? TemaApp.atrasado
            : TemaApp.primaria;
    final statusTexto = lembrete.concluido
        ? 'Concluido'
        : lembrete.estaNoPassado
            ? 'Atrasado'
            : 'Pendente';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          lembrete.concluido ? Icons.check_circle : Icons.alarm,
          color: statusCor,
        ),
        title: Text(
          lembrete.titulo,
          style: TextStyle(
            decoration:
                lembrete.concluido ? TextDecoration.lineThrough : null,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(data),
            if (lembrete.descricao != null && lembrete.descricao!.isNotEmpty)
              Text(lembrete.descricao!),
          ],
        ),
        trailing: Text(
          statusTexto,
          style: TextStyle(color: statusCor, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _SecaoHistorico extends StatelessWidget {
  const _SecaoHistorico({required this.total, required this.registros});

  final int total;
  final List<RegistroContato> registros;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Historico',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            const Spacer(),
            Text(
              '$total registros',
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (registros.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                Icon(Icons.history, size: 40, color: Colors.grey[350]),
                const SizedBox(height: 8),
                Text(
                  'Nenhum registro ainda',
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ],
            ),
          )
        else
          ...registros.map(
            (registro) => _ItemRegistro(registro: registro),
          ),
      ],
    );
  }
}

class _ItemRegistro extends StatelessWidget {
  const _ItemRegistro({required this.registro});

  final RegistroContato registro;

  @override
  Widget build(BuildContext context) {
    final corResultado = switch (registro.resultado) {
      ResultadoContato.atendeu => TemaApp.emDia,
      ResultadoContato.naoRespondeu => Colors.grey[600]!,
      ResultadoContato.remarcar => TemaApp.hojeColor,
      ResultadoContato.semInteresse => TemaApp.atrasado,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: corResultado.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(_iconeResultado(registro.resultado),
              color: corResultado, size: 18),
        ),
        title: Text(
          registro.descricao,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              registro.dataFormatada,
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
            if (registro.observacao != null && registro.observacao!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  registro.observacao!,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: corResultado.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            _rotuloResultado(registro.resultado),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: corResultado,
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconeResultado(ResultadoContato resultado) {
    return switch (resultado) {
      ResultadoContato.atendeu => Icons.check_circle,
      ResultadoContato.naoRespondeu => Icons.phone_missed,
      ResultadoContato.remarcar => Icons.schedule,
      ResultadoContato.semInteresse => Icons.block,
    };
  }

  String _rotuloResultado(ResultadoContato resultado) {
    return switch (resultado) {
      ResultadoContato.atendeu => 'Atendido',
      ResultadoContato.naoRespondeu => 'Nao respondeu',
      ResultadoContato.remarcar => 'Remarcar',
      ResultadoContato.semInteresse => 'Sem interesse',
    };
  }
}

class _InfoResumoCliente extends StatelessWidget {
  const _InfoResumoCliente({
    required this.rotulo,
    required this.valor,
    required this.icone,
    required this.cor,
  });

  final String rotulo;
  final String valor;
  final IconData icone;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icone, size: 14, color: cor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  rotulo,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            valor,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Botao de acao quadrado ---
class _BotaoAcao extends StatelessWidget {
  const _BotaoAcao({
    required this.icone,
    required this.rotulo,
    required this.cor,
    required this.onTap,
  });

  final IconData icone;
  final String rotulo;
  final Color cor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: cor.withOpacity(0.08),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Icon(icone, color: cor, size: 26),
              const SizedBox(height: 6),
              Text(
                rotulo,
                style: TextStyle(
                    color: cor, fontWeight: FontWeight.w600, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================================================
// Tela Novo Cliente com secoes agrupadas
// ==================================================
class _TelaNovoCliente extends StatefulWidget {
  const _TelaNovoCliente({required this.estado});

  final EstadoClientes estado;

  @override
  State<_TelaNovoCliente> createState() => _TelaNovoClienteState();
}

class _TelaNovoClienteState extends State<_TelaNovoCliente> {
  final _formKey = GlobalKey<FormState>();
  final _razaoSocialController = TextEditingController();
  final _nomeFantasiaController = TextEditingController();
  final _cnpjController = TextEditingController();
  final _cidadeController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _enderecoController = TextEditingController();
  final _periodicidadeController = TextEditingController(text: '15');
  String? _cidadeSelecionada;
  TipoAtendimento _tipo = TipoAtendimento.whatsapp;

  @override
  void dispose() {
    _razaoSocialController.dispose();
    _nomeFantasiaController.dispose();
    _cnpjController.dispose();
    _cidadeController.dispose();
    _whatsappController.dispose();
    _telefoneController.dispose();
    _enderecoController.dispose();
    _periodicidadeController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final cidade = _cidadeController.text.trim();
    await widget.estado.cadastrarCidade(cidade);

    await widget.estado.adicionarCliente(
      Cliente(
        id: const Uuid().v4(),
        razaoSocial: _razaoSocialController.text.trim(),
        nomeFantasia: _nomeFantasiaController.text.trim(),
        cnpj: _cnpjController.text.trim(),
        cidade: cidade,
        whatsapp: _whatsappController.text.trim(),
        telefone: _telefoneController.text.trim().isEmpty
            ? null
            : _telefoneController.text.trim(),
        endereco: _enderecoController.text.trim().isEmpty
            ? null
            : _enderecoController.text.trim(),
        tipoAtendimento: _tipo,
        periodicidadeTipo: TipoPeriodicidade.dias,
        periodicidadeValor: _periodicidadeController.text.trim(),
        proximoContato: DateTime.now().add(
          Duration(days: int.tryParse(_periodicidadeController.text) ?? 7),
        ),
        historico: [],
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Novo cliente'), elevation: 0),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Secao: Dados basicos
            _SecaoFormulario(
              titulo: 'Dados basicos',
              icone: Icons.person_outline,
              children: [
                TextFormField(
                  controller: _razaoSocialController,
                  decoration: const InputDecoration(
                    labelText: 'Razao social',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (valor) {
                    if (valor == null || valor.isEmpty) {
                      return 'Informe a razao social';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nomeFantasiaController,
                  decoration: const InputDecoration(
                    labelText: 'Nome fantasia',
                    prefixIcon: Icon(Icons.storefront_outlined),
                  ),
                  validator: (valor) {
                    if (valor == null || valor.isEmpty) {
                      return 'Informe o nome fantasia';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _cnpjController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'CNPJ',
                    prefixIcon: Icon(Icons.numbers_outlined),
                  ),
                  validator: (valor) {
                    if (valor == null || valor.trim().isEmpty) {
                      return 'Informe o CNPJ';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                if (widget.estado.cidadesDisponiveis.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    value: _cidadeSelecionada,
                    decoration: const InputDecoration(
                      labelText: 'Cidade',
                      prefixIcon: Icon(Icons.location_city_outlined),
                    ),
                    items: widget.estado.cidadesDisponiveis
                        .map((cidade) => DropdownMenuItem(
                              value: cidade,
                              child: Text(cidade),
                            ))
                        .toList(),
                    onChanged: (valor) {
                      setState(() {
                        _cidadeSelecionada = valor;
                        if (valor != null) _cidadeController.text = valor;
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'ou digite uma nova:',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 4),
                ],
                TextFormField(
                  controller: _cidadeController,
                  decoration: const InputDecoration(
                    labelText: 'Cidade',
                    prefixIcon: Icon(Icons.edit_location_outlined),
                  ),
                  validator: (valor) {
                    if (valor == null || valor.isEmpty) {
                      return 'Informe a cidade';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _enderecoController,
                  decoration: const InputDecoration(
                    labelText: 'Endereco (opcional)',
                    prefixIcon: Icon(Icons.map_outlined),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Secao: Contato
            _SecaoFormulario(
              titulo: 'Contato',
              icone: Icons.phone_outlined,
              children: [
                TextFormField(
                  controller: _whatsappController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'WhatsApp',
                    prefixIcon: Icon(Icons.chat_outlined),
                    hintText: '5511999999999',
                  ),
                  validator: (valor) {
                    if (valor == null || valor.isEmpty) {
                      return 'Informe o WhatsApp';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _telefoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Telefone (opcional)',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Secao: Atendimento
            _SecaoFormulario(
              titulo: 'Atendimento',
              icone: Icons.handshake_outlined,
              children: [
                DropdownButtonFormField<TipoAtendimento>(
                  value: _tipo,
                  decoration: const InputDecoration(
                    labelText: 'Tipo de atendimento',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: TipoAtendimento.whatsapp,
                      child: Text('WhatsApp'),
                    ),
                    DropdownMenuItem(
                      value: TipoAtendimento.presencial,
                      child: Text('Presencial'),
                    ),
                    DropdownMenuItem(
                      value: TipoAtendimento.ambos,
                      child: Text('Ambos'),
                    ),
                  ],
                  onChanged: (valor) {
                    if (valor != null) setState(() => _tipo = valor);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _periodicidadeController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Frequencia de contato (dias)',
                    prefixIcon: Icon(Icons.repeat),
                    helperText: 'Ex: 15 = contato a cada 15 dias',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _salvar,
                child: const Text('Salvar cliente'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ==================================================
// Tela Editar Cliente
// ==================================================
class _TelaEditarCliente extends StatefulWidget {
  const _TelaEditarCliente({required this.estado, required this.cliente});

  final EstadoClientes estado;
  final Cliente cliente;

  @override
  State<_TelaEditarCliente> createState() => _TelaEditarClienteState();
}

class _TelaEditarClienteState extends State<_TelaEditarCliente> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _razaoSocialController;
  late final TextEditingController _nomeFantasiaController;
  late final TextEditingController _cnpjController;
  late final TextEditingController _cidadeController;
  late final TextEditingController _whatsappController;
  late final TextEditingController _telefoneController;
  late final TextEditingController _enderecoController;
  late final TextEditingController _periodicidadeController;
  late TipoAtendimento _tipo;

  @override
  void initState() {
    super.initState();
    _razaoSocialController =
        TextEditingController(text: widget.cliente.razaoSocial);
    _nomeFantasiaController =
        TextEditingController(text: widget.cliente.nomeFantasia);
    _cnpjController = TextEditingController(text: widget.cliente.cnpj);
    _cidadeController = TextEditingController(text: widget.cliente.cidade);
    _whatsappController = TextEditingController(text: widget.cliente.whatsapp);
    _telefoneController =
        TextEditingController(text: widget.cliente.telefone ?? '');
    _enderecoController =
        TextEditingController(text: widget.cliente.endereco ?? '');
    _periodicidadeController =
        TextEditingController(text: widget.cliente.periodicidadeValor);
    _tipo = widget.cliente.tipoAtendimento;
  }

  @override
  void dispose() {
    _razaoSocialController.dispose();
    _nomeFantasiaController.dispose();
    _cnpjController.dispose();
    _cidadeController.dispose();
    _whatsappController.dispose();
    _telefoneController.dispose();
    _enderecoController.dispose();
    _periodicidadeController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final cidade = _cidadeController.text.trim();
    await widget.estado.cadastrarCidade(cidade);

    await widget.estado.atualizarCliente(
      Cliente(
        id: widget.cliente.id,
        razaoSocial: _razaoSocialController.text.trim(),
        nomeFantasia: _nomeFantasiaController.text.trim(),
        cnpj: _cnpjController.text.trim(),
        cidade: cidade,
        whatsapp: _whatsappController.text.trim(),
        telefone: _telefoneController.text.trim().isEmpty
            ? null
            : _telefoneController.text.trim(),
        endereco: _enderecoController.text.trim().isEmpty
            ? null
            : _enderecoController.text.trim(),
        tipoAtendimento: _tipo,
        periodicidadeTipo: widget.cliente.periodicidadeTipo,
        periodicidadeValor: _periodicidadeController.text.trim(),
        proximoContato: widget.cliente.proximoContato,
        historico: widget.cliente.historico,
      ),
    );

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar cliente'), elevation: 0),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SecaoFormulario(
              titulo: 'Dados basicos',
              icone: Icons.person_outline,
              children: [
                TextFormField(
                  controller: _razaoSocialController,
                  decoration: const InputDecoration(
                    labelText: 'Razao social',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Informe a razao social' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nomeFantasiaController,
                  decoration: const InputDecoration(
                    labelText: 'Nome fantasia',
                    prefixIcon: Icon(Icons.storefront_outlined),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Informe o nome fantasia' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _cnpjController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'CNPJ',
                    prefixIcon: Icon(Icons.numbers_outlined),
                  ),
                  validator: (valor) {
                    if (valor == null || valor.trim().isEmpty) {
                      return 'Informe o CNPJ';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _cidadeController,
                  decoration: const InputDecoration(
                    labelText: 'Cidade',
                    prefixIcon: Icon(Icons.edit_location_outlined),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Informe a cidade' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _enderecoController,
                  decoration: const InputDecoration(
                    labelText: 'Endereco (opcional)',
                    prefixIcon: Icon(Icons.map_outlined),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SecaoFormulario(
              titulo: 'Contato',
              icone: Icons.phone_outlined,
              children: [
                TextFormField(
                  controller: _whatsappController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'WhatsApp',
                    prefixIcon: Icon(Icons.chat_outlined),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Informe o WhatsApp' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _telefoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Telefone (opcional)',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SecaoFormulario(
              titulo: 'Atendimento',
              icone: Icons.handshake_outlined,
              children: [
                DropdownButtonFormField<TipoAtendimento>(
                  value: _tipo,
                  decoration: const InputDecoration(
                    labelText: 'Tipo de atendimento',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: TipoAtendimento.whatsapp,
                        child: Text('WhatsApp')),
                    DropdownMenuItem(
                        value: TipoAtendimento.presencial,
                        child: Text('Presencial')),
                    DropdownMenuItem(
                        value: TipoAtendimento.ambos, child: Text('Ambos')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _tipo = v);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _periodicidadeController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Frequencia de contato (dias)',
                    prefixIcon: Icon(Icons.repeat),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _salvar,
                child: const Text('Salvar alteracoes'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// --- Card dias vinculados ---
class _CardDiasVinculados extends ConsumerWidget {
  const _CardDiasVinculados({required this.cidade});

  final String cidade;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agenda = ref.watch(provedorAgenda);
    final dias = agenda.diasDaCidade(cidade);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_month, size: 16, color: TemaApp.primaria),
                const SizedBox(width: 6),
                const Text(
                  'Dias de atendimento',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: TemaApp.primaria,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (dias.isEmpty)
              Text(
                'Nenhum dia vinculado a $cidade na agenda.',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[500],
                  fontStyle: FontStyle.italic,
                ),
              )
            else
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: DiaSemana.values.map((dia) {
                  final vinculado = dias.contains(dia);
                  final ehHoje = dia == DiaSemana.deHoje();
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: vinculado
                          ? ehHoje
                              ? TemaApp.primaria
                              : TemaApp.primaria.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(10),
                      border: vinculado
                          ? null
                          : Border.all(color: Colors.grey.withOpacity(0.15)),
                    ),
                    child: Text(
                      dia.rotulo.substring(0, 3),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            vinculado ? FontWeight.w700 : FontWeight.w400,
                        color: vinculado
                            ? ehHoje
                                ? Colors.white
                                : TemaApp.primaria
                            : Colors.grey[400],
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

// --- Secao do formulario ---
class _SecaoFormulario extends StatelessWidget {
  const _SecaoFormulario({
    required this.titulo,
    required this.icone,
    required this.children,
  });

  final String titulo;
  final IconData icone;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icone, size: 18, color: TemaApp.primaria),
                const SizedBox(width: 8),
                Text(
                  titulo,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: TemaApp.primaria,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }
}
