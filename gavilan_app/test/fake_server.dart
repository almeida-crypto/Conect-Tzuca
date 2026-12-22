import 'dart:async';
import 'dart:typed_data';

import 'package:gavilan/data/remote_mapping.dart';
import 'package:gavilan/data/sync_remote.dart';
import 'package:gavilan/domain/team.dart';

/// Servidor simulado que se comporta como el Supabase del proyecto:
/// - guarda filas por negocio y marca synced_at con la hora del servidor;
/// - un upsert solo cambia las columnas que se mandan;
/// - un movimiento de inventario nuevo suma a products.stock_qty (como el trigger).
class FakeServer {
  /// Fotos del almacenamiento (ruta -> bytes).
  final Map<String, Uint8List> storage = {};

  final Map<String, Map<String, Map<String, Object?>>> tables = {};

  /// usuario -> {negocio -> puesto}. Una cuenta puede estar en varios negocios.
  final Map<String, Map<String, MemberRole>> membership = {};
  final Map<String, ({String business, MemberRole role, String name})> invites = {}; // código -> invitación
  final Set<String> rejectTables = {};

  /// Cuentas que se borraron (delete_my_account).
  final deletedUsers = <String>[];
  final liveEvents = StreamController<void>.broadcast();
  DateTime _clock = DateTime.utc(2026, 10, 26, 12);
  int writes = 0;

  DateTime _tick() => _clock = _clock.add(const Duration(milliseconds: 1));

  Map<String, Map<String, Object?>> table(String name) => tables.putIfAbsent(name, () => {});

  List<Map<String, Object?>> rows(String name) => table(name).values.toList();

  /// Como el sistema de cobro: cambia el plan del negocio ('free', 'entrepreneur', 'business').
  void setPlan(String businessId, String plan) => _write('businesses', {'id': businessId, 'plan': plan});

  void _write(String name, Map<String, Object?> row) {
    writes++;
    final t = table(name);
    final id = row['id']! as String;
    final isNew = !t.containsKey(id);
    t[id] = {...?t[id], ...row, 'synced_at': _tick().toIso8601String()};
    if (name == 'inventory_movements' && isNew) {
      final product = table('products')[row['product_id']];
      if (product != null) {
        final stock = ((product['stock_qty'] as num?) ?? 0) + (row['qty_change']! as num);
        table('products')[product['id']! as String] = {
          ...product,
          'stock_qty': stock,
          'synced_at': _tick().toIso8601String(),
        };
      }
    }
  }
}

/// La sesión de un teléfono contra el servidor simulado.
class FakeRemote implements SyncRemote {
  FakeRemote(this.server);

  final FakeServer server;

  @override
  Future<void> uploadPhoto(String path, Uint8List bytes) async {
    _check();
    // Como 0023 y 0026: suben fotos el dueño y el administrador; el cajero, solo las de apartados.
    final role = server.membership[_user]?[path.split('/').first];
    final layaway = path.split('/').last.startsWith('layaway-');
    if (!{MemberRole.owner, MemberRole.admin}.contains(role) && !(role == MemberRole.cashier && layaway)) {
      throw const SyncException(SyncFailure.rejected, 'Storage: sin permiso');
    }
    server.storage[path] = bytes;
  }

  @override
  Future<Uint8List> downloadPhoto(String path) async {
    _check();
    final bytes = server.storage[path];
    if (bytes == null) throw const SyncException(SyncFailure.rejected, 'Object not found');
    return bytes;
  }

  final _auth = StreamController<void>.broadcast();
  String? _user;
  bool offline = false;

  void _check() {
    if (offline) throw const SyncException(SyncFailure.network, 'Sin conexión con el servidor');
  }

  @override
  String? get userId => _user;

  @override
  String? get email => _user;

  @override
  Stream<void> get authChanges => _auth.stream;

  @override
  Future<void> signIn(String email, String password) async {
    _check();
    _user = email;
    _auth.add(null);
  }

  @override
  Future<bool> signUp(String email, String password) async {
    await signIn(email, password);
    return true;
  }

