// Importa los paquetes necesarios para la interfaz y la base de datos.
import 'package:flutter/material.dart';
import 'package:guia05_unid2_act1_2/database_helper.dart';
import 'libros.dart';

// Función principal que inicia la aplicación.
void main() {
    runApp(const MyApp()); // Ejecuta la app con el widget raíz MyApp.
}

// Widget principal de la aplicación.
class MyApp extends StatelessWidget {
    const MyApp({super.key});

    @override
    Widget build(BuildContext context) {
        return MaterialApp(
            title: 'Flutter Demo', // Título de la app.
            theme: ThemeData(
                // Define el esquema de colores usando un tono púrpura.
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
                useMaterial3: true, // Activa el diseño Material 3.
            ),
            home: const MyHomePage(), // Establece la pantalla inicial.
        );
    }
}

// Widget de la pantalla principal, que permite interacción con la base de datos.
class MyHomePage extends StatefulWidget {
    const MyHomePage({super.key});

    @override
    State<MyHomePage> createState() => _MyHomePageState();
}

// Estado asociado a la pantalla principal.
class _MyHomePageState extends State<MyHomePage> {
    final DatabaseHelper _dbHelper = DatabaseHelper(); // Instancia del gestor de base de datos.
    final TextEditingController _editTituloLibro = TextEditingController(); // Controlador para el campo de texto.
    List<Libro> _items = []; // Lista de libros obtenidos de la base de datos.

    @override
    void initState() {
        super.initState();
        _cargarListaLibros(); // Carga los libros al iniciar la pantalla.
    }

    // Método para obtener los libros desde la base de datos.
    Future<void> _cargarListaLibros() async {
        final items = await _dbHelper.getItems();
        setState(() {
            _items = items; // Actualiza la lista de libros en la interfaz.
        });
    }

    // Método para agregar un nuevo libro a la base de datos.
    void _agregarNuevoLibro(String tituloLibro) async {
        final nuevoLibro = Libro(tituloLibro: tituloLibro); // Crea una instancia de Libro.
        await _dbHelper.insertLibro(nuevoLibro); // Inserta el libro en la base de datos.
        print("SE AGREGO EL NUEVO LIBRO");
        _cargarListaLibros(); // Recarga la lista para mostrar el nuevo libro.
    }

    // Muestra una ventana emergente para ingresar el título de un nuevo libro.
    void _mostrarVentanaAgregar() {
  _editTituloLibro.clear(); // Limpia el campo antes de mostrar el diálogo

  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder( // Permite actualizar el estado dentro del diálogo
        builder: (context, setState) {
          return AlertDialog(
            title: const Text("Agregar Título"),
            content: TextField(
              controller: _editTituloLibro,
              decoration: const InputDecoration(hintText: "Ingrese el título"),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  if (_editTituloLibro.text.isNotEmpty) {
                    _agregarNuevoLibro(_editTituloLibro.text.trim());
                    _editTituloLibro.clear(); // Limpia el campo para el siguiente libro
                    setState(() {}); // Actualiza el diálogo para mostrar el campo vacío
                  }
                },
                child: const Text("Agregar otro"),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Cierra el diálogo
                },
                child: const Text("Terminar"),
              ),
            ],
          );
        },
      );
    },
  );
}
    
    // Elimina un libro de la base de datos según su ID.
    void _eliminarLibro(int id) async {
        await _dbHelper.eliminar('libros', where: 'id = ?', whereArgs: [id]);
        _cargarListaLibros(); // Recarga la lista después de eliminar.
    }

    // Muestra una ventana de confirmación antes de eliminar un libro.
    void _mostrarMensajeModificar(int id) {
        showDialog(
            context: context,
            builder: (context) {
                return AlertDialog(
                    title: const Text("Confirmar eliminación"),
                    content: const Text("¿Estás seguro de que quieres eliminar este libro?"),
                    actions: [
                        TextButton(
                            onPressed: () {
                                Navigator.of(context).pop(); // Cancela la acción.
                            },
                            child: const Text("Cancelar"),
                        ),
                        TextButton(
                            onPressed: () {
                                _eliminarLibro(id); // Elimina el libro.
                                Navigator.of(context).pop(); // Cierra la ventana.
                            },
                            child: const Text("Eliminar"),
                        ),
                    ],
                );
            },
        );
    }

    // Actualiza el título de un libro en la base de datos.
    void _actualizarLibro(int id, String nuevoTitulo) async {
        await _dbHelper.actualizar(
            'libros',
            {'tituloLibro': nuevoTitulo},
            where: 'id = ?',
            whereArgs: [id],
        );
        _cargarListaLibros(); // Recarga la lista para reflejar el cambio.
    }

    // Muestra una ventana para editar el título de un libro existente.
    void _ventanaEditar(int id, String tituloActual) {
        TextEditingController tituloController = TextEditingController(text: tituloActual);
        showDialog(
            context: context,
            builder: (context) {
                return AlertDialog(
                    title: const Text("Modificar Titulo del Libro"),
                    content: TextField(
                        controller: tituloController,
                        decoration: const InputDecoration(
                            hintText: "Escribe el nuevo titulo",
                        ),
                    ),
                    actions: [
                        TextButton(
                            onPressed: () {
                                Navigator.of(context).pop(); // Cancela la edición.
                            },
                            child: const Text("Cancelar"),
                        ),
                        TextButton(
                            onPressed: () {
                                if (tituloController.text.isNotEmpty) {
                                    _actualizarLibro(id, tituloController.text.toString());
                                    Navigator.of(context).pop(); // Guarda y cierra.
                                }
                            },
                            child: const Text("Guardar"),
                        ),
                    ],
                );
            },
        );
    }
    // Construye la interfaz principal de la pantalla.
    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(
                title: const Text("Sqflite Flutter"), // Título de la barra superior.
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            ),
            body: ListView.separated(
                itemCount: _items.length, // Número de libros en la lista.
                separatorBuilder: (context, index) => const Divider(), // Separador visual.
                itemBuilder: (context, index) {
                    final libro = _items[index]; // Obtiene el libro actual.
                    return ListTile(
                        title: Text(libro.tituloLibro), // Muestra el título.
                        subtitle: Text('ID: ${libro.id}'), // Muestra el ID.
                        trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                                _mostrarMensajeModificar(int.parse(libro.id.toString())); // Eliminar.
                            },
                        ),
                        onTap: () {
                            _ventanaEditar(int.parse(libro.id.toString()), libro.tituloLibro); // Editar.
                        },
                    );
                },
            ),
            floatingActionButton: FloatingActionButton(
                onPressed: _mostrarVentanaAgregar, // Agrega un nuevo libro.
                child: const Icon(Icons.add),
            ),
        );
    }
}
