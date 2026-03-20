import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../nucleo/tema/tema_app.dart';
import '../../provedores/provedor_autenticacao.dart';

enum _AcaoContaMenu { perfil, configuracoes, sair }

class MenuContaAppBar extends ConsumerWidget {
  const MenuContaAppBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<_AcaoContaMenu>(
      tooltip: 'Conta',
      icon: const Icon(Icons.account_circle_outlined),
      onSelected: (acao) async {
        switch (acao) {
          case _AcaoContaMenu.perfil:
            context.push('/perfil');
            break;
          case _AcaoContaMenu.configuracoes:
            context.push('/configuracoes');
            break;
          case _AcaoContaMenu.sair:
            await _confirmarSaida(context, ref);
            break;
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem<_AcaoContaMenu>(
          value: _AcaoContaMenu.perfil,
          child: ListTile(
            leading: Icon(Icons.person_outline),
            title: Text('Perfil'),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
        PopupMenuItem<_AcaoContaMenu>(
          value: _AcaoContaMenu.configuracoes,
          child: ListTile(
            leading: Icon(Icons.settings_outlined),
            title: Text('Configuracoes'),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
        PopupMenuDivider(),
        PopupMenuItem<_AcaoContaMenu>(
          value: _AcaoContaMenu.sair,
          child: ListTile(
            leading: Icon(Icons.logout, color: TemaApp.atrasado),
            title: Text('Sair', style: TextStyle(color: TemaApp.atrasado)),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
      ],
    );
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
            child:
                const Text('Sair', style: TextStyle(color: TemaApp.atrasado)),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    await FirebaseAuth.instance.signOut();
    if (!context.mounted) return;
    ref.read(provedorAutenticacao).definirLogado(false);
  }
}
