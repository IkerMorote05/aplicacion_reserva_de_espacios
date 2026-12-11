import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/routing/rutas_app.dart';
import 'package:aplicacion_reserva_espacios/ui/acceso/view_models/home_viewmodel.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/avatar_usuario_runico.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/decoracion_runica_espacio.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/espacio_targeta.dart';
import 'package:aplicacion_reserva_espacios/ui/espacios/ui/espacios_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class Homepantalla extends StatefulWidget {
  const Homepantalla({super.key});

  @override
  State<Homepantalla> createState() => _HomePantallaState();
}

class _HomePantallaState extends State<Homepantalla> {
  late final TextEditingController _buscadorController;
  late final HomeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _buscadorController = TextEditingController();
    _viewModel = HomeViewModel()..addListener(_onViewModelChanged);
  }

  void _onViewModelChanged() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    _viewModel.dispose();
    _buscadorController.dispose();
    super.dispose();
  }

  void _irATodosLosEspacios() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const EspaciosScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final espacios = _viewModel.espaciosFiltrados;
    return Scaffold(
      backgroundColor: TemaApp.fondoOscuro,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [TemaApp.fondoSuperior, TemaApp.fondoOscuro],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final bool escritorio = constraints.maxWidth >= 720;
              final bool dosColumnas = constraints.maxWidth >= 820;
              final double paddingH = escritorio ? 28 : 16;

              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(paddingH, 16, paddingH, 12),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Cabecera superior: Encuentro + emblema de usuario
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  InsigniaRunicaEspacio(
                                    color: TemaApp.azul,
                                    esTiwaz: false,
                                    tamano: 24,
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    'Encuentro',
                                    style: TextStyle(
                                      fontFamily: TemaApp.fuente,
                                      color: TemaApp.tinta,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: TemaApp.superficie,
                                  border: Border.all(
                                    color: TemaApp.azul.withValues(alpha: 0.75),
                                    width: 1.4,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: TemaApp.azul.withValues(
                                        alpha: 0.20,
                                      ),
                                      blurRadius: 12,
                                    ),
                                  ],
                                ),
                                child: const AvatarUsuarioRunico(),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          // Titular principal reutilizando el estilo rúnico del tema
                          Text(
                            'Tu próximo espacio, más cerca.',
                            style: TemaApp.tituloSeccionRunico.copyWith(
                              fontSize: escritorio ? 30 : 25,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Buscador con marco y acento del tema
                          Container(
                            decoration: BoxDecoration(
                              color: TemaApp.superficie,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: TemaApp.borde,
                                width: 1.3,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: TemaApp.azul.withValues(alpha: 0.08),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                const InsigniaRunicaEspacio(
                                  color: TemaApp.azul,
                                  esTiwaz: false,
                                  tamano: 20,
                                ),
                                const SizedBox(width: 10),
                                const Icon(
                                  Icons.search,
                                  color: TemaApp.textoSecundario,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: _buscadorController,
                                    onChanged: _viewModel.actualizarConsulta,
                                    cursorColor: TemaApp.azul,
                                    style: const TextStyle(
                                      fontFamily: TemaApp.fuente,
                                      color: TemaApp.tinta,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      hintText: 'Busca en València',
                                      hintStyle: TextStyle(
                                        color: TemaApp.textoSecundario,
                                      ),
                                    ),
                                  ),
                                ),
                                if (_viewModel.consulta.isNotEmpty)
                                  IconButton(
                                    onPressed: () {
                                      _buscadorController.clear();
                                      _viewModel.actualizarConsulta('');
                                    },
                                    icon: const Icon(
                                      Icons.close,
                                      color: TemaApp.textoSecundario,
                                      size: 18,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Filtros de categoría (Reuniones, Talleres, Celebraciones)
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final cat in HomeViewModel.categorias) ...[
                                  _ChipCategoriaTema(
                                    etiqueta: cat,
                                    seleccionado:
                                        _viewModel.categoriaSeleccionada == cat,
                                    onTap: () =>
                                        _viewModel.seleccionarCategoria(cat),
                                  ),
                                  const SizedBox(width: 10),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),

                          // Sección "Cerca de ti" + "Ver todos ->"
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Cerca de ti',
                                style: TextStyle(
                                  fontFamily: TemaApp.fuente,
                                  color: TemaApp.tinta,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              InkWell(
                                onTap: () => context.go(RutasApp.espacios),
                                borderRadius: BorderRadius.circular(8),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 4,
                                  ),
                                  child: Text(
                                    'Ver todos ->',
                                    style: TextStyle(
                                      fontFamily: TemaApp.fuente,
                                      color: TemaApp.azul,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      shadows: [
                                        Shadow(
                                          color: TemaApp.azul.withValues(
                                            alpha: 0.35,
                                          ),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (espacios.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'No se encontraron espacios para "${_viewModel.consulta}".',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: TemaApp.textoSecundario,
                            ),
                          ),
                        ),
                      ),
                    )
                  else if (!dosColumnas)
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(paddingH, 4, paddingH, 24),
                      sliver: SliverList.separated(
                        itemCount: espacios.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          return EspacioTargeta(id: espacios[index].id);
                        },
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(paddingH, 4, paddingH, 28),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              mainAxisExtent: 380,
                            ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          return EspacioTargeta(id: espacios[index].id);
                        }, childCount: espacios.length),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ChipCategoriaTema extends StatelessWidget {
  const _ChipCategoriaTema({
    required this.etiqueta,
    required this.seleccionado,
    required this.onTap,
  });

  final String etiqueta;
  final bool seleccionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: seleccionado
          ? TemaApp.azul.withValues(alpha: 0.18)
          : TemaApp.superficie,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: TemaApp.azul.withValues(alpha: 0.2),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: seleccionado ? TemaApp.azul : TemaApp.borde,
              width: seleccionado ? 1.5 : 1.2,
            ),
            boxShadow: seleccionado
                ? [
                    BoxShadow(
                      color: TemaApp.azul.withValues(alpha: 0.22),
                      blurRadius: 12,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              InsigniaRunicaEspacio(
                color: seleccionado ? TemaApp.ambar : TemaApp.azul,
                esTiwaz: seleccionado,
                tamano: 16,
              ),
              const SizedBox(width: 8),
              Text(
                etiqueta,
                style: TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: seleccionado ? TemaApp.tinta : TemaApp.textoSecundario,
                  fontSize: 13.5,
                  fontWeight: seleccionado ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
