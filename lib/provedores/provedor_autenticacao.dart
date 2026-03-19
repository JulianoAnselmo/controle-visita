import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final provedorAutenticacao = ChangeNotifierProvider((ref) {
  return EstadoAutenticacao();
});

class EstadoAutenticacao extends ChangeNotifier {
  EstadoAutenticacao() {
    _subscription = FirebaseAuth.instance.authStateChanges().listen((usuario) {
      _estaLogado = usuario != null;
      notifyListeners();
    });
  }

  late final StreamSubscription<User?> _subscription;
  bool _estaLogado = false;

  bool get estaLogado => _estaLogado;

  void definirLogado(bool valor) {
    _estaLogado = valor;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
