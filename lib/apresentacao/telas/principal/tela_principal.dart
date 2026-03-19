import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../nucleo/tema/tema_app.dart';
import '../meu_dia/tela_meu_dia.dart';
import '../clientes/tela_clientes.dart';
import '../agenda_semanal/tela_agenda_semanal.dart';
import '../configuracoes/tela_configuracoes.dart';
import '../perfil/tela_perfil.dart';

class TelaPrincipal extends ConsumerStatefulWidget {
  const TelaPrincipal({super.key});

  @override
  ConsumerState<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends ConsumerState<TelaPrincipal> {
  int _indiceAtual = 0;

  final _telas = const [
    TelaMeuDia(),
    TelaClientes(),
    TelaAgendaSemanal(),
    TelaConfiguracoes(),
    TelaPerfil(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _indiceAtual,
        children: _telas,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceAtual,
        onDestinationSelected: (indice) {
          setState(() => _indiceAtual = indice);
        },
        backgroundColor: Colors.white,
        elevation: 3,
        indicatorColor: TemaApp.primaria.withOpacity(0.12),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today, color: TemaApp.primaria),
            label: 'Meu dia',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people, color: TemaApp.primaria),
            label: 'Clientes',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month, color: TemaApp.primaria),
            label: 'Roteiro',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings, color: TemaApp.primaria),
            label: 'Config',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: TemaApp.primaria),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
