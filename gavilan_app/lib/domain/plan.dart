/// Planes de suscripción. El diseño es el mismo en todos; el plan decide límites y módulos.
enum Plan { semilla, emprendedor, negocio }

/// Beta cerrada: hasta esta fecha los negocios nuevos empiezan en plan Negocio, aquí y en la nube (migración 0038),
/// para que los probadores vean todo. Después vuelven a empezar en Semilla.
final betaUntil = DateTime(2027, 4, 1);

bool inBeta(DateTime now) => now.isBefore(betaUntil);

extension PlanInfo on Plan {
  String get label => switch (this) {
    Plan.semilla => 'Semilla',
    Plan.emprendedor => 'Emprendedor',
    Plan.negocio => 'Negocio',
  };

  String get price => switch (this) {
    Plan.semilla => 'Gratis',
    Plan.emprendedor => '\$49 a \$69 al mes',
    Plan.negocio => '\$129 a \$149 al mes',
  };

  /// Precio en dos partes para mostrarlo grande: "\$49 – \$69" y "al mes".
  (String, String?) get priceParts => switch (this) {
    Plan.semilla => ('Gratis', 'para siempre'),
    Plan.emprendedor => ('\$49 – \$69', 'al mes'),
    Plan.negocio => ('\$129 – \$149', 'al mes'),
  };

  String get profile => switch (this) {
    Plan.semilla => 'Para quien empieza: dulces, postres, ventas de vez en cuando.',
    Plan.emprendedor => 'Paca, tianguis, comida por Facebook, catálogo y tienditas.',
    Plan.negocio => 'Abarrotes grandes, boutiques, papelerías, restaurantes y taquerías.',
  };

  PlanLimits get limits => PlanLimits.of(this);

  /// Como se guarda en Supabase (`businesses.plan`).
  String get remote => switch (this) {
    Plan.semilla => 'free',
    Plan.emprendedor => 'entrepreneur',
    Plan.negocio => 'business',
  };

  static Plan? fromRemote(Object? v) => switch (v) {
    'free' => Plan.semilla,
    'entrepreneur' => Plan.emprendedor,
    'business' => Plan.negocio,
    _ => null,
  };
}

/// Límites por plan. null significa "sin límite".
class PlanLimits {
  const PlanLimits({
    required this.maxProducts,
    required this.maxDebtors,
    required this.maxLots,
    required this.photos,
    required this.logo,
    required this.watermark,
    required this.layaways,
    required this.batches,
    required this.restaurant,
    required this.team,
    required this.printer,
    required this.reports,
    required this.devices,
    required this.purchases,
  });

  /// Compras a proveedores (lo que se les debe y lo que llega al inventario).
  final bool purchases;

  final int? maxProducts;
  final int? maxDebtors;
  final int? maxLots;
  final bool photos;

  /// El logo del negocio arriba del ticket.
  final bool logo;
  final bool watermark;
  final bool layaways;
  final bool batches;
  final bool restaurant;
  final bool team;
  final bool printer;

  /// Reportes completos (periodos, ganancia por producto, por persona y caja, descargas) en la app.
  final bool reports;
  final int? devices;

  static PlanLimits of(Plan plan) => switch (plan) {
    Plan.semilla => const PlanLimits(
      maxProducts: 30,
      maxDebtors: 20,
      maxLots: 1,
      photos: false,
      logo: false,
      watermark: true,
      layaways: false,
      batches: false,
      restaurant: false,
      team: false,
      printer: false,
      reports: false,
      devices: 1,
      purchases: false,
    ),
    Plan.emprendedor => const PlanLimits(
      maxProducts: 300,
      maxDebtors: null,
      maxLots: null,
      photos: true,
      logo: true,
      watermark: false,
      layaways: true,
      batches: true,
      restaurant: false,
      team: false,
      printer: false,
      reports: true,
      devices: 2,
      purchases: true,
    ),
    Plan.negocio => const PlanLimits(
      maxProducts: null,
      maxDebtors: null,
      maxLots: null,
      photos: true,
      logo: true,
      watermark: false,
      layaways: true,
      batches: true,
      restaurant: true,
      team: true,
      printer: true,
      reports: true,
      devices: null,
      purchases: true,
    ),
  };
}

/// Lo que incluye cada plan, en palabras para la pantalla "Mi plan". Solo lo que ya funciona;
/// lo que viene después va en [planComingSoon], para no prometer de más.
List<String> planHighlights(Plan plan) => switch (plan) {
  Plan.semilla => const [
    'App en 1 celular o computadora',
    'Hasta 30 productos',
    'Hasta 20 clientes con fiado',
    'Corte de caja con la ganancia del día',
    'Ticket por WhatsApp con marca de agua',
  ],
  Plan.emprendedor => const [
    'Todo lo de Semilla, en 2 dispositivos',
    'Hasta 300 productos, con su foto',
    'Fiados sin límite y apartados',
    'Pacas y lotes con barra de recuperación',
    'Pedidos por tanda',
    'Reportes completos en el celular y la computadora',
    'Ticket sin marca de agua y con tu logo',
  ],
  Plan.negocio => const [
    'Todo lo de Emprendedor, sin límite de productos',
    'Mostrador en la computadora con lector USB',
    'Catálogo tipo Excel: pega tu lista y listo',
    'Mesas, meseros y pantalla de cocina',
    'Equipo con permisos: cajeros, meseros y cocina',
  ],
};

/// Lo que llegará a cada plan más adelante.
List<String> planComingSoon(Plan plan) => switch (plan) {
  Plan.semilla => const [],
  Plan.emprendedor => const [],
  Plan.negocio => const ['Impresora de tickets Bluetooth'],
};
