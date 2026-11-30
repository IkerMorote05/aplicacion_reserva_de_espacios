import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/decoracion_runica_espacio.dart';
import 'package:flutter/material.dart';

class DestinoBarraRunica {
  const DestinoBarraRunica({
    required this.etiqueta,
    required this.esTiwaz,
    this.colorActivo = TemaApp.azul,
  });

  final String etiqueta;
  final bool esTiwaz;
  final Color colorActivo;
}

class ItemBarraRunica extends StatelessWidget {
  const ItemBarraRunica({
    super.key,
    required this.destino,
    required this.seleccionado,
    required this.compacto,
    required this.onTap,
  });

  final DestinoBarraRunica destino;
  final bool seleccionado;
  final bool compacto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color acento = destino.colorActivo;
    final Color colorRuna = seleccionado ? acento : TemaApp.textoSecundario;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: acento.withValues(alpha: 0.16),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (seleccionado)
              Positioned(
                top: 0,
                left: 20,
                right: 20,
                child: Container(
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: acento,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(4),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: acento.withValues(alpha: 0.65),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  InsigniaRunicaEspacio(
                    color: colorRuna,
                    esTiwaz: destino.esTiwaz,
                    tamano: seleccionado ? 24 : 21,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    destino.etiqueta,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: TemaApp.fuente,
                      color: seleccionado
                          ? TemaApp.tinta
                          : TemaApp.textoSecundario,
                      fontSize: compacto ? 11 : 12,
                      fontWeight: seleccionado
                          ? FontWeight.w800
                          : FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
