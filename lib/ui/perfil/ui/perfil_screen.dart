import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/routing/rutas_app.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/decoracion_runica_espacio.dart';
import 'package:aplicacion_reserva_espacios/ui/perfil/ui/tarjeta_datos_perfil_runica.dart';
import 'package:aplicacion_reserva_espacios/ui/perfil/view_models/perfil_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  late final PerfilViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = PerfilViewModel();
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
        final Color acento = _viewModel.estaLogueado
            ? TemaApp.azul
            : TemaApp.ambar;

        return Scaffold(
          backgroundColor: TemaApp.fondoOscuro,
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _CabeceraPerfil(
                        iniciales: _viewModel.iniciales,
                        nombre: _viewModel.nombre,
                        estado: _viewModel.estaLogueado
                            ? 'Cuenta activa'
                            : 'Modo invitado',
                        acento: acento,
                      ),
                      const SizedBox(height: 24),
                      TarjetaDatosPerfilRunica(
                        editando: _viewModel.editando,
                        nombre: _viewModel.nombre,
                        correo: _viewModel.correo,
                        idUsuario: _viewModel.idUsuario,
                        fechaNacimiento: _viewModel.fechaNacimiento,
                        fechaNacimientoTexto:
                            _viewModel.fechaNacimientoFormateada,
                        sexo: _viewModel.sexo,
                        sexoTexto: _viewModel.sexoFormateado,
                        acento: acento,
                        errorTexto: _viewModel.errorEdicion,
                        onEditar: _viewModel.iniciarEdicion,
                        onCancelar: _viewModel.cancelarEdicion,
                        onGuardar:
                            ({
                              required String nombre,
                              required String correo,
                              required DateTime? fechaNacimiento,
                              required String? sexo,
                            }) {
                              final bool ok = _viewModel.guardarPerfil(
                                nombre: nombre,
                                correo: correo,
                                fechaNacimiento: fechaNacimiento,
                                sexo: sexo,
                              );
                              if (ok && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Perfil actualizado.'),
                                  ),
                                );
                              }
                            },
                      ),
                      const SizedBox(height: 16),
                      _TarjetaAccesosRapidos(
                        onIrReservas: () => context.go(RutasApp.reservas),
                        onIrEspacios: () => context.go(RutasApp.espacios),
                      ),
                      const SizedBox(height: 28),
                      _BotonCerrarSesion(onPressed: _viewModel.cerrarSesion),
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

class _CabeceraPerfil extends StatelessWidget {
  const _CabeceraPerfil({
    required this.iniciales,
    required this.nombre,
    required this.estado,
    required this.acento,
  });

  final String iniciales;
  final String nombre;
  final String estado;
  final Color acento;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: TemaApp.superficie,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: acento.withValues(alpha: 0.55), width: 1.2),
        boxShadow: [
          BoxShadow(color: acento.withValues(alpha: 0.12), blurRadius: 16),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: TemaApp.fondoOscuro,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: acento.withValues(alpha: 0.8),
                width: 1.4,
              ),
            ),
            child: Text(
              iniciales,
              style: TextStyle(
                fontFamily: TemaApp.fuente,
                color: acento,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: TemaApp.fuente,
                    color: TemaApp.tinta,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    InsigniaRunicaEspacio(
                      color: acento,
                      esTiwaz: true,
                      tamano: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      estado,
                      style: TextStyle(
                        fontFamily: TemaApp.fuente,
                        color: acento,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaAccesosRapidos extends StatelessWidget {
  const _TarjetaAccesosRapidos({
    required this.onIrReservas,
    required this.onIrEspacios,
  });

  final VoidCallback onIrReservas;
  final VoidCallback onIrEspacios;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: TemaApp.superficie,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TemaApp.borde, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ACCESOS RÁPIDOS',
            style: TextStyle(
              fontFamily: TemaApp.fuente,
              color: TemaApp.textoSecundario,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const InsigniaRunicaEspacio(
              color: TemaApp.ambar,
              esTiwaz: false,
              tamano: 18,
            ),
            title: const Text(
              'Mis reservas',
              style: TextStyle(
                fontFamily: TemaApp.fuente,
                color: TemaApp.tinta,
                fontWeight: FontWeight.w600,
              ),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              color: TemaApp.textoSecundario,
            ),
            onTap: onIrReservas,
          ),
          const Divider(color: TemaApp.borde, height: 4),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const InsigniaRunicaEspacio(
              color: TemaApp.azul,
              esTiwaz: true,
              tamano: 18,
            ),
            title: const Text(
              'Explorar espacios',
              style: TextStyle(
                fontFamily: TemaApp.fuente,
                color: TemaApp.tinta,
                fontWeight: FontWeight.w600,
              ),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              color: TemaApp.textoSecundario,
            ),
            onTap: onIrEspacios,
          ),
        ],
      ),
    );
  }
}

class _BotonCerrarSesion extends StatelessWidget {
  const _BotonCerrarSesion({required this.onPressed});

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
                color: TemaApp.ambar.withValues(alpha: 0.75),
                width: 1.3,
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.logout, color: TemaApp.ambar, size: 18),
                SizedBox(width: 10),
                Text(
                  'Cerrar sesión',
                  style: TextStyle(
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
