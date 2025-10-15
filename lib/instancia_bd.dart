import 'package:cloud_firestore/cloud_firestore.dart';

// 🔌 Instancia global de Firestore para acceder a la base de datos
final FirebaseFirestore db = FirebaseFirestore.instance;

/// 📥 Obtener todos los usuarios registrados en la colección "usuarios"
/// Cada usuario se representa como un mapa con: uid, dni y nombre
Future<List<Map<String, dynamic>>> obtenerUsuario() async {
  try {
    // Consulta todos los documentos de la colección
    final query = await db.collection("usuarios").get();

    // Mapea cada documento a un mapa con campos validados
    return query.docs.map((doc) {
      final data = doc.data();
      return {
        'uid': doc.id, // ID único del documento
        'dni': data['dni'] ?? 'sin DNI', // Valor por defecto si falta
        'nombre': data['nombre'] ?? 'Sin Nombre',
      };
    }).toList();
  } catch (e) {
    // Manejo de errores: imprime el mensaje y retorna lista vacía
    print("Error al obtener usuarios: $e");
    return [];
  }
}

/// ➕ Agregar un nuevo usuario con campos dni y nombre
/// Crea un nuevo documento en la colección "usuarios"
Future<void> agregarUsuario(String dni, String nombre) async {
  try {
    await db.collection("usuarios").add({'dni': dni, 'nombre': nombre});
    print('Usuario agregado correctamente');
  } catch (e) {
    // Manejo de errores al agregar
    print('Error al agregar usuario: $e');
  }
}

/// ✏ Actualizar los datos de un usuario existente por su UID
/// Reemplaza el contenido del documento con los nuevos valores
Future<void> actualizarUsuario(String uid, String dni, String nombre) async {
  try {
    await db.collection("usuarios").doc(uid).set({
      'dni': dni,
      'nombre': nombre,
    });
    print('Usuario actualizado correctamente');
  } catch (e) {
    // Manejo de errores al actualizar
    print('Error al actualizar usuario: $e');
  }
}

/// 🗑 Eliminar un usuario de la colección por su UID
/// Borra el documento correspondiente en Firestore
Future<void> eliminarUsuario(String uid) async {
  try {
    await db.collection("usuarios").doc(uid).delete();
    print('Usuario eliminado correctamente');
  } catch (e) {
    // Manejo de errores al eliminar
    print('Error eliminando usuario: $e');
  }
}
