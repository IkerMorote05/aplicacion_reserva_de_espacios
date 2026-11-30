import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/routing/rutas_app.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/avatar_usuario_runico.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/decoracion_runica_espacio.dart';
import 'package:aplicacion_reserva_espacios/ui/reservas/view_models/mis_reservas_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MisReservasScreen extends StatefulWidget {
  const MisReservasScreen({super.key});

  @override
  State<MisReservasScreen> createState() => _MisReservasScreenState();
}

class _MisReservasScreenState extends State<MisReservasScreen> {
  late final MisReservasViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = MisReservasViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  String _leerTexto(dynamic objeto, List<String> campos, String defecto) {
    for (final String campo in campos) {
      try {
        final dynamic valor = switch (campo) {
          'espacioNombre' => (objeto as dynamic).espacioNombre,
          'nombreEspacio' => (objeto as dynamic).nombreEspacio,
          'espacio' => (objeto as dynamic).espacio,
          'fecha' => (objeto as dynamic).fecha,
          'fechaReserva' => (objeto as dynamic).fechaReserva,
          'horario' => (objeto as dynamic).horario,
          'estado' => (objeto as dynamic).estado,
          'id' => (objeto as dynamic).id,
          _ => null,
        };
        if (valor != null && valor.toString().trim().isNotEmpty) {
          return valor.toString().trim();
        }
      } catch (_) {}
    }
    return defecto;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final List<dynamic> reservas = _viewModel.reservasUsuario;

        return Scaffold(
          backgroundColor: TemaApp.fondoOscuro,
          body: SafeArea(
            bottom: false,
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const InsigniaRunicaEspacio(
                          color: TemaApp.ambar,
                          esTiwaz: true,
                          tamano: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'MIS RESERVAS',
                                style: TextStyle(
                                  fontFamily: TemaApp.fuente,
                                  color: TemaApp.tinta,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.1,
                                ),
                              ),
                              Text(
                                'Crónica de espacios de ${_viewModel.nombreUsuario}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: TemaApp.fuente,
                                  color: TemaApp.textoSecundario,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        const AvatarUsuarioRunico(),
                      ],
                    ),
                  ),
                ),
                if (reservas.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EstadoSinReservas(
                      onExplorar: () => context.go(RutasApp.espacios),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                    sliver: SliverList.separated(
                      itemCount: reservas.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final dynamic reserva = reservas[index];
                        final String espacio = _leerTexto(reserva, [
                          'espacioNombre',
                          'nombreEspacio',
                          'espacio',
                        ], 'Espacio reservado');
                        final String fecha = _leerTexto(reserva, [
                          'fecha',
                          'fechaReserva',
                          'horario',
                        ], 'Fecha por confirmar');
                        final String estado = _leerTexto(reserva, [
                          'estado',
                        ], 'Confirmada');

                        return _TarjetaReservaRunica(
                          espacio: espacio,
                          fecha: fecha,
                          estado: estado,
                          onCancelar: () => _viewModel.cancelarReserva(reserva),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TarjetaReservaRunica extends StatelessWidget {
  const _TarjetaReservaRunica({
    required this.espacio,
    required this.fecha,
    required this.estado,
    required this.onCancelar,
  });

  final String espacio;
  final String fecha;
  final String estado;
  final VoidCallback onCancelar;

  @override
  Widget build(BuildContext context) {
    final bool confirmada =
        estado.toLowerCase().contains('confirm') ||
        estado.toLowerCase().contains('activ');
    final Color colorEstado = confirmada ? TemaApp.azul : TemaApp.ambar;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: TemaApp.superficie,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorEstado.withValues(alpha: 0.55),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(color: colorEstado.withValues(alpha: 0.10), blurRadius: 14),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InsigniaRunicaEspacio(
                color: colorEstado,
                esTiwaz: false,
                tamano: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  espacio,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: TemaApp.tinta,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: TemaApp.fondoOscuro,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: colorEstado.withValues(alpha: 0.65),
                  ),
                ),
                child: Text(
                  estado,
                  style: TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: colorEstado,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.schedule,
                size: 16,
                color: TemaApp.textoSecundario,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  fecha,
                  style: const TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: TemaApp.textoSecundario,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onCancelar,
              style: TextButton.styleFrom(foregroundColor: TemaApp.ambar),
              icon: const Icon(Icons.close, size: 16),
              label: const Text(
                'Cancelar reserva',
                style: TextStyle(
                  fontFamily: TemaApp.fuente,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EstadoSinReservas extends StatelessWidget {
  const _EstadoSinReservas({required this.onExplorar});

  final VoidCallback onExplorar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: TemaApp.superficie,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: TemaApp.borde, width: 1.2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const InsigniaRunicaEspacio(
                color: TemaApp.ambar,
                esTiwaz: true,
                tamano: 28,
              ),
              const SizedBox(height: 14),
              const Text(
                'Aún no tienes reservas activas',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: TemaApp.tinta,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Explora los espacios disponibles y sella tu próxima reserva.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: TemaApp.textoSecundario,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 20),
              Material(
                color: TemaApp.fondoOscuro,
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onExplorar,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: TemaApp.ambar.withValues(alpha: 0.75),
                      ),
                    ),
                    child: const Text(
                      'Explorar espacios',
                      style: TextStyle(
                        fontFamily: TemaApp.fuente,
                        color: TemaApp.ambar,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
