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
