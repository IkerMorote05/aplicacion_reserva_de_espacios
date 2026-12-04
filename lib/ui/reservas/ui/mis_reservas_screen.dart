import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/routing/rutas_app.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/avatar_usuario_runico.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/decoracion_runica_espacio.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/reserva_usuario_card.dart';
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final reservas = _viewModel.reservasUsuario;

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
                        final reserva = reservas[index];

                        return ReservaUsuarioCard(
                          reserva: reserva,
                          espacioNombre: _viewModel.nombreEspacio(
                            reserva.espacioId,
                          ),
                          onModificar: () => context.go(
                            RutasApp.rutaNuevaReserva(
                              espacioId: reserva.espacioId,
                              reservaId: reserva.id,
                            ),
                          ),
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
