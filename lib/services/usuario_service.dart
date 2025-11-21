import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/usuario.dart';

class UsuarioService {
  static const String baseUrl = 'http://barberiaapi.somee.com/api/Usuarios';

  Future<List<Usuario>> obtenerUsuarios() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((json) => Usuario.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar usuarios: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<Usuario> obtenerUsuarioPorId(int id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/$id'));
      
      if (response.statusCode == 200) {
        return Usuario.fromJson(json.decode(response.body));
      } else {
        throw Exception('Error al cargar usuario: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<Usuario> crearUsuario(Usuario usuario) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(usuario.toJson()),
      );
      
      if (response.statusCode == 201 || response.statusCode == 200) {
        return Usuario.fromJson(json.decode(response.body));
      } else {
        throw Exception('Error al crear usuario: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<Usuario> actualizarUsuario(Usuario usuario) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/${usuario.id}'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(usuario.toJson()),
      );
      
      if (response.statusCode == 200 || response.statusCode == 204) {
        return usuario;
      } else {
        throw Exception('Error al actualizar usuario: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  Future<void> eliminarUsuario(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/$id'),
        headers: {
          'Content-Type': 'application/json',
        },
      );
      
      if (response.statusCode == 200 || response.statusCode == 204) {
        return; 
      } else if (response.statusCode == 500) {
        throw Exception('No se puede eliminar el usuario. Puede tener relaciones con otras entidades (devoluciones, entregas, etc.). Código: 500');
      } else if (response.statusCode == 404) {
        throw Exception('Usuario no encontrado');
      } else if (response.statusCode == 403 || response.statusCode == 401) {
        throw Exception('No tienes permisos para eliminar este usuario');
      } else {
        final errorBody = response.body.isNotEmpty 
            ? response.body 
            : 'Error desconocido';
        throw Exception('Error al eliminar usuario (${response.statusCode}): $errorBody');
      }
    } catch (e) {
      if (e.toString().contains('No se puede eliminar') || 
          e.toString().contains('no encontrado') ||
          e.toString().contains('permisos')) {
        rethrow;
      }
      throw Exception('Error de conexión con el servidor. Verifica tu conexión a internet.');
    }
  }
}

