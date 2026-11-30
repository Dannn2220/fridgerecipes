import 'package:flutter/material.dart';
import 'package:fridgerecipes/database/database_helper.dart';
import 'package:fridgerecipes/detalle_receta.dart';

class Favoritos extends StatefulWidget {
  const Favoritos({super.key});

  @override
  State<Favoritos> createState() => _FavoritosState();
}

class _FavoritosState extends State<Favoritos> {
  List<Map<String, dynamic>> _favoritos = [];
  bool _cargando = true;

  static const Color verde = Color(0xFF2E7D32);
  static const Color verdeClaro = Color.fromARGB(255, 84, 155, 88);
  static const Color fondo = Color(0xFFF5FAF4);
  final Color texto = const Color(0xFF20352A);

  @override
  void initState() {
    super.initState();
    _cargarFavoritos();
  }

  // Consultar las recetas guardadas.
  Future<void> _cargarFavoritos() async {
    final resultado = await DatabaseHelper.instance.obtenerFavoritos();

    if (!mounted) return;

    setState(() {
      _favoritos = resultado;
      _cargando = false;
    });
  }

 // Mostrar confirmación antes de eliminar.
  Future<void> _confirmarEliminacion(int recetaId) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: verdeClaro.withOpacity(0.4),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.delete_outline,
                  color: verde,
                  size: 35,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                '¿Seguro que quieres eliminar este elemento?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: texto,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.spaceEvenly,
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              style: OutlinedButton.styleFrom(
                foregroundColor: verde,
                side: BorderSide(color: verde),
              ),
              child: const Text('No'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: verde,
                foregroundColor: Colors.white,
              ),
              child: const Text('Sí'),
            ),
          ],
        );
      },
    );

    if (confirmar == true) {
      await _eliminarFavorito(recetaId);
    }
  }

  // Eliminar una receta.
  Future<void> _eliminarFavorito(int recetaId) async {
    await DatabaseHelper.instance.eliminarFavorito(recetaId);
    await _cargarFavoritos();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Receta eliminada de favoritos'),
      ),
    );
  }

  void _abrirDetalle(Map<String, dynamic> receta) {
    final id = receta['recetaId'];
    if (id is! num) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetalleReceta(
          recetaId: id.toInt(),
          titulo: receta['titulo']?.toString(),
          imagen: receta['imagen']?.toString(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        backgroundColor: fondo,
        foregroundColor: verde,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Favoritos',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _cargando
          ? const Center(
              child: CircularProgressIndicator(color: verde),
            )
          : _favoritos.isEmpty
              ? const Center(
                  child: Text('Todavía no tienes recetas favoritas.'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _favoritos.length,
                  itemBuilder: (context, index) {
                    final receta = _favoritos[index];
                    final imagen = receta['imagen'] as String?;

                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        onTap: () => _abrirDetalle(receta),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        leading: imagen != null && imagen.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  imagen,
                                  width: 65,
                                  height: 65,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.restaurant,
                                    size: 40,
                                  ),
                                ),
                              )
                            : const Icon(Icons.restaurant, size: 40),
                        title: Text(
                          receta['titulo'] ?? 'Sin título',
                          style: const TextStyle(
                            color: Color(0xFF20352A),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
//                        subtitle: Text('ID: ${receta['recetaId']}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Corazón de favorito.
                            const Icon(
                              Icons.favorite,
                              color: Colors.redAccent,
                              size: 21,
                            ),

                            // Botón para eliminar.
                            IconButton(
                              tooltip: 'Eliminar favorito',
                              onPressed: () {
                                _confirmarEliminacion(
                                  (receta['recetaId'] as num).toInt(),
                                );
                              },
                              icon: Icon(
                                Icons.delete_outline,
                                color: Colors.black.withOpacity(0.65),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        backgroundColor: Colors.white,
        selectedItemColor: verde,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          if (index == 0) {
            Navigator.popUntil(context, (route) => route.isFirst);
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favoritos',
          ),
        ],
      ),
    );
  }
}
