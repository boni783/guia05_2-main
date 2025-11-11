// Definición de la clase Libro
class Libro {
  // Atributo opcional que representa el identificador único del libro.
  int? id;

  // Atributo obligatorio que almacena el título del libro.
  String tituloLibro;

  // Constructor de la clase Libro.
  // Permite crear una instancia con un título obligatorio y un ID opcional.
  Libro({this.id, required this.tituloLibro});

  // Método que convierte el objeto Libro en un mapa clave-valor.
  // Es útil para guardar el objeto en una base de datos o enviarlo como JSON.
  Map<String, dynamic> toMap() {
    return {
      'id': id,                 // Clave que representa el ID del libro.
      'tituloLibro': tituloLibro, // Clave que representa el título del libro.
    };
  }
}