  /// Con esto puesto, el botón de Google existe y entra con esa cuenta. '' = la persona lo canceló.
  String? googleAccount;

  @override
  bool get googleReady => googleAccount != null;

  @override
  Future<bool> signInWithGoogle() async {
    _check();
    if (googleAccount!.isEmpty) return false;
    await signIn(googleAccount!, '');
    return true;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _auth.add(null);
  }

  final resets = <String>[];
  String? password;

  @override
  Future<void> sendPasswordReset(String email) async {
    _check();
    resets.add(email);
  }

  @override
  Future<void> updatePassword(String password) async {
    _check();
    this.password = password;
  }

  /// El enlace de prueba trae el correo en `code`; sin `code` simula otro celular.
  @override
  Future<bool> openAuthLink(Uri uri) async {
    _check();
    final code = uri.queryParameters['code'];
    if (code == null) return false;
    await signIn(code, '');
    return true;
  }

  @override
  Future<List<({String id, String name, MemberRole role})>> myBusinesses() async {
    _check();
    return [
      for (final e in (server.membership[_user] ?? const <String, MemberRole>{}).entries)
        (id: e.key, name: server.table('businesses')[e.key]!['name']! as String, role: e.value),
    ];
  }

  @override
  Future<void> createBusiness({required String id, required String name}) async {
    _check();
    server._write('businesses', {'id': id, 'name': name});
    server.membership.putIfAbsent(_user!, () => {})[id] = MemberRole.owner;
  }

  @override
  Future<String> acceptInvite(String code) async {
    _check();
    final invite = server.invites.remove(code.replaceAll('-', '').toUpperCase());
    if (invite == null) throw const SyncException(SyncFailure.rejected, 'Ese código no existe');
    server.membership.putIfAbsent(_user!, () => {})[invite.business] = invite.role;
    return invite.business;
  }

  @override
  Future<String> createInvite(String businessId, MemberRole role, String name) async {
    _check();
    final code = 'CODE${server.invites.length.toString().padLeft(4, '0')}';
    server.invites[code] = (business: businessId, role: role, name: name);
    return code;
  }

  @override
  Future<List<TeamMember>> members(String businessId) async => [
    for (final e in server.membership.entries)
      if (e.value.containsKey(businessId)) TeamMember(id: e.key, userId: e.key, role: e.value[businessId]!),
  ];

  @override
  Future<List<TeamInvite>> invites(String businessId) async => [
    for (final e in server.invites.entries)
      if (e.value.business == businessId)
        TeamInvite(id: e.key, code: e.key, role: e.value.role, expiresAt: DateTime(2099)),
  ];

  @override
  Future<void> revokeInvite(String inviteId) async => server.invites.remove(inviteId);

  @override
  Future<void> removeMember(String memberId) async {
    server.membership.remove(memberId);
  }

  /// Como delete_my_account: sus negocios (de dueño) se borran completos y deja de estar en los demás.
  @override
  Future<void> deleteAccount() async {
    _check();
    final mine = server.membership.remove(_user) ?? const <String, MemberRole>{};
    for (final e in mine.entries.where((e) => e.value == MemberRole.owner)) {
      for (final t in server.tables.values) {
        t.removeWhere((id, r) => r['business_id'] == e.key || id == e.key);
      }
      for (final m in server.membership.values) {
        m.remove(e.key);
      }
    }
    server.deletedUsers.add(_user!);
    await signOut();
  }

  /// Como Realtime: avisa a los demás teléfonos cuando cambian comandas o platillos.
  @override
  Stream<void> live(String businessId) => server.liveEvents.stream;

