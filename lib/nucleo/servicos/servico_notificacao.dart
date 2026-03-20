import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'servico_preferencias.dart';

final servicoNotificacaoProvider = Provider<ServicoNotificacao>((ref) {
  final preferencias = ref.watch(servicoPreferenciasProvider);
  return ServicoNotificacao(preferencias);
});

class ServicoNotificacao {
  ServicoNotificacao(this._preferencias);

  final ServicoPreferencias _preferencias;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _inicializado = false;

  Future<void> inicializar() async {
    if (_inicializado) return;

    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: android);

    await _plugin.initialize(initSettings);
    _inicializado = true;
  }

  Future<void> solicitarPermissoes() async {
    if (!_inicializado) await inicializar();

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    try {
      await android?.requestExactAlarmsPermission();
    } catch (_) {
      // Alguns dispositivos/API nao suportam essa chamada.
    }
  }

  int _idNotificacaoParaLembrete(String idLembrete) {
    var hash = 17;
    for (final code in idLembrete.codeUnits) {
      hash = ((hash * 31) + code) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }

  Future<void> agendarLembrete({
    required String idLembrete,
    required String titulo,
    required String corpo,
    required DateTime dataHora,
  }) async {
    if (!_inicializado) await inicializar();

    final quando = tz.TZDateTime.from(dataHora, tz.local);
    if (quando.isBefore(tz.TZDateTime.now(tz.local))) return;

    await _plugin.zonedSchedule(
      _idNotificacaoParaLembrete(idLembrete),
      titulo,
      corpo,
      quando,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'lembretes_clientes',
          'Lembretes de clientes',
          channelDescription: 'Lembretes vinculados aos clientes',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelarLembretePorId(String idLembrete) async {
    if (!_inicializado) await inicializar();
    await _plugin.cancel(_idNotificacaoParaLembrete(idLembrete));
  }

  Future<void> cancelarTodas() async {
    if (!_inicializado) await inicializar();
    await _plugin.cancelAll();
  }

  Future<void> agendarNotificacaoDiaria({
    required int atrasados,
    required int hoje,
  }) async {
    if (!_inicializado) await inicializar();

    final horario = _preferencias.obterHorarioNotificacao();
    final partes = horario.split(':');
    final hora = int.tryParse(partes[0]) ?? 8;
    final minuto = int.tryParse(partes[1]) ?? 0;

    final agora = tz.TZDateTime.now(tz.local);
    var proximo = tz.TZDateTime(
      tz.local,
      agora.year,
      agora.month,
      agora.day,
      hora,
      minuto,
    );

    if (proximo.isBefore(agora)) {
      proximo = proximo.add(const Duration(days: 1));
    }

    try {
      await _plugin.zonedSchedule(
        1,
        'Lembretes do dia',
        'Voce tem $atrasados clientes atrasados e $hoje para hoje.',
        proximo,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'lembretes_diarios',
            'Lembretes diarios',
            channelDescription: 'Avisos diarios de clientes',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {
      // Falha silenciosa se permissao de alarme exato nao concedida
    }
  }
}
