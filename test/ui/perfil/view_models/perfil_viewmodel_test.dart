import 'package:aplicacion_reserva_espacios/data/services/sesion_controller.dart';
import 'package:aplicacion_reserva_espacios/domain/models/usuario.dart';
import 'package:aplicacion_reserva_espacios/ui/perfil/view_models/perfil_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SesionController sesion;
  late PerfilViewModel viewModel;

  setUp(() {
    sesion = SesionController()
      ..iniciarSesion(
        const Usuario(
          id: 'usuario-1',
          nombre: 'Nombre anterior',
          correo: 'anterior@example.com',
          contrasena: 'clave',
          sexo: 'femenino',
        ),
      );
    viewModel = PerfilViewModel(sesion: sesion);
  });

  tearDown(() {
    viewModel.dispose();
    sesion.dispose();
  });

  test('guardarPerfil actualiza los datos conservando id y contraseña', () {
    final DateTime nacimiento = DateTime(2000, 5, 12);

    viewModel.iniciarEdicion();
    final bool guardado = viewModel.guardarPerfil(
      nombre: '  Dana Soler  ',
      correo: ' dana@example.com ',
      fechaNacimiento: nacimiento,
      sexo: 'masculino',
    );

    expect(guardado, isTrue);
    expect(viewModel.editando, isFalse);
    expect(viewModel.usuario?.nombre, 'Dana Soler');
    expect(viewModel.usuario?.correo, 'dana@example.com');
    expect(viewModel.usuario?.sexo, 'masculino');
    expect(viewModel.usuario?.fnac, nacimiento);
    expect(viewModel.usuario?.id, 'usuario-1');
    expect(viewModel.usuario?.contrasena, 'clave');
  });

  test('rechaza datos inválidos sin modificar el usuario', () {
    viewModel.iniciarEdicion();

    final bool guardado = viewModel.guardarPerfil(
      nombre: ' ',
      correo: 'nuevo@example.com',
    );

    expect(guardado, isFalse);
    expect(viewModel.editando, isTrue);
    expect(viewModel.errorEdicion, 'El nombre no puede estar vacío.');
    expect(viewModel.usuario?.nombre, 'Nombre anterior');
    expect(viewModel.usuario?.correo, 'anterior@example.com');
  });

  test('formatea el sexo con el icono correspondiente', () {
    expect(viewModel.sexoFormateado, '👩 Femenino');

    sesion.actualizarUsuario(
      const Usuario(
        id: 'usuario-1',
        nombre: 'Nombre anterior',
        correo: 'anterior@example.com',
        contrasena: 'clave',
        sexo: 'otros',
      ),
    );
    expect(viewModel.sexoFormateado, '⚧️ Otros');
  });
}
