import 'package:flutter/material.dart';
import '../models/usuario.dart';
import '../services/usuario_service.dart';

class UsuarioFormScreen extends StatefulWidget {
  final Usuario? usuario;

  const UsuarioFormScreen({super.key, this.usuario});

  @override
  State<UsuarioFormScreen> createState() => _UsuarioFormScreenState();
}

class _UsuarioFormScreenState extends State<UsuarioFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final UsuarioService _usuarioService = UsuarioService();
  bool _isLoading = false;

  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _contrasenaController = TextEditingController();
  final TextEditingController _rolIdController = TextEditingController();
  bool _estado = true;

  @override
  void initState() {
    super.initState();
    if (widget.usuario != null) {
      _correoController.text = widget.usuario!.correo;
      _contrasenaController.text = widget.usuario!.contrasena;
      _rolIdController.text = widget.usuario!.rolId.toString();
      _estado = widget.usuario!.estado;
    }
  }

  @override
  void dispose() {
    _correoController.dispose();
    _contrasenaController.dispose();
    _rolIdController.dispose();
    super.dispose();
  }

  void limpiarCampos() {
    _correoController.clear();
    _contrasenaController.clear();
    _rolIdController.clear();
    setState(() {
      _estado = true;
    });
  }

  Future<void> _guardarUsuario() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final rolId = int.tryParse(_rolIdController.text) ?? 1;

        final usuario = Usuario(
          id: widget.usuario?.id,
          correo: _correoController.text.trim(),
          contrasena: _contrasenaController.text,
          rolId: rolId,
          estado: _estado,
        );

        if (widget.usuario == null) {
          // Crear nuevo usuario
          await _usuarioService.crearUsuario(usuario);
          _mostrarMensaje('Usuario creado correctamente', Colors.green);
        } else {
          // Actualizar usuario existente
          await _usuarioService.actualizarUsuario(usuario);
          _mostrarMensaje('Usuario actualizado correctamente', Colors.green);
        }

        Navigator.pop(context, true);
      } catch (e) {
        _mostrarMensaje('Error: $e', Colors.red);
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _mostrarMensaje(String mensaje, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            Icon(
              color == Colors.green ? Icons.check_circle : Icons.error,
              color: Colors.white,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                mensaje,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 2000),
        width: 300,
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(3.0),
        ),
        backgroundColor: color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: Text(
          widget.usuario == null ? 'Crear Usuario' : 'Editar Usuario',
          style: const TextStyle(color: Color(0xFFD2B48C)),
        ),
        backgroundColor: const Color(0xFF2C2C2C),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.only(top: 40, left: 30, right: 30),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  margin: const EdgeInsets.only(top: 20),
                  child: Text(
                    widget.usuario == null
                        ? 'Nuevo Usuario'
                        : 'Editar Usuario',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 30,
                      color: Color(0xFFD2B48C),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    widget.usuario == null
                        ? 'Completa los datos del nuevo usuario'
                        : 'Modifica los datos del usuario',
                    style: const TextStyle(color: Color(0xFFB0B0B0)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 30),
                  child: TextFormField(
                    controller: _correoController,
                    decoration: InputDecoration(
                      hintText: 'Correo electrónico',
                      hintStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFB0B0B0),
                      ),
                      fillColor: const Color(0xFF2C2C2C),
                      border: InputBorder.none,
                      filled: true,
                    ),
                    style: const TextStyle(color: Colors.white),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'El correo es necesario';
                      }
                      if (!value.contains('@')) {
                        return 'Correo inválido: debe contener @';
                      }
                      return null;
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: TextFormField(
                    controller: _contrasenaController,
                    obscureText: true,
                    decoration: InputDecoration(
                      hintText: 'Contraseña',
                      hintStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFB0B0B0),
                      ),
                      fillColor: const Color(0xFF2C2C2C),
                      border: InputBorder.none,
                      filled: true,
                    ),
                    style: const TextStyle(color: Colors.white),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'La contraseña es necesaria';
                      }
                      if (value.length < 6) {
                        return 'La contraseña debe tener al menos 6 caracteres';
                      }
                      return null;
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: TextFormField(
                    controller: _rolIdController,
                    decoration: InputDecoration(
                      hintText: 'Rol ID (1=Admin, 2=Barbero, 3=Cajero)',
                      hintStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFB0B0B0),
                      ),
                      fillColor: const Color(0xFF2C2C2C),
                      border: InputBorder.none,
                      filled: true,
                    ),
                    style: const TextStyle(color: Colors.white),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'El Rol ID es necesario';
                      }
                      final rolId = int.tryParse(value);
                      if (rolId == null || rolId < 1 || rolId > 3) {
                        return 'El Rol ID debe ser 1, 2 o 3';
                      }
                      return null;
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: Row(
                    children: <Widget>[
                      Checkbox(
                        value: _estado,
                        activeColor: const Color(0xFFD2B48C),
                        onChanged: (bool? value) {
                          setState(() {
                            _estado = value ?? true;
                          });
                        },
                      ),
                      const Text(
                        'Usuario activo',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _guardarUsuario,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD2B48C),
                      foregroundColor: Colors.black,
                      disabledBackgroundColor: Colors.grey,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.black,
                            ),
                          )
                        : Text(
                            widget.usuario == null
                                ? 'Crear Usuario'
                                : 'Actualizar Usuario',
                          ),
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: ElevatedButton(
                    onPressed: limpiarCampos,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB0B0B0),
                      foregroundColor: Colors.black,
                    ),
                    child: const Text('Limpiar formulario'),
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

