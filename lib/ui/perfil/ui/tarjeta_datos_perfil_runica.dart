import 'package:aplicacion_reserva_espacios/config/tema_app.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/campo_texto_runico.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/fila_dato_runica.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/opcion_seleccion_runica.dart';
import 'package:aplicacion_reserva_espacios/ui/core/ui/selector_fecha_runico.dart';
import 'package:flutter/material.dart';

class TarjetaDatosPerfilRunica extends StatefulWidget {
  const TarjetaDatosPerfilRunica({
    super.key,
    required this.editando,
    required this.nombre,
    required this.correo,
    required this.idUsuario,
    required this.fechaNacimiento,
    required this.fechaNacimientoTexto,
    required this.sexo,
    required this.sexoTexto,
    required this.acento,
    this.errorTexto,
    required this.onEditar,
    required this.onCancelar,
    required this.onGuardar,
  });

  final bool editando;
  final String nombre;
  final String correo;
  final String idUsuario;
  final DateTime? fechaNacimiento;
  final String fechaNacimientoTexto;
  final String? sexo;
  final String sexoTexto;
  final Color acento;
  final String? errorTexto;
  final VoidCallback onEditar;
  final VoidCallback onCancelar;
  final void Function({
    required String nombre,
    required String correo,
    required DateTime? fechaNacimiento,
    required String? sexo,
  })
  onGuardar;

  @override
  State<TarjetaDatosPerfilRunica> createState() =>
      _TarjetaDatosPerfilRunicaState();
}

class _TarjetaDatosPerfilRunicaState extends State<TarjetaDatosPerfilRunica> {
  late final TextEditingController _nombreController;
  late final TextEditingController _correoController;
  DateTime? _fechaDraft;
  String? _sexoDraft;

  static const List<(String valor, String etiqueta)> _opcionesSexo = [
    ('masculino', 'Masculino'),
    ('femenino', 'Femenino'),
    ('otros', 'Otros'),
  ];

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.nombre);
    _correoController = TextEditingController(text: widget.correo);
    _fechaDraft = widget.fechaNacimiento;
    _sexoDraft = widget.sexo;
  }

  @override
  void didUpdateWidget(covariant TarjetaDatosPerfilRunica oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.editando && widget.editando) {
      _nombreController.text = widget.nombre;
      _correoController.text = widget.correo;
      _fechaDraft = widget.fechaNacimiento;
      _sexoDraft = widget.sexo;
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFechaNacimiento() async {
    final DateTime hoy = DateTime.now();
    final DateTime inicial =
        _fechaDraft ?? DateTime(hoy.year - 25, hoy.month, hoy.day);

    final DateTime? elegida = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(1920),
      lastDate: hoy,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: TemaApp.ambar,
              onPrimary: TemaApp.fondoOscuro,
              surface: TemaApp.superficie,
              onSurface: TemaApp.tinta,
            ),
          ),
          child: child!,
        );
      },
    );

    if (elegida != null) {
      setState(() => _fechaDraft = elegida);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: TemaApp.superficie,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.editando
              ? TemaApp.ambar.withValues(alpha: 0.75)
              : TemaApp.borde,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'DATOS DE CUENTA',
                style: TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: TemaApp.textoSecundario,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
              if (!widget.editando)
                TextButton.icon(
                  onPressed: widget.onEditar,
                  style: TextButton.styleFrom(foregroundColor: TemaApp.azul),
                  icon: const Icon(Icons.edit, size: 14),
                  label: const Text(
                    'Editar Perfil',
                    style: TextStyle(
                      fontFamily: TemaApp.fuente,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (!widget.editando) ...[
            FilaDatoRunica(
              etiqueta: 'Nombre',
              valor: widget.nombre,
              acento: widget.acento,
            ),
            const Divider(color: TemaApp.borde, height: 20),
            FilaDatoRunica(
              etiqueta: 'Correo',
              valor: widget.correo,
              acento: widget.acento,
            ),
            const Divider(color: TemaApp.borde, height: 20),
            FilaDatoRunica(
              etiqueta: 'Fecha de nacimiento',
              valor: widget.fechaNacimientoTexto,
              acento: widget.acento,
            ),
            const Divider(color: TemaApp.borde, height: 20),
            FilaDatoRunica(
              etiqueta: 'Sexo',
              valor: widget.sexoTexto,
              acento: widget.acento,
            ),
            const Divider(color: TemaApp.borde, height: 20),
            FilaDatoRunica(
              etiqueta: 'Identificador',
              valor: widget.idUsuario,
              acento: widget.acento,
            ),
          ] else ...[
            CampoTextoRunico(
              controller: _nombreController,
              etiqueta: 'Nombre',
              hint: 'Tu nombre',
            ),
            const SizedBox(height: 12),
            CampoTextoRunico(
              controller: _correoController,
              etiqueta: 'Correo',
              hint: 'correo@ejemplo.com',
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            const Text(
              'Fecha de nacimiento',
              style: TextStyle(
                fontFamily: TemaApp.fuente,
                color: TemaApp.textoSecundario,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            SelectorFechaRunico(
              fecha: _fechaDraft,
              onTap: _seleccionarFechaNacimiento,
            ),
            const SizedBox(height: 12),
            const Text(
              'Sexo',
              style: TextStyle(
                fontFamily: TemaApp.fuente,
                color: TemaApp.textoSecundario,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _opcionesSexo.map((opcion) {
                final String valor = opcion.$1;
                return OpcionSeleccionRunica(
                  etiqueta: opcion.$2,
                  seleccionada: _sexoDraft == valor,
                  onPressed: () => setState(() => _sexoDraft = valor),
                );
              }).toList(),
            ),
            if (widget.errorTexto != null) ...[
              const SizedBox(height: 12),
              Text(
                widget.errorTexto!,
                style: const TextStyle(
                  fontFamily: TemaApp.fuente,
                  color: TemaApp.ambar,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: widget.onCancelar,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: TemaApp.textoSecundario,
                      side: const BorderSide(color: TemaApp.borde),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Cancelar',
                      style: TextStyle(
                        fontFamily: TemaApp.fuente,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => widget.onGuardar(
                      nombre: _nombreController.text,
                      correo: _correoController.text,
                      fechaNacimiento: _fechaDraft,
                      sexo: _sexoDraft,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TemaApp.fondoOscuro,
                      foregroundColor: TemaApp.ambar,
                      side: BorderSide(
                        color: TemaApp.ambar.withValues(alpha: 0.85),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Guardar',
                      style: TextStyle(
                        fontFamily: TemaApp.fuente,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
