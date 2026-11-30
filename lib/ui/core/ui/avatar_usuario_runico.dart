import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/data/services/sesion_controller.dart';
import 'package:aplicacion_reserva_espacios/routing/rutas_app.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AvatarUsuarioRunico extends StatelessWidget {
  const AvatarUsuarioRunico({super.key, this.tamano = 42});

  final double tamano;

  void _alPulsar(BuildContext context) {
    if (sesionController.estaLogueado) {
      context.go(RutasApp.perfil);
    } else {
      sesionController.cerrarSesion();
      context.go(RutasApp.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sesionController,
      builder: (context, _) {
        final bool logueado = sesionController.estaLogueado;
        final Color acento = logueado ? TemaApp.azul : TemaApp.ambar;

        return Tooltip(
          message: logueado ? 'Ver perfil' : 'Iniciar sesión',
          child: Material(
            color: TemaApp.superficie,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _alPulsar(context),
              splashColor: acento.withValues(alpha: 0.22),
              highlightColor: acento.withValues(alpha: 0.10),
              child: Container(
                width: tamano,
                height: tamano,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: acento.withValues(alpha: 0.70),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: acento.withValues(alpha: 0.14),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Text(
                  sesionController.iniciales,
                  style: TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: acento,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
