import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import '../domain/team.dart';
import 'remote_mapping.dart';

enum SyncFailure { network, auth, rejected }

class SyncException implements Exception {
  const SyncException(this.kind, this.message);

  final SyncFailure kind;
  final String message;

  @override
  String toString() => message;
}

/// Lo que el motor necesita del servidor. Hay una versión real (Supabase) y una
/// simulada para las pruebas.
abstract class SyncRemote {
  String? get userId;
  String? get email;
  Stream<void> get authChanges;

  Future<void> signIn(String email, String password);

  /// true si la cuenta quedó con sesión; false si falta confirmar el correo.
  Future<bool> signUp(String email, String password);
  Future<void> signOut();

  /// "Entrar con Google" ya está configurado.
  bool get googleReady;

  /// Entra con la cuenta de Google del celular. false si la persona lo canceló, o si es el navegador:
  /// ahí se va a la página de Google y la sesión se abre al regresar.
  Future<bool> signInWithGoogle();

  /// Manda el correo para elegir una contraseña nueva.
  Future<void> sendPasswordReset(String email);
  Future<void> updatePassword(String password);

  /// Abre la sesión que trae un enlace de los correos de la cuenta. false si el enlace sirvió
  /// pero se abrió en otro celular: el correo queda confirmado y solo falta entrar.
  Future<bool> openAuthLink(Uri uri);

  /// El negocio al que pertenece el usuario, si tiene, y su rol en él.
  /// Los negocios a los que pertenece la cuenta, el más antiguo primero, con el puesto en cada uno.
  Future<List<({String id, String name, MemberRole role})>> myBusinesses();
  Future<void> createBusiness({required String id, required String name});

  // Equipo
  /// Se une al negocio del código. Devuelve el id de ese negocio.
  Future<String> acceptInvite(String code);
  Future<String> createInvite(String businessId, MemberRole role, String name);
  Future<List<TeamMember>> members(String businessId);
  Future<List<TeamInvite>> invites(String businessId);
  Future<void> revokeInvite(String inviteId);
  Future<void> removeMember(String memberId);

  /// Borra la cuenta: los negocios donde es dueño (con sus fotos) y el usuario. Cierra la sesión.
  Future<void> deleteAccount();

  /// Avisa cuando otro teléfono cambia comandas o platillos (Supabase Realtime).
  Stream<void> live(String businessId);

  Future<void> upsert(String table, String businessId, List<RemoteRow> rows);
  Future<List<RemoteRow>> changes(
    String table,
    String businessId,
    DateTime since, {
    required int offset,
    required int limit,
  });

  /// Fotos de producto y logo en el almacenamiento privado del negocio (bucket "product-photos").
  Future<void> uploadPhoto(String path, Uint8List bytes);
  Future<Uint8List> downloadPhoto(String path);
}

class SupabaseRemote implements SyncRemote {
  SupabaseRemote(this.client);

  final SupabaseClient client;

  static const _photos = 'product-photos';

