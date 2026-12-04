import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/data/services/sesion_controller.dart';
import 'package:aplicacion_reserva_espacios/routing/rutas_app.dart';
import 'package:aplicacion_reserva_espacios/ui/acceso/ui/homePantalla.dart';
import 'package:aplicacion_reserva_espacios/ui/acceso/ui/login_screen.dart';
import 'package:aplicacion_reserva_espacios/ui/perfil/ui/perfil_screen.dart';
import 'package:aplicacion_reserva_espacios/ui/acceso/ui/registro_screen.dart';

import 'package:aplicacion_reserva_espacios/ui/core/ui/barraNavegacion.dart';
import 'package:aplicacion_reserva_espacios/ui/espacios/ui/espacio_detalle_screen.dart';
import 'package:aplicacion_reserva_espacios/ui/espacios/ui/espacios_screen.dart';
import 'package:aplicacion_reserva_espacios/ui/reservas/ui/mis_reservas_screen.dart';
import 'package:aplicacion_reserva_espacios/ui/reservas/ui/nueva_reserva_screen.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'shell',
);
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: RutasApp.home,
  refreshListenable: sesionController,
  redirect: (context, state) {
    final bool conAcceso = sesionController.tieneAcceso;
    final bool enAcceso =
        state.uri.path == RutasApp.login || state.uri.path == RutasApp.crear;

    if (!conAcceso && !enAcceso) {
      return RutasApp.login;
    }
    if (conAcceso && enAcceso) {
      return RutasApp.home;
    }
    return null;
  },
  routes: [
    GoRoute(
      path: RutasApp.login,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: RutasApp.crear,
      builder: (context, state) => const RegistroScreen(),
    ),
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return Scaffold(
          backgroundColor: TemaApp.fondoOscuro,
          body: child,
          bottomNavigationBar: Barranavegacion(id: sesionController.usuarioId),
        );
      },
      routes: [
        GoRoute(
          path: RutasApp.home,
          builder: (context, state) => const Homepantalla(),
        ),
        GoRoute(
          path: RutasApp.espacios,
          builder: (context, state) => const EspaciosScreen(),
        ),
        GoRoute(
          path: RutasApp.reservas,
          builder: (context, state) => const MisReservasScreen(),
        ),
        GoRoute(
          path: RutasApp.perfil,
          builder: (context, state) => const PerfilScreen(),
        ),
        GoRoute(
          path: RutasApp.detalleEspacio,
          builder: (context, state) {
            final String espacioId = state.pathParameters['id'] ?? '';
            return EspacioDetalleScreen(espacioId: espacioId);
          },
        ),
        GoRoute(
          path: RutasApp.nuevaReserva, // '/nueva-reserva'
          builder: (context, state) {
            final String? espacioId = state.uri.queryParameters['espacioId'];
            final String? reservaId = state.uri.queryParameters['reservaId'];
            return NuevaReservaScreen(
              espacioIdInicial: espacioId,
              reservaIdInicial: reservaId,
            );
          },
        ),
      ],
    ),
  ],
);
