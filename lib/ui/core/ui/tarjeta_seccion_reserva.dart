import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:flutter/material.dart';

class TarjetaSeccionReserva extends StatelessWidget {
  const TarjetaSeccionReserva({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: TemaApp.superficie,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TemaApp.borde, width: 1.2),
      ),
      child: child,
    );
  }
}