  @override
  Future<void> uploadPhoto(String path, Uint8List bytes) => _guard(
    () => client.storage
        .from(_photos)
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(upsert: true, contentType: path.endsWith('.png') ? 'image/png' : 'image/jpeg'),
        ),
  );

  @override
  Future<Uint8List> downloadPhoto(String path) => _guard(() => client.storage.from(_photos).download(path));

  @override
  String? get userId => client.auth.currentUser?.id;

  @override
  String? get email => client.auth.currentUser?.email;

  @override
  Stream<void> get authChanges => client.auth.onAuthStateChange.map((_) {});

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on SyncException {
      rethrow;
    } on AuthException catch (e) {
      throw SyncException(SyncFailure.auth, _authMessage(e));
    } on PostgrestException catch (e) {
      final expired = e.code == 'PGRST301' || e.code == '401' || e.message.contains('JWT');
      throw SyncException(expired ? SyncFailure.auth : SyncFailure.rejected, _teamMessage(e.message));
    } catch (e) {
      final text = e.toString();
      final network =
          e is TimeoutException ||
          text.contains('SocketException') ||
          text.contains('ClientException') ||
          text.contains('Failed host lookup') ||
          text.contains('Connection');
      if (network) {
        throw const SyncException(SyncFailure.network, 'Sin conexión con el servidor');
      }
      throw SyncException(SyncFailure.rejected, text);
    }
  }

  /// Errores de las funciones del equipo (0005_team.sql), en palabras del usuario.
  static String _teamMessage(String m) => switch (m) {
    'invalid_invite' => 'Ese código no existe, ya se usó o ya venció. Pide otro',
    'too_many_attempts' => 'Demasiados códigos equivocados. Espera 15 minutos y vuelve a intentar',
    'already_member' => 'Tu cuenta ya pertenece a un negocio. Para unirte a otro, usa otra cuenta',
    'not_allowed' => 'Solo el dueño o un administrador pueden hacer esto',
    _ => m,
  };

  static String _authMessage(AuthException e) {
    final m = e.message.toLowerCase();
    if (m.contains('invalid login')) return 'Correo o contraseña incorrectos';
    if (m.contains('not confirmed')) return 'Falta confirmar tu correo: abre el mensaje que te mandamos';
    if (m.contains('already registered')) return 'Ese correo ya tiene cuenta. Entra con tu contraseña';
    if (m.contains('password') && (m.contains('at least') || m.contains('characters'))) {
      return 'La contraseña es muy corta: usa al menos 8 caracteres';
    }
    if (m.contains('rate limit')) return 'Demasiados intentos. Espera unos minutos';
    if (m.contains('expired') || m.contains('invalid flow state')) return 'El enlace ya venció o ya se usó. Pide otro';
    if (m.contains('different from the old')) return 'La contraseña nueva debe ser distinta a la anterior';
    if (m.contains('no code detected')) return 'Ese enlace no está completo. Pide otro correo';
    if (m.contains('socket') || m.contains('network') || m.contains('host lookup')) {
      return 'Sin conexión con el servidor';
    }
    return e.message;
  }

  @override
  Future<void> signIn(String email, String password) =>
      _guard(() => client.auth.signInWithPassword(email: email.trim(), password: password));

  @override
  Future<bool> signUp(String email, String password) => _guard(() async {
    final res = await client.auth.signUp(email: email.trim(), password: password, emailRedirectTo: AuthLinks.confirmed);
    return res.session != null;
  });

  @override
  bool get googleReady => GoogleAcceso.webClientId.isNotEmpty;

  // Solo la parte de Android: el paquete completo carga un script de Google en la web en cada arranque.
  static Future<void>? _google;

  @override
  Future<bool> signInWithGoogle() => _guard(() async {
    if (kIsWeb) {
      await client.auth.signInWithOAuth(OAuthProvider.google, redirectTo: '${Uri.base.origin}${Uri.base.path}');
      return false;
    }
    try {
      await (_google ??= GoogleSignInPlatform.instance.init(
        const InitParameters(serverClientId: GoogleAcceso.webClientId),
      ));
      final account = await GoogleSignInPlatform.instance.authenticate(const AuthenticateParameters());
      final idToken = account.authenticationTokens.idToken;
      if (idToken == null) throw const SyncException(SyncFailure.auth, _sinGoogle);
      await client.auth.signInWithIdToken(provider: OAuthProvider.google, idToken: idToken);
      return true;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return false;
      debugPrint('Google: ${e.code} ${e.description}');
      throw const SyncException(SyncFailure.auth, _sinGoogle);
    }
  });

  static const _sinGoogle = 'No se pudo entrar con Google en este celular. Entra con tu correo y contraseña';

  @override
  Future<void> signOut() => _guard(() => client.auth.signOut());

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => client.auth.resetPasswordForEmail(email.trim(), redirectTo: AuthLinks.newPassword));

  @override
  Future<void> updatePassword(String password) =>
      _guard(() => client.auth.updateUser(UserAttributes(password: password)));

  @override
  Future<bool> openAuthLink(Uri uri) => _guard(() async {
    try {
      await client.auth.getSessionFromUrl(uri);
      return true;
    } on AuthException catch (e) {
      // La clave para abrir la sesión se guarda en el celular que pidió el correo.
      if (e.message.toLowerCase().contains('code verifier')) return false;
      rethrow;
    }
  });

  @override
  Future<List<({String id, String name, MemberRole role})>> myBusinesses() => _guard(() async {
    final uid = userId;
    if (uid == null) return const [];
    final rows = await client
        .from('business_members')
        .select('business_id, role, businesses(name)')
        .eq('user_id', uid)
        .isFilter('deleted_at', null)
        .order('created_at');
    return [
      for (final row in rows)
        (
          id: row['business_id'] as String,
          name: ((row['businesses'] as Map<String, dynamic>?)?['name'] as String?) ?? 'Mi negocio',
          role: MemberRole.fromRemote(row['role'] as String?) ?? MemberRole.cashier,
        ),
    ];
  });

  @override
  Future<String> acceptInvite(String code) => _guard(() async {
    // Con un código equivocado el servidor regresa null (y anota el intento: ver 0024_invite_attempts.sql).
    final id = await client.rpc<dynamic>('accept_invite', params: {'p_code': code});
    if (id == null) throw SyncException(SyncFailure.rejected, _teamMessage('invalid_invite'));
    return '$id';
  });

  @override
  Future<String> createInvite(String businessId, MemberRole role, String name) => _guard(
    () async =>
        await client.rpc('create_invite', params: {'p_business': businessId, 'p_role': role.name, 'p_name': name})
            as String,
  );

  @override
  Future<List<TeamMember>> members(String businessId) => _guard(() async {
    final rows = await client
        .from('business_members')
        .select('id, user_id, role, display_name')
        .eq('business_id', businessId)
        .isFilter('deleted_at', null)
        .order('created_at');
    return [
      for (final r in rows)
        TeamMember(
          id: r['id'] as String,
          userId: r['user_id'] as String,
          role: MemberRole.fromRemote(r['role'] as String?) ?? MemberRole.cashier,
          name: r['display_name'] as String?,
        ),
    ];
  });

  @override
  Future<List<TeamInvite>> invites(String businessId) => _guard(() async {
    final rows = await client
        .from('business_invites')
        .select('id, code, role, display_name, expires_at')
        .eq('business_id', businessId)
        .isFilter('used_at', null)
        .isFilter('revoked_at', null)
        .gt('expires_at', DateTime.now().toUtc().toIso8601String())
        .order('created_at');
    return [
      for (final r in rows)
        TeamInvite(
          id: r['id'] as String,
          code: r['code'] as String,
          role: MemberRole.fromRemote(r['role'] as String?) ?? MemberRole.cashier,
          name: r['display_name'] as String?,
          expiresAt: DateTime.parse(r['expires_at'] as String).toLocal(),
        ),
    ];
  });

  @override
  Future<void> revokeInvite(String inviteId) =>
      _guard(() => client.rpc('revoke_invite', params: {'p_invite': inviteId}));

  @override
  Future<void> removeMember(String memberId) =>
      _guard(() => client.rpc('remove_member', params: {'p_member': memberId}));

  @override
  Future<void> deleteAccount() => _guard(() async {
    // Las fotos se borran desde aquí: Storage no deja borrarlas desde la base.
    for (final b in await myBusinesses()) {
      if (b.role == MemberRole.owner) await _removeFolder(b.id);
    }
    await client.rpc<void>('delete_my_account');
    await client.auth.signOut();
  });

  Future<void> _removeFolder(String businessId) async {
    final bucket = client.storage.from(_photos);
    for (var round = 0; round < 50; round++) {
      final files = await bucket.list(path: businessId, searchOptions: const SearchOptions(limit: 100));
      if (files.isEmpty) return;
      await bucket.remove([for (final f in files) '$businessId/${f.name}']);
      if (files.length < 100) return;
    }
  }

  @override
  Future<void> createBusiness({required String id, required String name}) =>
      _guard(() => client.rpc('create_business', params: {'p_name': name, 'p_id': id}));

  @override
  Stream<void> live(String businessId) {
    late final RealtimeChannel channel;
    final controller = StreamController<void>(onCancel: () => client.removeChannel(channel));
    channel = client.channel('negocio-$businessId');
    for (final table in ['orders', 'order_items']) {
      channel.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: table,
        filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'business_id', value: businessId),
        callback: (_) => controller.add(null),
      );
    }
    channel.subscribe();
    return controller.stream;
  }

  @override
  Future<void> upsert(String table, String businessId, List<RemoteRow> rows) => _guard(() async {
    if (rows.isEmpty) return;
    // El negocio ya existe (lo crea create_business): aquí solo se cambian sus datos.
    if (table == 'businesses') {
      for (final r in rows) {
        await client.from('businesses').update({...r}..remove('id')).eq('id', businessId);
      }
      return;
    }
    await client.from(table).upsert([
      for (final r in rows) {...r, 'business_id': businessId},
    ], onConflict: 'id');
  });

  @override
  Future<List<RemoteRow>> changes(
    String table,
    String businessId,
    DateTime since, {
    required int offset,
    required int limit,
  }) => _guard(() async {
    // Los productos bajan por una función que les quita el costo a meseros y cocina (ver 0008_hide_cost.sql).
    if (table == 'products') {
      final rows = await client.rpc<List<dynamic>>(
        'pull_products',
        params: {
          'p_business_id': businessId,
          'p_since': since.toUtc().toIso8601String(),
          'p_offset': offset,
          'p_limit': limit,
        },
      );
      return [for (final r in rows) Map<String, Object?>.from(r as Map)];
    }
    final base = client.from(table).select();
    final filtered = table == 'businesses' ? base.eq('id', businessId) : base.eq('business_id', businessId);
    final rows = await filtered
        .gt('synced_at', since.toUtc().toIso8601String())
        .order('synced_at')
        .range(offset, offset + limit - 1);
    return [for (final r in rows) Map<String, Object?>.from(r)];
  });
}
