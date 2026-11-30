import 'package:flutter/material.dart';
import 'package:fridgerecipes/services/spoonacular_services.dart';
import 'package:fridgerecipes/services/translation_service.dart';

class DetalleReceta extends StatefulWidget {
  final int recetaId;
  final String? titulo;
  final String? imagen;

  const DetalleReceta({
    super.key,
    required this.recetaId,
    this.titulo,
    this.imagen,
  });

  @override
  State<DetalleReceta> createState() => _DetalleRecetaState();
}

class _DetalleRecetaState extends State<DetalleReceta> {
  final SpoonacularService _api = SpoonacularService();

  Map<String, dynamic>? _receta;
  bool _cargando = true;
  String? _error;

  static const Color verde = Color(0xFF2E7D32);
  static const Color fondo = Color(0xFFF5FAF4);
  static const Color texto = Color(0xFF20352A);

  @override
  void initState() {
    super.initState();
    _cargarDetalle();
  }

  Future<void> _cargarDetalle() async {
    try {
      final respuesta = await _api.getRecipeInformation(widget.recetaId);
      if (!mounted) return;

      final statusCode = respuesta['statusCode'] as int? ?? 0;
      final data = respuesta['data'];

      if (statusCode >= 200 && statusCode < 300 && data is Map) {
        final recetaTraducible = Map<String, dynamic>.from(data);

        final tituloOriginal = recetaTraducible['title']?.toString() ?? '';
        final resumenOriginal = _textoPlano(recetaTraducible['summary']);

        final textosTraducidos = await TranslationService().traducirTextos([
          tituloOriginal,
          resumenOriginal,
        ]);

        recetaTraducible['title'] = textosTraducidos[0];
        recetaTraducible['summary'] = textosTraducidos[1];

        // También traducimos las instrucciones de preparación.
        await _traducirInstrucciones(recetaTraducible);

        if (!mounted) return;
        setState(() {
          _receta = recetaTraducible;
          _cargando = false;
        });
      } else {
        setState(() {
          _error = data is Map
              ? (data['message']?.toString() ??
                  'No se pudo obtener la información de esta receta.')
              : 'No se pudo obtener la información de esta receta.';
          _cargando = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Ocurrió un error al cargar la receta: $e';
        _cargando = false;
      });
    }
  }

  Future<void> _traducirInstrucciones(
    Map<String, dynamic> receta,
  ) async {
    final traductor = TranslationService();
    final textos = <String>[];

    final gruposOriginales = receta['analyzedInstructions'];

    if (gruposOriginales is List && gruposOriginales.isNotEmpty) {
      // Copiamos los grupos y pasos para no modificar directamente la respuesta.
      final grupos = <Map<String, dynamic>>[];

      for (final grupoElemento in gruposOriginales) {
        if (grupoElemento is! Map) continue;

        final grupo = Map<String, dynamic>.from(grupoElemento);
        final nombreGrupo = _textoPlano(grupo['name']);

        if (nombreGrupo.isNotEmpty) {
          textos.add(nombreGrupo);
          grupo['name'] = nombreGrupo;
        }

        final pasosOriginales = grupo['steps'];
        if (pasosOriginales is List) {
          final pasos = <Map<String, dynamic>>[];

          for (final pasoElemento in pasosOriginales) {
            if (pasoElemento is! Map) continue;

            final paso = Map<String, dynamic>.from(pasoElemento);
            final descripcion = _textoPlano(paso['step']);

            if (descripcion.isNotEmpty) {
              textos.add(descripcion);
              paso['step'] = descripcion;
            }

            pasos.add(paso);
          }

          grupo['steps'] = pasos;
        }

        grupos.add(grupo);
      }

      if (textos.isNotEmpty) {
        final traducidos = await traductor.traducirTextos(textos);
        var indice = 0;

        for (final grupo in grupos) {
          final nombreGrupo = grupo['name']?.toString() ?? '';
          if (nombreGrupo.isNotEmpty) {
            grupo['name'] = traducidos[indice++];
          }

          final pasos = grupo['steps'];
          if (pasos is List) {
            for (final pasoElemento in pasos) {
              if (pasoElemento is! Map) continue;

              final paso = Map<String, dynamic>.from(pasoElemento);
              final descripcion = paso['step']?.toString() ?? '';

              if (descripcion.isNotEmpty) {
                paso['step'] = traducidos[indice++];
              }
              // Conservamos los demás datos del paso, como su número.
              final posicion = pasos.indexOf(pasoElemento);
              pasos[posicion] = paso;
            }
          }
        }
      }

      receta['analyzedInstructions'] = grupos;
      return;
    }

    // Algunas recetas proporcionan las instrucciones como un solo texto.
    final instrucciones = _textoPlano(receta['instructions']);
    if (instrucciones.isNotEmpty) {
      final traducidas = await traductor.traducirTextos([instrucciones]);
      receta['instructions'] = traducidas.first;
    }
  }

  String _textoPlano(dynamic valor) {
    if (valor == null) return '';
    return valor
        .toString()
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Widget _seccion(String titulo, Widget contenido) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              color: verde,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          contenido,
        ],
      ),
    );
  }

  Widget _crearIngredientes(List ingredientes) {
    if (ingredientes.isEmpty) {
      return const Text('No hay ingredientes disponibles.');
    }

    return Column(
      children: ingredientes.map((elemento) {
        final ingrediente = Map<String, dynamic>.from(elemento as Map);
        final nombre = _textoPlano(ingrediente['original']).isNotEmpty
            ? _textoPlano(ingrediente['original'])
            : _textoPlano(ingrediente['name']);
        final medida = ingrediente['measures'] is Map
            ? ingrediente['measures']['metric']
            : null;
        final cantidad = medida is Map
            ? '${medida['amount'] ?? ''} ${medida['unitShort'] ?? ''}'.trim()
            : '';

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.check_circle_outline, color: verde, size: 20),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  cantidad.isNotEmpty ? '$nombre ($cantidad)' : nombre,
                  style: const TextStyle(color: texto, fontSize: 14),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _crearInstrucciones(Map<String, dynamic> receta) {
    final grupos = receta['analyzedInstructions'];

    if (grupos is List && grupos.isNotEmpty) {
      final widgets = <Widget>[];

      for (final grupoElemento in grupos) {
        if (grupoElemento is! Map) continue;
        final grupo = Map<String, dynamic>.from(grupoElemento);
        final nombreGrupo = _textoPlano(grupo['name']);
        final pasos = grupo['steps'];

        if (nombreGrupo.isNotEmpty) {
          widgets.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 8, top: 4),
              child: Text(
                nombreGrupo,
                style: const TextStyle(
                  color: verde,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        }

        if (pasos is List) {
          for (final pasoElemento in pasos) {
            if (pasoElemento is! Map) continue;
            final paso = Map<String, dynamic>.from(pasoElemento);
            final numero = paso['number']?.toString() ?? '';
            final descripcion = _textoPlano(paso['step']);
            if (descripcion.isEmpty) continue;

            widgets.add(
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: const Color(0xFFE8F2E6),
                      child: Text(
                        numero,
                        style: const TextStyle(
                          color: verde,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        descripcion,
                        style: const TextStyle(
                          color: texto,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
        }
      }

      if (widgets.isNotEmpty) return Column(children: widgets);
    }

    final instrucciones = _textoPlano(receta['instructions']);
    if (instrucciones.isNotEmpty) {
      return Text(
        instrucciones,
        style: const TextStyle(color: texto, height: 1.5),
      );
    }

    return const Text(
      'Spoonacular no proporcionó instrucciones para esta receta.',
      style: TextStyle(color: texto),
    );
  }

  @override
  Widget build(BuildContext context) {
    final receta = _receta ?? {};
    final titulo = _textoPlano(receta['title']).isNotEmpty
        ? _textoPlano(receta['title'])
        : (widget.titulo ?? 'Detalle de receta');
    final imagen = _textoPlano(receta['image']).isNotEmpty
        ? _textoPlano(receta['image'])
        : (widget.imagen ?? '');
    final ingredientes = receta['extendedIngredients'] is List
        ? receta['extendedIngredients'] as List
        : <dynamic>[];

    final resumen = _textoPlano(receta['summary']);
    final minutos = receta['readyInMinutes'];
    final porciones = receta['servings'];

    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        backgroundColor: fondo,
        foregroundColor: verde,
        elevation: 0,
        title: const Text(
          'Detalle de receta',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _cargando
          ? const Center(
              child: CircularProgressIndicator(color: verde),
            )
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, color: verde, size: 44),
                        const SizedBox(height: 12),
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _cargando = true;
                              _error = null;
                            });
                            _cargarDetalle();
                          },
                          child: const Text('Intentar de nuevo'),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: imagen.isNotEmpty
                            ? Image.network(
                                imagen,
                                width: double.infinity,
                                height: 220,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  height: 180,
                                  color: const Color(0xFFE8F2E6),
                                  child: const Center(
                                    child: Icon(
                                      Icons.restaurant,
                                      color: verde,
                                      size: 56,
                                    ),
                                  ),
                                ),
                              )
                            : Container(
                                height: 180,
                                color: const Color(0xFFE8F2E6),
                                child: const Center(
                                  child: Icon(
                                    Icons.restaurant,
                                    color: verde,
                                    size: 56,
                                  ),
                                ),
                              ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        titulo,
                        style: const TextStyle(
                          color: texto,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          if (minutos != null)
                            _dato(Icons.schedule, '$minutos min'),
                          if (porciones != null)
                            _dato(Icons.people_outline, '$porciones porciones'),
                          if (receta['vegetarian'] == true)
                            _dato(Icons.eco_outlined, 'Vegetariana'),
                          if (receta['vegan'] == true)
                            _dato(Icons.spa_outlined, 'Vegana'),
                        ],
                      ),
                      if (resumen.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        _seccion(
                          'Acerca de esta receta',
                          Text(
                            resumen,
                            style: const TextStyle(
                              color: texto,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                      _seccion(
                        'Ingredientes',
                        _crearIngredientes(ingredientes),
                      ),
                      _seccion(
                        'Preparación',
                        _crearInstrucciones(receta),
                      ),
                      if (receta['dishTypes'] is List &&
                          (receta['dishTypes'] as List).isNotEmpty)
                        _seccion(
                          'Tipo de platillo',
                          Text(
                            (receta['dishTypes'] as List).join(', '),
                            style: const TextStyle(color: texto),
                          ),
                        ),
                      if (receta['cuisines'] is List &&
                          (receta['cuisines'] as List).isNotEmpty)
                        _seccion(
                          'Cocina',
                          Text(
                            (receta['cuisines'] as List).join(', '),
                            style: const TextStyle(color: texto),
                          ),
                        ),
                      if (receta['diets'] is List &&
                          (receta['diets'] as List).isNotEmpty)
                        _seccion(
                          'Tipo de alimentación',
                          Text(
                            (receta['diets'] as List).join(', '),
                            style: const TextStyle(color: texto),
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }

  Widget _dato(IconData icono, String etiqueta) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F2E6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, color: verde, size: 17),
          const SizedBox(width: 6),
          Text(
            etiqueta,
            style: const TextStyle(
              color: texto,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
