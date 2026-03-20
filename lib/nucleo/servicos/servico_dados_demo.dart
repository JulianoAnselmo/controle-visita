import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final servicoDadosDemoProvider = Provider<ServicoDadosDemo>((ref) {
  return ServicoDadosDemo();
});

class ServicoDadosDemo {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> garantirPerfilUsuarioAtual() async {
    final usuario = _auth.currentUser;
    if (usuario == null) return;

    final email = (usuario.email ?? '').trim();
    await _firestore.collection('usuarios').doc(usuario.uid).set({
      'email': email,
      'emailNormalizado': email.toLowerCase(),
      'nome': usuario.displayName,
      'atualizadoEm': DateTime.now().toIso8601String(),
    }, SetOptions(merge: true));
  }

  Future<void> popularBaseDemoPorEmail(String emailAlvo) async {
    final usuario = _auth.currentUser;
    if (usuario == null) {
      throw StateError('Usuario nao autenticado.');
    }

    final ehMaster = await _usuarioAtualEhMaster(usuario.uid);
    if (!ehMaster) {
      throw StateError('Apenas o usuario master pode executar esta acao.');
    }

    final alvo = emailAlvo.trim().toLowerCase();
    if (alvo.isEmpty) {
      throw ArgumentError('Informe um email valido.');
    }

    final uidAlvo = await _buscarUidUsuarioPorEmail(alvo);
    if (uidAlvo == null) {
      throw StateError('Usuario nao encontrado para este email.');
    }

    await _limparDadosUsuario(uidAlvo);
    await _inserirDadosDemo(uidAlvo, alvo);
  }

  Future<bool> usuarioAtualEhMaster() async {
    final usuario = _auth.currentUser;
    if (usuario == null) return false;
    return _usuarioAtualEhMaster(usuario.uid);
  }

  Future<String?> _buscarUidUsuarioPorEmail(String emailNormalizado) async {
    final consultaPorEmailNormalizado = await _firestore
        .collection('usuarios')
        .where('emailNormalizado', isEqualTo: emailNormalizado)
        .limit(1)
        .get();

    if (consultaPorEmailNormalizado.docs.isNotEmpty) {
      return consultaPorEmailNormalizado.docs.first.id;
    }

    final consultaPorEmail = await _firestore
        .collection('usuarios')
        .where('email', isEqualTo: emailNormalizado)
        .limit(1)
        .get();

    if (consultaPorEmail.docs.isNotEmpty) {
      final doc = consultaPorEmail.docs.first;
      final emailDoc = (doc.data()['email'] as String?)?.trim().toLowerCase();
      if (emailDoc == emailNormalizado) {
        return doc.id;
      }
    }

    final usuarioAtual = _auth.currentUser;
    final emailAtual = (usuarioAtual?.email ?? '').trim().toLowerCase();
    if (usuarioAtual != null && emailAtual == emailNormalizado) {
      await garantirPerfilUsuarioAtual();
      return usuarioAtual.uid;
    }

    return null;
  }

  Future<bool> _usuarioAtualEhMaster(String uid) async {
    final docAdmin = await _firestore
        .collection('configuracoes')
        .doc('admins')
        .collection('usuarios')
        .doc(uid)
        .get();

    return docAdmin.exists;
  }

  Future<void> _limparDadosUsuario(String uid) async {
    final colecaoClientes =
        _firestore.collection('usuarios').doc(uid).collection('clientes');
    final snapshotClientes = await colecaoClientes.get();

    for (final docCliente in snapshotClientes.docs) {
      final contatos = await docCliente.reference.collection('contatos').get();
      for (final contato in contatos.docs) {
        await contato.reference.delete();
      }
      await docCliente.reference.delete();
    }
  }

