import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ticket_text.dart';
import '../../data/sync_remote.dart';
import '../../state/profiles.dart';
import '../../state/store.dart';
import '../../state/sync.dart';
import '../../theme/colors.dart';
import '../../theme/theme.dart';
import '../widgets/buttons.dart';
import 'failed_changes.dart';
import 'google_button.dart';

/// Cuenta y respaldo en la nube. Entrar es opcional: sin cuenta todo funciona en el teléfono.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key, this.notice, this.autoLink = false, this.join = false, this.google = false});

  /// Aviso al abrir, por ejemplo al volver del correo de confirmación.
  final String? notice;

  /// Enlaza el teléfono en cuanto abre, si ya hay sesión.
  final bool autoLink;

  /// Viene de "Me invitaron a un negocio": pide el código de invitación.
  final bool join;

  /// Viene del botón "Entrar con Google" de la bienvenida: empieza solo.
  final bool google;

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  late bool _creating = widget.join;
  bool _working = false;
  String? _error;
  String? _info;

  @override
  void initState() {
    super.initState();
    _info = widget.notice;
    if (widget.google) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _enterWithGoogle());
    }
    if (widget.autoLink) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final sync = ref.read(syncProvider);
        if (mounted && sync.signedIn && !sync.linked) _link();
      });
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  SyncController get _sync => ref.read(syncProvider.notifier);

  Future<void> _submit() async {
    final email = _email.text.trim();
    if (!email.contains('@') || email.length < 5) {
      setState(() => _error = 'Escribe tu correo');
      return;
    }
    // Cuentas nuevas: 8 o más. Al entrar se aceptan las de 6 que ya existían.
    final minLength = _creating ? 8 : 6;
    if (_password.text.length < minLength) {
      setState(() => _error = 'La contraseña debe tener al menos $minLength caracteres');
      return;
    }
    setState(() {
      _working = true;
      _error = null;
      _info = null;
    });
    try {
      if (_creating) {
        final signedIn = await _sync.signUp(email, _password.text);
        if (!signedIn) {
          // Al volver del correo se usa el código para unirse.
          if (_inviteCode != null) _sync.pendingInvite = _inviteCode;
          setState(
            () => _info =
                'Te mandamos un correo a $email. Ábrelo en este celular y toca el enlace: la app se abre con tu cuenta lista.',
          );
          _creating = false;
          return;
        }
      } else {
        await _sync.signIn(email, _password.text);
      }
      _password.clear();
      await _link();
    } on SyncException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _enterWithGoogle() async {
    if (widget.join && _inviteCode == null) {
      setState(() => _error = 'Primero escribe el código que te mandaron');
      return;
    }
    setState(() {
      _working = true;
      _error = null;
      _info = null;
    });
    try {
      final signedIn = await _sync.signInWithGoogle();
      if (signedIn && mounted) await _link();
    } on SyncException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _forgot() async {
    final email = _email.text.trim();
    if (!email.contains('@') || email.length < 5) {
      setState(() => _error = 'Escribe tu correo y vuelve a tocar "Olvidé mi contraseña"');
      return;
    }
    setState(() {
      _working = true;
      _error = null;
      _info = null;
    });
    try {
      await _sync.sendPasswordReset(email);
      setState(
        () => _info = 'Te mandamos un correo a $email. Ábrelo en este celular para elegir una contraseña nueva.',
      );
    } on SyncException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  String? get _inviteCode {
    final code = _code.text.trim();
    return code.isEmpty ? _sync.pendingInvite : code;
  }

  /// Enlaza el teléfono con la cuenta (o lo une al negocio del código) y explica qué pasó.
  Future<void> _link() async {
    setState(() => _working = true);
    try {
      final code = _inviteCode;
      final outcome = code == null ? await _sync.ensureLinked() : await _sync.joinWithCode(code);
      if (!mounted) return;
      final store = ref.read(storeProvider);
      switch (outcome.result) {
        case LinkResult.uploaded:
          _done('Listo: ${store.businessName} quedó respaldado en la nube.');
        case LinkResult.synced:
          _done('Listo: este teléfono está al día con tu cuenta.');
        case LinkResult.downloaded:
          _done(
            code == null ? 'Bajamos ${outcome.remoteName} a este teléfono.' : 'Ya eres parte de ${outcome.remoteName}.',
          );
        case LinkResult.needsBusiness when widget.google && !store.hasBusiness:
          _done('¡Listo! Ahora ponle nombre a tu negocio para empezar.');
        case LinkResult.needsBusiness:
          setState(
            () => _info = store.isDemo
                ? 'La tiendita de ejemplo no se sube a la nube. Bórrala desde Más y empieza tu negocio: se respaldará solo.'
                : 'Tu cuenta todavía no tiene negocio. Escribe su nombre en la bienvenida para empezar.',
          );
        case LinkResult.conflict:
          await _askReplace(outcome);
        case LinkResult.joinedOther:
          // Ya tiene otro negocio en este teléfono: el nuevo se abre aparte, en "Mis negocios".
          final switcher = ref.read(businessSwitcherProvider);
          if (switcher == null) {
            _done('Ya eres parte de ${outcome.remoteName}. Ábrelo desde Mis negocios.');
          } else {
            await ref.read(storeProvider.notifier).flush();
            if (mounted) Navigator.of(context).maybePop();
            await switcher.openCloudBusiness(id: outcome.remoteId!, name: outcome.remoteName!);
          }
      }
    } on SyncException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _done(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    Navigator.of(context).maybePop();
  }

  Future<void> _askReplace(LinkOutcome outcome) async {
    final local = ref.read(storeProvider).businessName;
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hay dos negocios distintos'),
        content: Text(
          'Tu cuenta tiene "${outcome.remoteName}" y este teléfono tiene "$local". '
          'Puedes tener los dos (cada uno aparte, en Mis negocios) o reemplazar lo de este teléfono con lo de '
          'tu cuenta (lo de "$local" que no esté en la nube se pierde).',
          style: GText.sans(size: 14, weight: FontWeight.w400),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop('dejar'), child: const Text('Dejarlo así')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('reemplazar'),
            child: Text(
              'Reemplazar',
              style: GText.sans(size: 14, weight: FontWeight.w800, color: GColors.rojo),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop('los dos'),
            child: Text(
              'Tener los dos',
              style: GText.sans(size: 14, weight: FontWeight.w800, color: GColors.cenote),
            ),
          ),
        ],
      ),
    );
    if (choice == 'los dos') {
      await _sync.ensureLinked(createIfNew: true);
      if (mounted) _done('Listo: "$local" quedó respaldado. "${outcome.remoteName}" está en Mis negocios.');
      return;
    }
    final ok = choice == 'reemplazar';
    if (ok != true) {
      setState(() => _info = 'Este teléfono sigue sin respaldo. Puedes cerrar sesión o reemplazarlo cuando quieras.');
      return;
    }
    await _sync.downloadBusiness(outcome.remoteId!, outcome.remoteName!);
    if (mounted) _done('Bajamos ${outcome.remoteName} a este teléfono.');
  }

  Future<void> _signOut() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Cerrar sesión?'),
        content: Text(
          'Tus datos se quedan en este teléfono. Lo que falte por subir se sube cuando vuelvas a entrar.',
          style: GText.sans(size: 14, weight: FontWeight.w400),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Cerrar sesión')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _sync.signOut();
    } on SyncException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  /// Google Play lo pide: borrar la cuenta desde la app. Se confirma escribiendo BORRAR.
  Future<void> _deleteAccount() async {
    final typed = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setInner) => AlertDialog(
          title: const Text('¿Borrar tu cuenta?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Se borra tu cuenta de Gavilán. Si eres dueño de un negocio, se borra de la nube con todo su '
                'historial (ventas, fiados, productos, fotos) y tu equipo pierde el acceso. Lo que registraste en '
                'negocios de otros se queda allá, sin tu nombre de usuario.\n\nNo se puede deshacer.',
                style: GText.sans(size: 14, weight: FontWeight.w400),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: typed,
                onChanged: (_) => setInner(() {}),
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: 'Escribe BORRAR para confirmar'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancelar')),
            TextButton(
              onPressed: typed.text.trim().toUpperCase() == 'BORRAR' ? () => Navigator.of(ctx).pop(true) : null,
              child: Text(
                'Borrar cuenta',
                style: GText.sans(size: 14, weight: FontWeight.w800, color: GColors.rojo),
              ),
            ),
          ],
        ),
      ),
    );
    typed.dispose();
    if (ok != true || !mounted) return;
    setState(() => _working = true);
    try {
      await _sync.deleteAccount();
      if (mounted) setState(() => _info = 'Tu cuenta se borró.');
    } on SyncException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sync = ref.watch(syncProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: GColors.fondo,
        surfaceTintColor: Colors.transparent,
        title: Text(
          widget.join && !sync.signedIn ? 'Unirme a un negocio' : 'Cuenta y respaldo',
          style: GText.sans(size: 17, weight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            if (!sync.configured)
              Text(
                'El respaldo en la nube funciona en la app del teléfono. Aquí todo se guarda solo mientras la página está abierta.',
                style: GText.sans(size: 14, weight: FontWeight.w400),
              )
            else if (!sync.signedIn)
              ..._loginForm()
            else
              ..._accountView(sync),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: GText.sans(size: 13.5, color: GColors.rojo)),
            ],
            if (_info != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: GColors.superficie,
                  border: Border.all(color: GColors.linea),
                  borderRadius: BorderRadius.circular(GShape.radiusSmall),
                ),
                child: Text(_info!, style: GText.sans(size: 13.5, weight: FontWeight.w400)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _codeField() => TextField(
    controller: _code,
    textCapitalization: TextCapitalization.characters,
    autocorrect: false,
    onChanged: (_) => setState(() => _error = null),
    style: GText.figures(size: 16, weight: FontWeight.w700),
    decoration: const InputDecoration(labelText: 'Código de invitación', hintText: 'ABCD-EFGH'),
  );

  List<Widget> _loginForm() => [
    Text(
      widget.join
          ? 'Escribe el código que te mandó el dueño del negocio. Después crea tu cuenta (o entra, si ya tienes una) '
                'y la app baja el negocio a este teléfono.'
          : 'Con una cuenta, tus ventas, fiados y cortes se respaldan en la nube y puedes usarlos en otro teléfono. '
                'Sin cuenta, todo sigue funcionando en este teléfono.',
      style: GText.sans(size: 14, weight: FontWeight.w400, color: GColors.tintaSuave),
    ),
    const SizedBox(height: 18),
    if (widget.join) ...[_codeField(), const SizedBox(height: 10)],
    if (_sync.googleReady) ...[
      GoogleButton(onPressed: _working ? null : _enterWithGoogle),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            const Expanded(child: Divider(color: GColors.linea)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('o con tu correo', style: GText.muted(size: 13)),
            ),
            const Expanded(child: Divider(color: GColors.linea)),
          ],
        ),
      ),
    ],
    TextField(
      controller: _email,
      keyboardType: TextInputType.emailAddress,
      autocorrect: false,
      textInputAction: TextInputAction.next,
      onChanged: (_) => setState(() => _error = null),
      decoration: const InputDecoration(labelText: 'Correo', hintText: 'tunegocio@gmail.com'),
    ),
    const SizedBox(height: 10),
    TextField(
      controller: _password,
      obscureText: true,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _working ? null : _submit(),
      onChanged: (_) => setState(() => _error = null),
      decoration: InputDecoration(labelText: 'Contraseña', helperText: _creating ? 'Al menos 8 caracteres' : null),
    ),
    const SizedBox(height: 16),
    GButton(
      label: _working ? 'Un momento…' : (_creating ? 'Crear cuenta' : 'Entrar'),
      expand: true,
      big: true,
      onPressed: _working ? null : _submit,
    ),
    const SizedBox(height: 8),
    TextButton(
      onPressed: _working
          ? null
          : () => setState(() {
              _creating = !_creating;
              _error = null;
              _info = null;
            }),
      child: Text(
        _creating ? 'Ya tengo cuenta: entrar' : 'No tengo cuenta: crear una',
        style: GText.sans(size: 14, weight: FontWeight.w800, color: GColors.marca),
      ),
    ),
    if (!_creating)
      TextButton(
        onPressed: _working ? null : _forgot,
        child: Text('Olvidé mi contraseña', style: GText.sans(size: 14, color: GColors.tintaSuave)),
      ),
  ];

  List<Widget> _accountView(SyncStatus sync) {
    final (state, color) = switch (sync) {
      SyncStatus(linked: false) => ('Este teléfono todavía no está enlazado', GColors.tintaSuave),
      SyncStatus(online: false) => ('Sin internet: se sube al volver la señal', GColors.izamal),
      SyncStatus(problem: final p?) => (p, GColors.rojo),
      SyncStatus(pending: final n) when n > 0 => ('Faltan $n cambios por subir', GColors.izamal),
      _ => ('Todo respaldado', GColors.cenote),
    };
    return [
      Text('Entraste como', style: GText.muted(size: 13)),
      Text(sync.email!, style: GText.sans(size: 17, weight: FontWeight.w800)),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: GColors.superficie,
          border: Border.all(color: GColors.linea),
          borderRadius: BorderRadius.circular(GShape.radiusSmall),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(state, style: GText.sans(size: 14, weight: FontWeight.w800)),
                ),
              ],
            ),
            if (sync.lastSync != null) ...[
              const SizedBox(height: 6),
              Text('Último respaldo: ${dateTimeLabel(sync.lastSync!)}', style: GText.muted()),
            ],
          ],
        ),
      ),
      const FailedChanges(),
      const SizedBox(height: 16),
      if (!sync.linked) ...[
        Text(
          '¿Te invitaron a un negocio? Escribe el código. Si no, enlaza este teléfono con tu cuenta.',
          style: GText.muted(size: 13),
        ),
        const SizedBox(height: 8),
        _codeField(),
        const SizedBox(height: 10),
        GButton(
          label: _working ? 'Un momento…' : (_code.text.trim().isEmpty ? 'Enlazar este teléfono' : 'Unirme al negocio'),
          expand: true,
          onPressed: _working ? null : _link,
        ),
      ] else
        GButton(
          label: sync.busy ? 'Respaldando…' : 'Respaldar ahora',
          kind: GButtonKind.money,
          icon: Icons.cloud_upload_outlined,
          expand: true,
          onPressed: sync.busy ? null : () => _sync.syncNow(),
        ),
      const SizedBox(height: 10),
      GButton(label: 'Cerrar sesión', kind: GButtonKind.outline, expand: true, onPressed: _signOut),
      const SizedBox(height: 6),
      TextButton(
        onPressed: _working ? null : _deleteAccount,
        child: Text('Borrar mi cuenta', style: GText.sans(size: 13, color: GColors.rojo)),
      ),
      // En el navegador la sesión se queda guardada: en una computadora de varios, mejor cerrarla al terminar.
      if (kIsWeb)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(
            'Si esta computadora la usan otras personas, cierra sesión al terminar.',
            textAlign: TextAlign.center,
            style: GText.muted(size: 12.5),
          ),
        ),
    ];
  }
}
