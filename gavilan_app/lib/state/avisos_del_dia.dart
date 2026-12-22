import '../domain/layaway_rules.dart';
import '../domain/restaurant.dart';
import '../ui/fiados/credit_limit.dart' show lateAmberDays;
import 'store.dart';

/// Platillos mandados a cocina que nadie ha empezado.
Set<String> platillosPendientes(StoreState s) => {
  for (final o in s.kitchenOrders)
    for (final i in s.kitchenItemsOf(o.id))
      if (i.status == KitchenStatus.pendiente) i.id,
};

/// Platillos listos esperando al mesero.
Set<String> platillosListos(StoreState s) => {
  for (final o in s.kitchenOrders)
    for (final i in s.kitchenItemsOf(o.id))
      if (i.status == KitchenStatus.listo) i.id,
};

/// Lo que conviene saber en la mañana del día [cuando]. Vacío = no hay nada que avisar (y no se molesta).
/// Solo cantidades, sin nombres de clientes: el aviso se ve con el celular bloqueado.
List<String> pendientesDelDia(StoreState s, DateTime cuando) {
  final porAcabarse = s.sellableProducts.where((p) => p.isLow).length;
  final apartados = s.layaways
      .where(
        (l) =>
            reminderFor(
              l,
              pendingCents: s.pendingOfLayaway(l.id),
              lastPaymentAt: s.lastPaymentOfLayaway(l.id),
              now: cuando,
            ) !=
            null,
      )
      .length;
  final atrasados = s.debtors.where((d) => cuando.difference(d.since).inDays >= lateAmberDays).length;
  return [
    if (porAcabarse > 0) porAcabarse == 1 ? '1 producto por acabarse' : '$porAcabarse productos por acabarse',
    if (apartados > 0) apartados == 1 ? '1 apartado por avisar' : '$apartados apartados por avisar',
    if (atrasados > 0)
      '${atrasados == 1 ? '1 cliente lleva' : '$atrasados clientes llevan'} más de $lateAmberDays días sin abonar',
  ];
}

/// La próxima vez que den las [hora] en punto, a partir de [ahora].
DateTime proximaHora(DateTime ahora, int hora) {
  final hoy = DateTime(ahora.year, ahora.month, ahora.day, hora);
  return hoy.isAfter(ahora) ? hoy : DateTime(ahora.year, ahora.month, ahora.day + 1, hora);
}
