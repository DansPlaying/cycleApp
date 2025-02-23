class PeriodParam {
  final String name;
  final List<Symptoms> symptoms;
  final String linkReadMore;

  const PeriodParam({
    required this.name,
    required this.symptoms,
    required this.linkReadMore,
  });
}

class Symptoms {
  final String name;
  final String img;
  const Symptoms({
    required this.name,
    required this.img,
  });
}

const List<PeriodParam> followUpStructure = [
  PeriodParam(
    name: 'Período:',
    symptoms: [
      Symptoms(name: 'Ligero', img: 'ligero.svg'),
      Symptoms(name: 'Moderado', img: 'moderado.svg'),
      Symptoms(name: 'Fuerte', img: 'fuerte.svg'),
      Symptoms(name: 'Intenso', img: 'intenso.svg'),
    ],
    linkReadMore: '',
  ),
  PeriodParam(
    name: 'Manchado',
    symptoms: [
      Symptoms(name: 'Rojo', img: 'ligero.svg'),
      Symptoms(name: 'Marrón', img: 'marron.svg'),
    ],
    linkReadMore: '',
  ),
  PeriodParam(
    name: 'Sentimiento',
    symptoms: [
      Symptoms(name: 'Cambio de ánimo', img: 'cambio-animo.svg'),
      Symptoms(name: 'Sin Control', img: 'sin-control.svg'),
      Symptoms(name: 'Feliz', img: 'feliz.svg'),
      Symptoms(name: 'Triste', img: 'triste.svg'),
      Symptoms(name: 'Sensible', img: 'sensible.svg'),
      Symptoms(name: 'Rabia', img: 'rabia.svg'),
      Symptoms(name: 'Seguridad', img: 'seguridad.svg'),
      Symptoms(name: 'Entusiasmo', img: 'entusiasmo.svg'),
      Symptoms(name: 'Irritabilidad', img: 'irritabilidad.svg'),
      Symptoms(name: 'Ansiedad', img: 'ansiedad.svg'),
      Symptoms(name: 'Inseguridad', img: 'inseguridad.svg'),
      Symptoms(name: 'Gratitud', img: 'gratitud.svg'),
      Symptoms(name: 'Indiferencia', img: 'indiferencia.svg'),
    ],
    linkReadMore: '',
  ),
  PeriodParam(
    name: 'Dolor',
    symptoms: [
      Symptoms(name: 'Sin Dolor', img: 'sin-dolor.svg'),
      Symptoms(name: 'Cólicos', img: 'colicos.svg'),
      Symptoms(name: 'Ovulación', img: 'ovulacion.svg'),
      Symptoms(
          name: 'Sensibilidad en los senos', img: 'sensibilidad-senos.svg'),
      Symptoms(name: 'Dolor de cabeza', img: 'dolor-cabeza.svg'),
      Symptoms(name: 'Migraña', img: 'migraña.svg'),
      Symptoms(name: 'Migraña con aura', img: 'migraña-aura.svg'),
      Symptoms(name: 'Lumbares', img: 'lumbares.svg'),
      Symptoms(name: 'Pierna', img: 'pierna.svg'),
      Symptoms(name: 'Articulaciones', img: 'articulaciones.svg'),
      Symptoms(name: 'vulva', img: 'vulva.svg'),
    ],
    linkReadMore: '',
  ),
  PeriodParam(
    name: 'Vida sexual',
    symptoms: [
      Symptoms(name: 'Con protección', img: 'con-protección.svg'),
      Symptoms(name: 'Sin protección', img: 'sin-protección.svg'),
      Symptoms(name: 'Coito interrumpido', img: 'coito-interrumpido.svg'),
      Symptoms(name: 'No tuve sexo hoy', img: 'no-sex.svg'),
      Symptoms(name: 'Deseo sexual alto', img: 'deseo-alto.svg'),
      Symptoms(name: 'Deseo sexual bajo', img: 'deseo-bajo.svg'),
      Symptoms(name: 'Deseo sexual bajo', img: 'deseo-bajo.svg'),
      Symptoms(name: 'Masturbación', img: 'masturbacion.svg'),
      Symptoms(name: 'Juguetes sexuales', img: 'juguetes-sex.svg'),
      Symptoms(name: 'Orgasmos', img: 'orgasmos.svg'),
      Symptoms(name: 'Sin orgasmos', img: 'sin-orgasmos.svg'),
      Symptoms(name: 'Fantasías', img: 'fantasias.svg'),
      Symptoms(name: 'Coito doloroso', img: 'coito-doloroso.svg')
    ],
    linkReadMore: '',
  ),
  PeriodParam(
    name: 'Energía',
    symptoms: [
      Symptoms(name: 'Agotamiento', img: 'agotamiento.svg'),
      Symptoms(name: 'Cansancio', img: 'cansancio.svg'),
      Symptoms(name: 'Ok', img: 'ok.svg'),
      Symptoms(name: 'Vitalidad', img: 'vitalidad.svg'),
      Symptoms(name: 'Alto rendimiento', img: 'alto-rendimiento.svg'),
    ],
    linkReadMore: '',
  ),
  PeriodParam(
    name: 'Síndrome premenstrual (SPM)',
    symptoms: [
      Symptoms(name: 'SPM', img: 'spm.svg'),
    ],
    linkReadMore: '',
  ),
  
];
