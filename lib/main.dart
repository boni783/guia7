import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_1/firebase_options.dart';

// 🔌 Inicialización de la instancia de Firestore
final FirebaseFirestore db = FirebaseFirestore.instance;

// 📥 Obtener todos los usuarios registrados en la colección "usuarios"
Future<List<Map<String, dynamic>>> obtenerUsuario() async {
  try {
    final query = await db.collection("usuarios").get();
    return query.docs.map((doc) {
      final data = doc.data();
      return {
        'uid': doc.id,
        'dni': data['dni'] ?? 'sin DNI',
        'nombre': data['nombre'] ?? 'Sin Nombre',
      };
    }).toList();
  } catch (e) {
    print("Error al obtener usuarios: $e");
    return [];
  }
}

// ➕ Agregar un nuevo usuario con DNI y nombre
Future<void> agregarUsuario(String dni, String nombre) async {
  await db.collection("usuarios").add({'dni': dni, 'nombre': nombre});
}

// ✏ Actualizar los datos de un usuario existente por su UID
Future<void> actualizarUsuario(String uid, String dni, String nombre) async {
  await db.collection("usuarios").doc(uid).set({'dni': dni, 'nombre': nombre});
}

// 🗑 Eliminar un usuario por su UID
Future<void> eliminarUsuario(String uid) async {
  await db.collection("usuarios").doc(uid).delete();
}

// 🚀 Punto de entrada de la aplicación
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

// 🧩 Widget principal de la aplicación
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Gestión de Usuarios',
      home: PantallaInicio(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// 🟦 Pantalla de inicio con botón para ingresar al sistema
class PantallaInicio extends StatelessWidget {
  const PantallaInicio({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Inicio")),
      body: Center(
        child: ElevatedButton(
          child: const Text("Ingresar"),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PantallaRegistro()),
            );
          },
        ),
      ),
    );
  }
}

// 🟨 Pantalla para registrar un nuevo usuario
class PantallaRegistro extends StatefulWidget {
  const PantallaRegistro({super.key});
  @override
  State<PantallaRegistro> createState() => _PantallaRegistroState();
}

class _PantallaRegistroState extends State<PantallaRegistro> {
  final TextEditingController dniCtrl = TextEditingController();
  final TextEditingController nombreCtrl = TextEditingController();

  // Función para guardar el usuario en Firestore
  void guardar() async {
    final dni = dniCtrl.text.trim();
    final nombre = nombreCtrl.text.trim();
    if (dni.isNotEmpty && nombre.isNotEmpty) {
      await agregarUsuario(dni, nombre);
      dniCtrl.clear();
      nombreCtrl.clear();
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PantallaLista()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Registro de Usuario")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: dniCtrl,
              decoration: const InputDecoration(labelText: "DNI"),
            ),
            TextField(
              controller: nombreCtrl,
              decoration: const InputDecoration(labelText: "Nombre"),
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: guardar, child: const Text("Guardar")),
          ],
        ),
      ),
    );
  }
}

// 🟩 Pantalla que muestra la lista de usuarios registrados
class PantallaLista extends StatefulWidget {
  const PantallaLista({super.key});
  @override
  State<PantallaLista> createState() => _PantallaListaState();
}

class _PantallaListaState extends State<PantallaLista> {
  late Future<List<Map<String, dynamic>>> listaUsuarios;

  @override
  void initState() {
    super.initState();
    listaUsuarios = obtenerUsuario(); // Carga inicial de usuarios
  }

  // Refresca la lista de usuarios
  void refrescar() {
    setState(() {
      listaUsuarios = obtenerUsuario();
    });
  }

  // 🆕 Diálogo para agregar un nuevo usuario
  void mostrarDialogoAgregar() {
    final dniCtrl = TextEditingController();
    final nombreCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Agregar Usuario"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: dniCtrl,
              decoration: const InputDecoration(labelText: "DNI"),
            ),
            TextField(
              controller: nombreCtrl,
              decoration: const InputDecoration(labelText: "Nombre"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () async {
              final dni = dniCtrl.text.trim();
              final nombre = nombreCtrl.text.trim();
              if (dni.isNotEmpty && nombre.isNotEmpty) {
                await agregarUsuario(dni, nombre);
                Navigator.pop(context);
                refrescar();
              }
            },
            child: const Text("Guardar"),
          ),
        ],
      ),
    );
  }

  // ✏ Diálogo para editar un usuario existente
  void mostrarDialogoEditar(Map<String, dynamic> usuario) {
    final dniCtrl = TextEditingController(text: usuario['dni']);
    final nombreCtrl = TextEditingController(text: usuario['nombre']);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Editar Usuario"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: dniCtrl,
              decoration: const InputDecoration(labelText: "DNI"),
            ),
            TextField(
              controller: nombreCtrl,
              decoration: const InputDecoration(labelText: "Nombre"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () async {
              await actualizarUsuario(
                usuario['uid'],
                dniCtrl.text,
                nombreCtrl.text,
              );
              Navigator.pop(context);
              refrescar();
            },
            child: const Text("Guardar"),
          ),
        ],
      ),
    );
  }

  // 🗑 Diálogo para confirmar la eliminación de un usuario
  void mostrarDialogoEliminar(String uid) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Confirmar eliminación"),
        content: const Text("¿Estás seguro de eliminar este usuario?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () async {
              await eliminarUsuario(uid);
              Navigator.pop(context);
              refrescar();
            },
            child: const Text("Eliminar"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Lista de Usuarios")),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: listaUsuarios,
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final usuarios = snapshot.data!;
          return ListView.builder(
            itemCount: usuarios.length,
            itemBuilder: (context, index) {
              final usuario = usuarios[index];
              return ListTile(
                title: Text(usuario['nombre']),
                subtitle: Text("DNI: ${usuario['dni']}"),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.purple),
                      onPressed: () => mostrarDialogoEditar(usuario),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => mostrarDialogoEliminar(usuario['uid']),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: mostrarDialogoAgregar,
        icon: const Icon(Icons.add),
        label: const Text("Nuevo"),
      ),
    );
  }
}
