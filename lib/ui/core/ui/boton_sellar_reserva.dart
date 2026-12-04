import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:flutter/material.dart';

class BotonSellarReserva extends StatelessWidget {
  const BotonSellarReserva({
    super.key,
    required this.cargando,
    required this.onPressed,
  });

  final bool cargando;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: TemaApp.superficie,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: cargando ? null : onPressed,
          splashColor: TemaApp.ambar.withValues(alpha: 0.2),
          highlightColor: TemaApp.ambar.withValues(alpha: 0.08),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: TemaApp.ambar.withValues(alpha: 0.85),
                width: 1.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: TemaApp.ambar.withValues(alpha: 0.14),
                  blurRadius: 14,
                ),
              ],
            ),
            child: Center(
              child: cargando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: TemaApp.ambar,
                      ),
                    )
                  : const Text(
                      'Confirmar reserva',
                      style: TextStyle(
                        fontFamily: TemaApp.fuente,
                        color: TemaApp.ambar,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
