import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_options.dart';
import 'nucleo/provedores/provedor_streams.dart';
import 'nucleo/roteador.dart';
import 'nucleo/servicos/servico_notificacao.dart';
import 'nucleo/servicos/servico_dados_demo.dart';
import 'nucleo/servicos/servico_preferencias.dart';
import 'nucleo/servicos/servico_sincronizacao.dart';
import 'nucleo/tema/tema_app.dart';
import 'provedores/provedor_autenticacao.dart';
import 'provedores/provedor_lembretes.dart';

/// Provider que inicializa Firebase + SharedPreferences
final inicializacaoProvider = FutureProvider<bool>((ref) async {
  // Firebase
  if (Firebase.apps.isEmpty) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } on FirebaseException catch (e) {
      if (e.code != 'duplicate-app') rethrow;
    }
  }

  // SharedPreferences (cidades, agenda, horario)
  final preferencias = ref.read(servicoPreferenciasProvider);
  await preferencias.inicializar();

  // Notificacoes locais
  final notificacao = ref.read(servicoNotificacaoProvider);
  await notificacao.inicializar();
  await notificacao.solicitarPermissoes();

  // Garante perfil do usuario para recursos administrativos
  await ref.read(servicoDadosDemoProvider).garantirPerfilUsuarioAtual();

  return true;
});

class GestaoSimplesApp extends ConsumerWidget {
  const GestaoSimplesApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final init = ref.watch(inicializacaoProvider);

    return init.when(
      loading: () => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: TemaApp.claro,
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        home: const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (erro, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: TemaApp.claro,
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        home: Scaffold(
          body: Center(child: Text('Erro ao iniciar: $erro')),
        ),
      ),
      data: (_) => _AppCarregado(),
    );
  }
}

class _AppCarregado extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roteador = ref.watch(roteadorProvider);
    ref.watch(provedorLembretes);

    // Sincronizar ao logar
    ref.listen<EstadoAutenticacao>(provedorAutenticacao, (anterior, atual) {
      if (atual.estaLogado) {
        ref.read(servicoDadosDemoProvider).garantirPerfilUsuarioAtual();
        ref.read(servicoSincronizacaoProvider).sincronizar();
      }
    });

    // Sincronizar quando internet voltar
    ref.listen<AsyncValue<bool>>(conexaoProvider, (anterior, atual) {
      final conectado = atual.value ?? false;
      if (conectado) {
        ref.read(servicoSincronizacaoProvider).sincronizar();
      }
    });

    return MaterialApp.router(
      title: 'RotaCerta',
      debugShowCheckedModeBanner: false,
      theme: TemaApp.claro,
      routerConfig: roteador,
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
    );
  }
}
