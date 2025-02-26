class PeriodParam {
  final String name;
  final List<Symptoms> symptoms;
  final String linkReadMore;
  final bool multipleSelection;

  const PeriodParam({
    required this.name,
    required this.symptoms,
    required this.linkReadMore,
    required this.multipleSelection,
  });

  PeriodParam copyWith({
    String? name,
    List<Symptoms>? symptoms,
    String? linkReadMore,
    bool? multipleSelection,
  }) {
    return PeriodParam(
      name: name ?? this.name,
      symptoms: symptoms ?? this.symptoms,
      linkReadMore: linkReadMore ?? this.linkReadMore,
      multipleSelection: multipleSelection ?? this.multipleSelection
    );
  }
}

class Symptoms {
  final String name;
  final String img;
  final bool isSelected;
  const Symptoms({
    required this.name,
    required this.img,
    required this.isSelected,
  });

  Symptoms copyWith({
    String? name,
    String? img,
    bool? isSelected,
  }) {
    return Symptoms(
      name: name ?? this.name,
      img: img ?? this.img,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}

const List<PeriodParam> followUpStructure = [
  PeriodParam(
    name: 'Período:',
    multipleSelection: false,
    symptoms: [
      Symptoms(name: 'Ligero', img: 'ligero.svg', isSelected: false),
      Symptoms(name: 'Moderado', img: 'moderado.svg', isSelected: false),
      Symptoms(name: 'Fuerte', img: 'fuerte.svg', isSelected: false),
      Symptoms(name: 'Intenso', img: 'intenso.svg', isSelected: false),
    ],
    linkReadMore: '',
  ),
  PeriodParam(
    name: 'Manchado',
    multipleSelection: false,
    symptoms: [
      Symptoms(name: 'Rojo', img: 'ligero.svg', isSelected: false),
      Symptoms(name: 'Marrón', img: 'marron.svg', isSelected: false),
    ],
    linkReadMore: '',
  ),
  PeriodParam(
    name: 'Sentimiento',
    multipleSelection: true,
    symptoms: [
      Symptoms(name: 'Cambio\nde ánimo', img: 'cambio-animo.svg', isSelected: false),
      Symptoms(name: 'Sin Control', img: 'sin-control.svg', isSelected: false),
      Symptoms(name: 'Feliz', img: 'feliz.svg', isSelected: false),
      Symptoms(name: 'Triste', img: 'triste.svg', isSelected: false),
      Symptoms(name: 'Sensible', img: 'sensible.svg', isSelected: false),
      Symptoms(name: 'Rabia', img: 'rabia.svg', isSelected: false),
      Symptoms(name: 'Seguridad', img: 'seguridad.svg', isSelected: false),
      Symptoms(name: 'Entusiasmo', img: 'entusiasmo.svg', isSelected: false),
      Symptoms(name: 'Irritabilidad', img: 'irritabilidad.svg', isSelected: false),
      Symptoms(name: 'Ansiedad', img: 'ansiedad.svg', isSelected: false),
      Symptoms(name: 'Inseguridad', img: 'inseguridad.svg', isSelected: false),
      Symptoms(name: 'Gratitud', img: 'gratitud.svg', isSelected: false),
      Symptoms(name: 'Indiferencia', img: 'indiferencia.svg', isSelected: false),
    ],
    linkReadMore: '',
  ),
  PeriodParam(
    name: 'Dolor',
    multipleSelection: true,
    symptoms: [
      Symptoms(name: 'Sin Dolor', img: 'sin-dolor.svg', isSelected: false),
      Symptoms(name: 'Cólicos', img: 'colicos.svg', isSelected: false),
      Symptoms(name: 'Ovulación', img: 'ovulacion.svg', isSelected: false),
      Symptoms(
          name: 'Sensibilidad\nen los senos', img: 'sensibilidad-senos.svg', isSelected: false),
      Symptoms(name: 'Dolor de\ncabeza', img: 'dolor-cabeza.svg', isSelected: false),
      Symptoms(name: 'Migraña', img: 'migraña.svg', isSelected: false),
      Symptoms(name: 'Migraña\ncon aura', img: 'migraña-aura.svg', isSelected: false),
      Symptoms(name: 'Lumbares', img: 'lumbares.svg', isSelected: false),
      Symptoms(name: 'Pierna', img: 'pierna.svg', isSelected: false),
      Symptoms(name: 'Articulaciones', img: 'articulaciones.svg', isSelected: false),
      Symptoms(name: 'Vulva', img: 'vulva.svg', isSelected: false),
    ],
    linkReadMore: '',
  ),
  PeriodParam(
    name: 'Vida sexual',
    multipleSelection: true,
    symptoms: [
      Symptoms(name: 'Con\nprotección', img: 'con-proteccion.png', isSelected: false),
      Symptoms(name: 'Sin\nprotección', img: 'sin-proteccion.png', isSelected: false),
      Symptoms(name: 'Coito\ninterrumpido', img: 'coito-interrumpido.png', isSelected: false),
      Symptoms(name: 'No tuve\nsexo hoy', img: 'no-sex.png', isSelected: false),
      Symptoms(name: 'Deseo\nsexual alto', img: 'deseo-alto.png', isSelected: false),
      Symptoms(name: 'Deseo\nsexual bajo', img: 'deseo-bajo.png', isSelected: false),
      Symptoms(name: 'Masturbación', img: 'masturbacion.svg', isSelected: false),
      Symptoms(name: 'Juguetes\nsexuales', img: 'juguetes.png', isSelected: false),
      Symptoms(name: 'Orgasmos', img: 'orgasmos.svg', isSelected: false),
      Symptoms(name: 'Sin\norgasmos', img: 'sin-orgasmos.svg', isSelected: false),
      Symptoms(name: 'Fantasías', img: 'fantasias.svg', isSelected: false),
      Symptoms(name: 'Coito\ndoloroso', img: 'coito-doloroso.svg', isSelected: false)
    ],
    linkReadMore: '',
  ),
  PeriodParam(
    name: 'Energía',
    multipleSelection: false,
    symptoms: [
      Symptoms(name: 'OK', img: 'ok.png', isSelected: false),
      Symptoms(name: 'Agotamiento', img: 'agotamiento.png', isSelected: false),
      Symptoms(name: 'Cansancio', img: 'cansancio.png', isSelected: false),
      Symptoms(name: 'Vitalidad', img: 'vitalidad.png', isSelected: false),
      Symptoms(name: 'Alto\nrendimiento', img: 'alto-rendimiento.png', isSelected: false),
    ],
    linkReadMore: '',
  ),
  PeriodParam(
    multipleSelection: false,
    name: 'Síndrome premenstrual (SPM)',
    symptoms: [
      Symptoms(name: 'SPM', img: 'spm.svg', isSelected: false),
    ],
    linkReadMore: '',
  ),
  PeriodParam(
    multipleSelection: false,
    name: 'Secreciones',
    symptoms: [
      Symptoms(name: 'Ninguna', img: 'ninguna.png', isSelected: false),
      Symptoms(name: 'Pegajosa', img: 'pegajosa.svg', isSelected: false),
      Symptoms(name: 'Cremosa', img: 'cremosa.svg', isSelected: false),
      Symptoms(name: 'Clara de Huevo', img: 'clara-huevo.svg', isSelected: false),
      Symptoms(name: 'Atípica', img: 'atipica.svg', isSelected: false),
    ],
    linkReadMore: '',
  ),
  PeriodParam(
    name: 'Digestión',
    multipleSelection: true,
    symptoms: [
      Symptoms(name: 'OK', img: 'ok.png', isSelected: false),
      Symptoms(name: 'Hinchazón', img: 'hinchazon.png', isSelected: false),
      Symptoms(name: 'Gases', img: 'gases.png', isSelected: false),
      Symptoms(name: 'Acidez', img: 'acidez.png', isSelected: false),
      Symptoms(name: 'Náusea', img: 'nausea.svg', isSelected: false),
      Symptoms(name: 'Vómito', img: 'vomito.svg', isSelected: false),
    ],
    linkReadMore: '',
  ),
  PeriodParam(
    name: 'Heces',
    multipleSelection: false,
    symptoms: [
      Symptoms(name: 'Ok', img: 'ok.png', isSelected: false),
      Symptoms(name: 'Estreñimiento', img: 'estreñimiento.png', isSelected: false),
      Symptoms(name: 'Diarrea', img: 'diarrea.png', isSelected: false),

    ],
    linkReadMore: '',
  ),
  PeriodParam(
    name: 'Actividad Laboral',
    multipleSelection: false,
    symptoms: [
      Symptoms(name: 'Sin\nlimitación', img: 'sin-limitacion.png', isSelected: false),
      Symptoms(name: 'Leve', img: 'leve.png', isSelected: false),
      Symptoms(name: 'Moderada', img: 'moderada.png', isSelected: false),
      Symptoms(name: 'Severa', img: 'severa.svg', isSelected: false),
      Symptoms(name: 'Incapacidad\ntotal', img: 'incapacidad.svg', isSelected: false),
    ],
    linkReadMore: '',
  ),
  PeriodParam(
    name: 'Sociabilidad',
    multipleSelection: false,
    symptoms: [
      Symptoms(name: 'Normal', img: 'normal.svg', isSelected: false),
      Symptoms(name: 'Con\nesfuerzo', img: 'con-esfuerzo.svg', isSelected: false),
      Symptoms(name: 'Tendencia\na aislarse', img: 'aislarse.svg', isSelected: false),
    ],
    linkReadMore: '',
  ),
  PeriodParam(
    name: 'Actividad Física',
    multipleSelection: false,
    symptoms: [
      Symptoms(name: 'Sin\nlimitación', img: 'sin-limitacion-ejercicio.svg', isSelected: false),
      Symptoms(name: 'Leve', img: 'leve-ejercicio.svg', isSelected: false),
      Symptoms(name: 'Moderada', img: 'moderada-ejercicio.png', isSelected: false),
      Symptoms(name: 'Severa', img: 'severa-ejercicio.svg', isSelected: false),
      Symptoms(name: 'Incapacidad\ntotal', img: 'incapacidad-total.svg', isSelected: false),
    ],
    linkReadMore: '',
  ),
];