  Future<void> _inserirDadosDemo(String uid, String emailAlvo) async {
    final agora = DateTime.now();
    final usuarioRef = _firestore.collection('usuarios').doc(uid);

    await usuarioRef.set({
      'email': emailAlvo,
      'emailNormalizado': emailAlvo,
      'cidades': ['Araraquara', 'Bauru', 'Ribeirao Preto'],
      'agenda': [
        {'dia': 'segunda', 'cidade': 'Araraquara'},
        {'dia': 'terca', 'cidade': 'Bauru'},
        {'dia': 'quinta', 'cidade': 'Ribeirao Preto'},
      ],
      'horarioNotificacao': '08:00',
      'atualizadoEm': agora.toIso8601String(),
    }, SetOptions(merge: true));

    final demos = [
      _ClienteDemo(
        razaoSocial: 'Distribuidora Horizonte LTDA',
        nomeFantasia: 'Horizonte Bebidas',
        cnpj: '12.345.678/0001-90',
        cidade: 'Araraquara',
        whatsapp: '5516991112233',
        endereco: 'Rua das Flores, 120',
      ),
      _ClienteDemo(
        razaoSocial: 'Mercantil Sao Lucas LTDA',
        nomeFantasia: 'Mercado Sao Lucas',
        cnpj: '23.456.789/0001-10',
        cidade: 'Araraquara',
        whatsapp: '5516994445566',
        endereco: 'Av. Brasil, 880',
      ),
      _ClienteDemo(
        razaoSocial: 'Rede Bom Sabor Comercio de Alimentos',
        nomeFantasia: 'Bom Sabor Centro',
        cnpj: '34.567.890/0001-21',
        cidade: 'Bauru',
        whatsapp: '5514991010101',
        endereco: 'Rua XV de Novembro, 510',
      ),
      _ClienteDemo(
        razaoSocial: 'Atacado Dois Irmaos LTDA',
        nomeFantasia: 'Dois Irmaos Atacado',
        cnpj: '45.678.901/0001-32',
        cidade: 'Bauru',
        whatsapp: '5514992020202',
        endereco: 'Rua do Comercio, 40',
      ),
      _ClienteDemo(
        razaoSocial: 'Emporio Vila Rica LTDA',
        nomeFantasia: 'Emporio Vila Rica',
        cnpj: '56.789.012/0001-43',
        cidade: 'Ribeirao Preto',
        whatsapp: '5516993030303',
        endereco: 'Av. Independencia, 1340',
      ),
    ];

    for (var i = 0; i < demos.length; i++) {
      final clienteId = 'demo_cliente_${i + 1}';
      final proximoContato = agora.add(Duration(days: (i + 1) * 3));

      await usuarioRef.collection('clientes').doc(clienteId).set({
        'id': clienteId,
        'razaoSocial': demos[i].razaoSocial,
        'nomeFantasia': demos[i].nomeFantasia,
        'cnpj': demos[i].cnpj,
        'cidade': demos[i].cidade,
        'whatsapp': demos[i].whatsapp,
        'telefone': null,
        'endereco': demos[i].endereco,
        'tipoAtendimento': 'whatsapp',
        'periodicidadeTipo': 'dias',
        'periodicidadeValor': '15',
        'proximoContato': proximoContato.toIso8601String(),
        'atualizadoEm': agora.toIso8601String(),
      });

      await usuarioRef
          .collection('clientes')
          .doc(clienteId)
          .collection('contatos')
          .doc('demo_contato_${i + 1}')
          .set({
        'id': 'demo_contato_${i + 1}',
        'idCliente': clienteId,
        'tipo': 'whatsapp',
        'resultado': i.isEven ? 'atendeu' : 'naoRespondeu',
        'observacao': i.isEven
            ? 'Cliente receptivo. Avaliar novo pedido.'
            : 'Sem retorno. Tentar novamente no periodo da tarde.',
        'dataHora': agora.subtract(Duration(days: i + 1)).toIso8601String(),
        'atualizadoEm': agora.toIso8601String(),
      });
    }
  }
}

class _ClienteDemo {
  const _ClienteDemo({
    required this.razaoSocial,
    required this.nomeFantasia,
    required this.cnpj,
    required this.cidade,
    required this.whatsapp,
    required this.endereco,
  });

  final String razaoSocial;
  final String nomeFantasia;
  final String cnpj;
  final String cidade;
  final String whatsapp;
  final String endereco;
}
