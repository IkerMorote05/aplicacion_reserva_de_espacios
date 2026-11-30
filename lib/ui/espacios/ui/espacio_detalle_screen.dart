import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/routing/rutas_app.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/avatar_usuario_runico.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/decoracion_runica_espacio.dart';
import 'package:aplicacion_reserva_espacios/ui/espacios/view_models/espacio_detalle_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EspacioDetalleScreen extends StatefulWidget {
  const EspacioDetalleScreen({super.key, required this.espacioId});

  final String espacioId;

  @override
  State<EspacioDetalleScreen> createState() => _EspacioDetalleScreenState();
}

class _EspacioDetalleScreenState extends State<EspacioDetalleScreen> {
  late final EspacioDetalleViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = EspacioDetalleViewModel(espacioId: widget.espacioId);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _reservarEspacio() {
    context.go(RutasApp.rutaNuevaReserva(espacioId: _viewModel.idResuelto));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: TemaApp.fondoOscuro,
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _CabeceraDetalle(
                        onVolver: () => context.go(RutasApp.espacios),
                      ),
                      const SizedBox(height: 22),
                      _TarjetaDetalleEspacio(viewModel: _viewModel),
                      const SizedBox(height: 24),
                      _BotonReservarEspacio(
                        precioTexto: _viewModel.precioTexto,
                        onPressed: _reservarEspacio,
                      ),
                    ],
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

class _CabeceraDetalle extends StatelessWidget {
  const _CabeceraDetalle({required this.onVolver});

  final VoidCallback onVolver;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Material(
          color: TemaApp.superficie,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onVolver,
            child: Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: TemaApp.borde),
              ),
              child: const Icon(
                Icons.arrow_back,
                color: TemaApp.tinta,
                size: 20,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        const InsigniaRunicaEspacio(
          color: TemaApp.ambar,
          esTiwaz: true,
          tamano: 22,
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Text(
            'DETALLE DEL ESPACIO',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: TemaApp.fuente,
              color: TemaApp.tinta,
              fontSize: 19,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
        ),
        const SizedBox(width: 12),
        const AvatarUsuarioRunico(),
      ],
    );
  }
}

class _TarjetaDetalleEspacio extends StatelessWidget {
  const _TarjetaDetalleEspacio({required this.viewModel});

  final EspacioDetalleViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: TemaApp.superficie,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: TemaApp.ambar.withValues(alpha: 0.60),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: TemaApp.ambar.withValues(alpha: 0.12),
            blurRadius: 16,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ImagenEspacio(ruta: viewModel.imagen),
          const SizedBox(height: 18),
          Text(
            viewModel.nombre,
            style: const TextStyle(
              fontFamily: TemaApp.fuente,
              color: TemaApp.tinta,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _DatoRunicoChip(
                texto: viewModel.precioTexto,
                color: TemaApp.ambar,
                esTiwaz: true,
              ),
              _DatoRunicoChip(
                texto: viewModel.capacidadTexto,
                color: TemaApp.azul,
                esTiwaz: false,
              ),
              _DatoRunicoChip(
                texto: viewModel.ubicacionTexto,
                color: TemaApp.azul,
                esTiwaz: true,
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(color: TemaApp.borde, height: 1),
          const SizedBox(height: 18),
          const Text(
            'DESCRIPCIÓN',
            style: TextStyle(
              fontFamily: TemaApp.fuente,
              color: TemaApp.textoSecundario,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            viewModel.descripcion,
            style: const TextStyle(
              fontFamily: TemaApp.fuente,
              color: TemaApp.tinta,
              fontSize: 15,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _ImagenEspacio extends StatelessWidget {
  const _ImagenEspacio({required this.ruta});

  final String? ruta;

  bool get _esUrl {
    if (ruta == null) return false;
    final String lower = ruta!.trim().toLowerCase();
    return lower.startsWith('http://') || lower.startsWith('https://');
  }

  Widget _fallback(String motivo) {
    return Container(
      height: 200,
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: TemaApp.fondoOscuro,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: TemaApp.borde),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const InsigniaRunicaEspacio(
            color: TemaApp.ambar,
            esTiwaz: true,
            tamano: 28,
          ),
          const SizedBox(height: 8),
          Text(
            motivo,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: TemaApp.fuente,
              color: TemaApp.textoSecundario,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? limpia = ruta?.trim();
    if (limpia == null || limpia.isEmpty) {
      return _fallback('Este espacio no tiene imagen asignada');
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: TemaApp.fondoOscuro,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: TemaApp.borde),
        ),
        child: _esUrl
            ? Image.network(
                limpia,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(color: TemaApp.ambar),
                  );
                },
                errorBuilder: (_, _, _) =>
                    _fallback('No se pudo cargar la URL: $limpia'),
              )
            : Image.asset(
                limpia,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    _fallback('Asset no encontrado: $limpia'),
              ),
      ),
    );
  }
}

class _DatoRunicoChip extends StatelessWidget {
  const _DatoRunicoChip({
    required this.texto,
    required this.color,
    required this.esTiwaz,
  });

  final String texto;
  final Color color;
  final bool esTiwaz;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: TemaApp.fondoOscuro,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.70)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InsigniaRunicaEspacio(color: color, esTiwaz: esTiwaz, tamano: 14),
          const SizedBox(width: 7),
          Text(
            texto,
            style: TextStyle(
              fontFamily: TemaApp.fuente,
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _BotonReservarEspacio extends StatelessWidget {
  const _BotonReservarEspacio({
    required this.precioTexto,
    required this.onPressed,
  });

  final String precioTexto;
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
          onTap: onPressed,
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const InsigniaRunicaEspacio(
                  color: TemaApp.ambar,
                  esTiwaz: true,
                  tamano: 18,
                ),
                const SizedBox(width: 10),
                Text(
                  'Reservar espacio · $precioTexto',
                  style: const TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: TemaApp.ambar,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