  @override
  Future<void> upsert(String table, String businessId, List<RemoteRow> rows) async {
    _check();
    if (server.rejectTables.contains(table)) {
      throw SyncException(SyncFailure.rejected, 'rechazado: $table');
    }
    final role = server.membership[_user]?[businessId];
    if (role == null) throw const SyncException(SyncFailure.rejected, 'RLS');
    // Como en Supabase: el catálogo solo lo cambian dueño y administrador.
    if (table == 'products' && !{MemberRole.owner, MemberRole.admin}.contains(role)) {
      throw const SyncException(SyncFailure.rejected, 'RLS: products');
    }
    // Como 0030: lo dibujado en el plano solo lo cambian dueño y administrador.
    if (table == 'floor_items' && !{MemberRole.owner, MemberRole.admin}.contains(role)) {
      throw const SyncException(SyncFailure.rejected, 'RLS: floor_items');
    }
    // Como 0027: las devoluciones de otro día solo el dueño y el administrador.
    // Como 0035: el cajero solo sube cambios en los que no sale dinero (lo devuelto no vale más que lo nuevo).
    if (table == 'sale_returns' && !{MemberRole.owner, MemberRole.admin}.contains(role)) {
      for (final r in rows) {
        final sale = server.table('sales')[r['exchange_sale_id']];
        final ok = role == MemberRole.cashier && sale != null && (r['amount']! as num) <= (sale['total']! as num);
        if (!ok) throw const SyncException(SyncFailure.rejected, 'RLS: sale_returns');
      }
    }
    // Como 0035: proveedores, compras, pagos y conteos solo dueño y administrador.
    if (_bossTables.contains(table) && !{MemberRole.owner, MemberRole.admin}.contains(role)) {
      throw SyncException(SyncFailure.rejected, 'RLS: $table');
    }
    // Como 0015: lo ya guardado de ventas, fiados y movimientos solo lo cambian dueño y administrador
    // (volver a subirlo igual sí se puede), y un corte cerrado tampoco lo cambia el cajero.
    if (role != MemberRole.owner && role != MemberRole.admin) {
      for (final r in rows) {
        final existing = server.table(table)[r['id']];
        if (existing == null) continue;
        final locked = _ledgerTables.contains(table) || (table == 'cash_sessions' && existing['closed_at'] != null);
        final changed = r.entries.any((e) => e.key != 'business_id' && existing[e.key] != e.value);
        if (locked && changed) throw SyncException(SyncFailure.rejected, 'Solo el dueño puede cambiar $table');
      }
    }
    for (final r in rows) {
      // Como en Supabase: la fila del negocio solo se actualiza (la crea create_business).
      server._write(table, table == 'businesses' ? {...r, 'id': businessId} : {...r, 'business_id': businessId});
    }
    if (table == 'orders' || table == 'order_items') server.liveEvents.add(null);
  }

  @override
  Future<List<RemoteRow>> changes(
    String table,
    String businessId,
    DateTime since, {
    required int offset,
    required int limit,
  }) async {
    _check();
    // Como 0015: meseros y cocina no leen el dinero del negocio ni a los clientes.
    final role = server.membership[_user]?[businessId];
    if (_moneyTables.contains(table) && !{MemberRole.owner, MemberRole.admin, MemberRole.cashier}.contains(role)) {
      return [];
    }
    if (_bossTables.contains(table) && !{MemberRole.owner, MemberRole.admin}.contains(role)) return [];
    final all =
        server
            .rows(table)
            .where((r) => (table == 'businesses' ? r['id'] : r['business_id']) == businessId)
            .where((r) => DateTime.parse(r['synced_at']! as String).isAfter(since))
            .toList()
          ..sort((a, b) => (a['synced_at']! as String).compareTo(b['synced_at']! as String));
    return all.skip(offset).take(limit).map((r) => Map<String, Object?>.from(r)).toList();
  }
}

const _bossTables = {'suppliers', 'purchases', 'supplier_payments', 'stock_counts'};

const _ledgerTables = {
  'sales',
  'sale_items',
  'sale_payments',
  'credit_entries',
  'cash_movements',
  'inventory_movements',
};
const _moneyTables = {
  'sales',
  'sale_returns',
  'sale_payments',
  'cash_sessions',
  'cash_movements',
  'credit_entries',
  'customers',
  'inventory_movements',
};
