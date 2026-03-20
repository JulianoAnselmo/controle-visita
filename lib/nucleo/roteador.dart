import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../apresentacao/telas/cidades/tela_cidades.dart';
import '../apresentacao/telas/admin/tela_admin_demo.dart';
import '../apresentacao/telas/configuracoes/tela_configuracoes.dart';
import '../apresentacao/telas/detalhe_cliente/tela_detalhe_cliente.dart';
import '../apresentacao/telas/importar_csv/tela_importar_csv.dart';
import '../apresentacao/telas/login/tela_login.dart';
import '../apresentacao/telas/perfil/tela_perfil.dart';
import '../apresentacao/telas/principal/tela_principal.dart';
import '../apresentacao/telas/registrar_contato/tela_registrar_contato.dart';
import '../provedores/provedor_autenticacao.dart';

final roteadorProvider = Provider<GoRouter>((ref) {
  final autenticacao = ref.watch(provedorAutenticacao);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: autenticacao,
    redirect: (context, state) {
      final estaLogado = autenticacao.estaLogado;
      final naTelaLogin = state.matchedLocation == '/login';

      if (!estaLogado && !naTelaLogin) {
        return '/login';
      }

      if (estaLogado && naTelaLogin) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const TelaLogin(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const TelaPrincipal(),
      ),
      GoRoute(
        path: '/cliente/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          if (id == 'novo') {
            return const TelaDetalheCliente(idCliente: '');
          }
          return TelaDetalheCliente(idCliente: id);
        },
      ),
      GoRoute(
        path: '/cliente/editar/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return TelaDetalheCliente(idCliente: id, editar: true);
        },
      ),
      GoRoute(
        path: '/registrar-contato/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return TelaRegistrarContato(idCliente: id);
        },
      ),
      GoRoute(
        path: '/importar-csv',
        builder: (context, state) => const TelaImportarCsv(),
      ),
      GoRoute(
        path: '/cidades',
        builder: (context, state) => const TelaCidades(),
      ),
      GoRoute(
        path: '/configuracoes',
        builder: (context, state) => const TelaConfiguracoes(),
      ),
      GoRoute(
        path: '/perfil',
        builder: (context, state) => const TelaPerfil(),
      ),
      GoRoute(
        path: '/admin/demo',
        builder: (context, state) => const TelaAdminDemo(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Erro')),
      body: Center(
        child: Text('Pagina nao encontrada: ${state.uri}'),
      ),
    ),
  );
});
