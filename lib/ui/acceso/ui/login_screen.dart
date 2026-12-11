import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/routing/rutas_app.dart';
import 'package:aplicacion_reserva_espacios/ui/acceso/view_models/auth_viewmodel.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/boton_decorado_runico.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/boton_invitado_runico.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/boton_responsive_runico.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/campo_input_runico.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/titulo_login_runico.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  String? _error;

  final AuthViewModel _viewModel = AuthViewModel();

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_onViewModelChanged);
  }

  void _onViewModelChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    _viewModel.dispose();
    _correoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  Future<void> _mostrarDialogoConfirmacionLogin(String nombreUsuario) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: TemaApp.superficie,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: TemaApp.ambar.withValues(alpha: 0.75)),
          ),
          title: const Text(
            'Sesión iniciada',
            style: TextStyle(
              fontFamily: TemaApp.fuente,
              color: TemaApp.tinta,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            'Bienvenido de nuevo, $nombreUsuario. Tu acceso al Valhalla está listo.',
            style: const TextStyle(
              fontFamily: TemaApp.fuente,
              color: TemaApp.textoSecundario,
              fontSize: 14,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Continuar',
                style: TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: TemaApp.ambar,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted) return;
    context.go(RutasApp.home);
  }

  Future<void> _mostrarDialogoIntentoRetroceso() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: TemaApp.superficie,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: TemaApp.borde),
          ),
          title: const Text(
            'Acceso requerido',
            style: TextStyle(
              fontFamily: TemaApp.fuente,
              color: TemaApp.tinta,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: const Text(
            'Inicia sesión o entra como invitado para acceder a la aplicación.',
            style: TextStyle(
              fontFamily: TemaApp.fuente,
              color: TemaApp.textoSecundario,
              fontSize: 14,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text(
                'Entendido',
                style: TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: TemaApp.ambar,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _iniciarSesion() async {
    final String correo = _correoController.text.trim();
    final String contrasena = _contrasenaController.text.trim();

    if (correo.isEmpty || contrasena.isEmpty) {
      setState(() {
        _error = 'Introduce tu correo y contraseña.';
      });
      return;
    }

    final bool ok = await _viewModel.iniciarSesion(
      correo: correo,
      contrasena: contrasena,
    );

    if (!mounted) return;

    if (!ok) {
      setState(() {
        _error =
            _viewModel.error ??
            'No se pudo iniciar sesión con esas credenciales.';
      });
      return;
    }

    setState(() => _error = null);
    final String nombre = _viewModel.usuarioActual?.nombre ?? correo;
    await _mostrarDialogoConfirmacionLogin(nombre);
  }

  void _entrarInvitado() {
    setState(() => _error = null);
    _viewModel.entrarComoInvitado();
    if (mounted) {
      context.go(RutasApp.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _mostrarDialogoIntentoRetroceso();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Inicio de sesión',
            style: TextStyle(fontWeight: FontWeight.bold, color: TemaApp.tinta),
          ),
          centerTitle: true,
          backgroundColor: TemaApp.fondo,
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final imageHeight = constraints.maxHeight < 600
                  ? 120.0
                  : constraints.maxHeight < 720
                  ? 160.0
                  : 220.0;

              return Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Center(
                      child: Image.asset(
                        'assets/images/logo2.jpeg',
                        width: 300,
                        height: imageHeight,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const TituloLoginRunico(
                      titulo: 'El mismisimo valhalla te espera',
                      subtitulo: 'Tu seleccion de lugares te espera',
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Encuentra tu lugar para disfrutar',
                      style: TextStyle(
                        fontSize: 16,
                        color: TemaApp.textoSecundario,
                      ),
                    ),
                    const SizedBox(height: 16),
                    CampoInputRunico(
                      etiqueta: 'Correo o usuario',
                      onChanged: (_) {
                        if (_error != null) setState(() => _error = null);
                      },
                      pista: 'nombre@dominio.com',
                      icono: Icons.person_outline,
                      controlador: _correoController,
                      teclado: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    CampoInputRunico(
                      etiqueta: 'Contraseña',
                      onChanged: (_) {
                        if (_error != null) setState(() => _error = null);
                      },
                      pista: '••••••••',
                      icono: Icons.lock_outline,
                      obscureText: true,
                      colorAcento: const Color(0xfff59e0b),
                      controlador: _contrasenaController,
                      teclado: TextInputType.visiblePassword,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: const TextStyle(
                          color: Color(0xfff59e0b),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    BotonDecoradoRunico(
                      texto: 'Iniciar sesion',
                      onPressed: _iniciarSesion,
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: BotonRunicoResponsive(
                            texto: 'Crear cuenta',
                            icono: Icons.person_add,
                            variante: VarianteBotonRunico.secundario,
                            colorBrillo: const Color(0xfff59e0b),
                            onPressed: () => context.go(RutasApp.crear),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: BotonInvitadoRunico(
                            cargando: _viewModel.cargando,
                            onPressed: _entrarInvitado,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
