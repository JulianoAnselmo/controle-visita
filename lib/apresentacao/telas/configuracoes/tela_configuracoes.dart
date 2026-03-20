import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../nucleo/servicos/servico_dados_demo.dart';
import '../../../nucleo/tema/tema_app.dart';
import '../../../nucleo/servicos/servico_preferencias.dart';

class TelaConfiguracoes extends ConsumerStatefulWidget {
  const TelaConfiguracoes({super.key});

  @override
  ConsumerState<TelaConfiguracoes> createState() => _TelaConfiguracoesState();
}

class _TelaConfiguracoesState extends ConsumerState<TelaConfiguracoes> {
  bool _ehMaster = false;

  @override
  void initState() {
    super.initState();
    _carregarPermissaoAdmin();
  }

  Future<void> _carregarPermissaoAdmin() async {
    final permitido =
        await ref.read(servicoDadosDemoProvider).usuarioAtualEhMaster();
    if (!mounted) return;
    setState(() => _ehMaster = permitido);
  }

  @override
  Widget build(BuildContext context) {
    final horario = ref.watch(servicoPreferenciasProvider).obterHorarioNotificacao();

    return Scaffold(
      appBar: AppBar(title: const Text('Configuracoes'), elevation: 0),
      body: ListView(
        children: [
          // Secao: Notificacoes
          _SecaoTitulo(titulo: 'Notificacoes'),
          _ItemConfig(
            icone: Icons.access_time_outlined,
            titulo: 'Horario do lembrete',
            subtitulo: horario,
            onTap: () => _editarHorario(context, horario),
          ),

          const SizedBox(height: 8),

          // Secao: Cadastro
          _SecaoTitulo(titulo: 'Cadastro'),
          _ItemConfig(
            icone: Icons.location_city_outlined,
            titulo: 'Gerenciar cidades',
            subtitulo: 'Cadastre as cidades de atendimento',
            onTap: () => context.push('/cidades'),
          ),
          _ItemConfig(
            icone: Icons.upload_file_outlined,
            titulo: 'Importar CSV',
            subtitulo: 'Importar clientes de planilha',
            onTap: () => context.push('/importar-csv'),
          ),
          if (_ehMaster)
            _ItemConfig(
              icone: Icons.admin_panel_settings_outlined,
              titulo: 'Admin - dados demo',
              subtitulo: 'Popular base de outro usuario por email',
              onTap: () => context.push('/admin/demo'),
            ),

          const SizedBox(height: 8),

          // Secao: Sobre
          _SecaoTitulo(titulo: 'Sobre'),
          _ItemConfig(
            icone: Icons.info_outline,
            titulo: 'Versao',
            subtitulo: '1.0.0',
            onTap: null,
          ),
        ],
      ),
    );
  }

  Future<void> _editarHorario(BuildContext context, String horarioAtual) async {
    final partes = horarioAtual.split(':');
    final hora = int.tryParse(partes[0]) ?? 8;
    final minuto = int.tryParse(partes[1]) ?? 0;

    final tempo = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hora, minute: minuto),
      helpText: 'Horario do lembrete diario',
    );

    if (tempo == null || !mounted) return;

    final novoHorario =
        '${tempo.hour.toString().padLeft(2, '0')}:${tempo.minute.toString().padLeft(2, '0')}';

    await ref
        .read(servicoPreferenciasProvider)
        .salvarHorarioNotificacao(novoHorario);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Horario alterado para $novoHorario')),
      );
      setState(() {});
    }
  }

}

// --- Titulo de secao ---
class _SecaoTitulo extends StatelessWidget {
  const _SecaoTitulo({required this.titulo});

  final String titulo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        titulo.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: TemaApp.primaria.withOpacity(0.7),
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

// --- Item de configuracao ---
class _ItemConfig extends StatelessWidget {
  const _ItemConfig({
    required this.icone,
    required this.titulo,
    required this.subtitulo,
    required this.onTap,
  });

  final IconData icone;
  final String titulo;
  final String subtitulo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: TemaApp.primaria.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icone, color: TemaApp.primaria, size: 20),
      ),
      title: Text(titulo,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15)),
      subtitle: Text(subtitulo,
          style: TextStyle(fontSize: 12, color: Colors.grey[500])),
      trailing: onTap != null
          ? Icon(Icons.chevron_right, color: Colors.grey[400])
          : null,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    );
  }
}
