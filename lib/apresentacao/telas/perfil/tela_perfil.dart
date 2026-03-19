import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../nucleo/tema/tema_app.dart';
import '../../../provedores/provedor_autenticacao.dart';

class TelaPerfil extends ConsumerWidget {
  const TelaPerfil({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuario = FirebaseAuth.instance.currentUser;
    final nome = usuario?.displayName ?? 'Vendedor';
    final email = usuario?.email ?? '-';
    final iniciais = _obterIniciais(nome);

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil'), elevation: 0),
      body: ListView(
        children: [
          const SizedBox(height: 24),

          // Avatar + info
          Center(
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [TemaApp.primaria, TemaApp.secundaria],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: TemaApp.primaria.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      iniciais,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  nome,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Info
          _SecaoTitulo(titulo: 'Conta'),
          ListTile(
            leading: _Icone(icone: Icons.email_outlined),
            title: const Text('Email'),
            subtitle: Text(email),
          ),
          if (usuario?.displayName != null)
            ListTile(
              leading: _Icone(icone: Icons.badge_outlined),
              title: const Text('Nome'),
              subtitle: Text(nome),
            ),
          ListTile(
            leading: _Icone(icone: Icons.calendar_today_outlined),
            title: const Text('Conta criada'),
            subtitle: Text(
              usuario?.metadata.creationTime != null
                  ? '${usuario!.metadata.creationTime!.day}/${usuario.metadata.creationTime!.month}/${usuario.metadata.creationTime!.year}'
                  : '-',
            ),
          ),

          const SizedBox(height: 16),

          // Sair
          _SecaoTitulo(titulo: 'Sessao'),
          ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: TemaApp.atrasado.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child:
                  const Icon(Icons.logout, color: TemaApp.atrasado, size: 20),
            ),
            title: const Text(
              'Sair do app',
              style: TextStyle(
                color: TemaApp.atrasado,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: const Text('Encerrar sessao atual'),
            onTap: () => _confirmarSaida(context, ref),
          ),
        ],
      ),
    );
  }

  String _obterIniciais(String nome) {
    final partes = nome.trim().split(' ');
    if (partes.length >= 2) {
      return '${partes.first[0]}${partes.last[0]}'.toUpperCase();
    }
    if (partes.isNotEmpty && partes.first.isNotEmpty) {
      return partes.first[0].toUpperCase();
    }
    return 'V';
  }

  Future<void> _confirmarSaida(BuildContext context, WidgetRef ref) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sair'),
        content: const Text('Deseja realmente sair do app?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sair',
                style: TextStyle(color: TemaApp.atrasado)),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        ref.read(provedorAutenticacao).definirLogado(false);
      }
    }
  }
}

class _SecaoTitulo extends StatelessWidget {
  const _SecaoTitulo({required this.titulo});

  final String titulo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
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

class _Icone extends StatelessWidget {
  const _Icone({required this.icone});

  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: TemaApp.primaria.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icone, color: TemaApp.primaria, size: 20),
    );
  }
}
