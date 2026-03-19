import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../../../dominio/entidades/agenda_semanal.dart';
import '../../../dominio/entidades/cliente.dart';
import '../../../nucleo/tema/tema_app.dart';
import '../../../provedores/provedor_agenda.dart';
import '../../../provedores/provedor_clientes.dart';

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

    return Scaffold(
      appBar: AppBar(
        title: Text(cliente.nome),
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
                              cliente.nome,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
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

          // Card dias da semana vinculados
          _CardDiasVinculados(cidade: cliente.cidade),
          const SizedBox(height: 8),

          // Card acoes rapidas
          Row(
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
          const SizedBox(height: 16),

          // Historico (timeline)
          Row(
            children: [
              const Text(
                'Historico',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const Spacer(),
              Text(
                '${cliente.historico.length} registros',
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (cliente.historico.isEmpty)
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
            ...cliente.historico.asMap().entries.map((entry) {
              final index = entry.key;
              final registro = entry.value;
              final ultimo = index == cliente.historico.length - 1;

              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Linha vertical + bolinha
                    SizedBox(
                      width: 28,
                      child: Column(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            margin: const EdgeInsets.only(top: 6),
                            decoration: BoxDecoration(
                              color: index == 0
                                  ? TemaApp.primaria
                                  : Colors.grey[400],
                              shape: BoxShape.circle,
                            ),
                          ),
                          if (!ultimo)
                            Expanded(
                              child: Container(
                                width: 2,
                                color: Colors.grey[300],
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Conteudo
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: Colors.grey.withOpacity(0.15)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              registro.descricao,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 13),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              registro.dataFormatada,
                              style: TextStyle(
                                  fontSize: 11, color: Colors.grey[500]),
                            ),
                            if (registro.observacao != null &&
                                registro.observacao!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                registro.observacao!,
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[600]),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),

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
        content: Text('Deseja excluir "${cliente.nome}"? Todos os registros serao perdidos.'),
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
          padding: const EdgeInsets.symmetric(vertical: 16),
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
  final _nomeController = TextEditingController();
  final _cidadeController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _enderecoController = TextEditingController();
  final _periodicidadeController = TextEditingController(text: '15');
  String? _cidadeSelecionada;
  TipoAtendimento _tipo = TipoAtendimento.whatsapp;

  @override
  void dispose() {
    _nomeController.dispose();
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
        nome: _nomeController.text.trim(),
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
                  controller: _nomeController,
                  decoration: const InputDecoration(
                    labelText: 'Nome',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (valor) {
                    if (valor == null || valor.isEmpty) return 'Informe o nome';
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
  late final TextEditingController _nomeController;
  late final TextEditingController _cidadeController;
  late final TextEditingController _whatsappController;
  late final TextEditingController _telefoneController;
  late final TextEditingController _enderecoController;
  late final TextEditingController _periodicidadeController;
  late TipoAtendimento _tipo;

  @override
  void initState() {
    super.initState();
    _nomeController = TextEditingController(text: widget.cliente.nome);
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
    _nomeController.dispose();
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
        nome: _nomeController.text.trim(),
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
                  controller: _nomeController,
                  decoration: const InputDecoration(
                    labelText: 'Nome',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Informe o nome' : null,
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
