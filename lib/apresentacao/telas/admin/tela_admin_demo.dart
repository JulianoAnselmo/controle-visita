import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../nucleo/servicos/servico_dados_demo.dart';

class TelaAdminDemo extends ConsumerStatefulWidget {
  const TelaAdminDemo({super.key});

  @override
  ConsumerState<TelaAdminDemo> createState() => _TelaAdminDemoState();
}

class _TelaAdminDemoState extends ConsumerState<TelaAdminDemo> {
  final _emailController = TextEditingController();
  bool _carregando = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin - Dados demo'), elevation: 0),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Preencha o email de um usuario existente para popular a base dele com dados fakes de demonstracao.',
            style: TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email do usuario',
              prefixIcon: Icon(Icons.alternate_email),
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: _carregando ? null : _popular,
            icon: const Icon(Icons.science_outlined),
            label: Text(_carregando ? 'Populando...' : 'Popular dados demo'),
          ),
          const SizedBox(height: 8),
          Text(
            'A acao substitui clientes/contatos existentes desse usuario por um conjunto demo.',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Future<void> _popular() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe o email do usuario.')),
      );
      return;
    }

    setState(() => _carregando = true);
    try {
      await ref.read(servicoDadosDemoProvider).popularBaseDemoPorEmail(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Base demo populada para $email.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro: $e')),
      );
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }
}
