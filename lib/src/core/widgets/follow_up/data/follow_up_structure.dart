class PeriodParam {
  final String name;
  final List<Symptoms> symptoms;
  final String linkReadMore;
  final bool multipleSelection;
  final String description;

  const PeriodParam({
    required this.name,
    required this.symptoms,
    required this.linkReadMore,
    required this.multipleSelection,
    this.description = '',
  });

  PeriodParam copyWith({
    String? name,
    List<Symptoms>? symptoms,
    String? linkReadMore,
    bool? multipleSelection,
    String? description,
  }) {
    return PeriodParam(
      name: name ?? this.name,
      symptoms: symptoms ?? this.symptoms,
      linkReadMore: linkReadMore ?? this.linkReadMore,
      multipleSelection: multipleSelection ?? this.multipleSelection,
      description: description ?? this.description,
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
    description: 'Registra la intensidad de tu flujo menstrual. Esto te ayuda a identificar patrones y detectar cambios inusuales.\n\n• Ligero: Pocas gotas, protección mínima necesaria\n• Moderado: Flujo normal, cambio de protección cada 4-6 horas\n• Fuerte: Cambio frecuente de protección cada 2-4 horas\n• Intenso: Flujo muy abundante, puede requerir protección doble',
  ),
  PeriodParam(
    name: 'Manchado',
    multipleSelection: false,
    symptoms: [
      Symptoms(name: 'Rojo', img: 'ligero.svg', isSelected: false),
      Symptoms(name: 'Marrón', img: 'marron.svg', isSelected: false),
    ],
    linkReadMore: '',
    description: 'El manchado es un sangrado leve fuera de tu período regular.\n\n• Rojo: Sangre fresca, puede indicar ovulación o inicio/fin del período\n• Marrón: Sangre más antigua, común al inicio o final del período\n\nEl manchado ocasional es normal, pero si es frecuente o abundante, consulta a tu médico.',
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
    description: 'Tus emociones pueden variar a lo largo de tu ciclo debido a los cambios hormonales. Registrar cómo te sientes te ayuda a:\n\n• Identificar patrones emocionales relacionados con tu ciclo\n• Prepararte para días más desafiantes\n• Entender mejor tu bienestar emocional\n\nPuedes seleccionar múltiples emociones si experimentas varias a la vez.',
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
    description: 'El dolor puede presentarse en diferentes partes del cuerpo durante tu ciclo.\n\n• Cólicos: Contracciones uterinas, comunes durante la menstruación\n• Dolor de ovulación: Molestia en un lado del abdomen a mitad del ciclo\n• Migraña con aura: Migraña precedida por alteraciones visuales\n\nSi el dolor es severo o interfiere con tu vida diaria, consulta a un profesional de salud.',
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
    description: 'Registra tu actividad sexual y deseo para entender cómo varían durante tu ciclo.\n\n• El deseo sexual suele aumentar durante la fase fértil\n• Es normal que el deseo fluctúe a lo largo del mes\n• El coito doloroso (dispareunia) debe ser evaluado por un médico si es frecuente\n\nEsta información es privada y te ayuda a conocer mejor tu cuerpo.',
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
    description: 'Tu nivel de energía puede variar significativamente durante el ciclo.\n\n• Durante la menstruación: Es común sentir cansancio\n• Fase folicular: La energía suele aumentar gradualmente\n• Ovulación: Muchas mujeres experimentan mayor vitalidad\n• Fase lútea: La energía puede disminuir antes del período\n\nConocer estos patrones te ayuda a planificar mejor tus actividades.',
  ),
  PeriodParam(
    multipleSelection: false,
    name: 'Síndrome premenstrual (SPM)',
    symptoms: [
      Symptoms(name: 'SPM', img: 'spm.svg', isSelected: false),
    ],
    linkReadMore: '',
    description: 'El Síndrome Premenstrual (SPM) incluye síntomas físicos y emocionales que aparecen 1-2 semanas antes del período.\n\nSíntomas comunes:\n• Hinchazón y sensibilidad en los senos\n• Cambios de humor e irritabilidad\n• Fatiga y problemas de sueño\n• Antojos de comida\n• Dolor de cabeza\n\nSi los síntomas son severos, podrías tener TDPM (Trastorno Disfórico Premenstrual). Consulta a tu médico.',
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
    description: 'El moco cervical cambia durante tu ciclo y es un indicador de fertilidad.\n\n• Ninguna/Seca: Después del período, baja fertilidad\n• Pegajosa: Inicio de fase fértil\n• Cremosa: Fertilidad moderada\n• Clara de huevo: Máxima fertilidad, ideal para concepción\n• Atípica: Color, olor o textura inusual - consulta a tu médico\n\nObservar estos cambios te ayuda a identificar tu ventana fértil.',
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
    description: 'Los cambios hormonales pueden afectar tu sistema digestivo.\n\n• Hinchazón: Común antes y durante el período por retención de líquidos\n• Náuseas: Pueden ocurrir durante la menstruación o ovulación\n• Cambios en el apetito son normales durante el ciclo\n\nConsejos:\n• Reduce sal y alimentos procesados antes del período\n• Mantente hidratada\n• Come porciones pequeñas y frecuentes',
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
    description: 'Las hormonas del ciclo menstrual afectan la función intestinal.\n\n• Estreñimiento: Más común antes del período debido a la progesterona\n• Diarrea: Frecuente durante la menstruación por las prostaglandinas\n\nEstos cambios son normales. Para mantener la regularidad:\n• Consume suficiente fibra\n• Bebe agua abundante\n• Haz ejercicio regularmente',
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
    description: 'Registra cómo tu ciclo afecta tu capacidad de trabajo.\n\n• Sin limitación: Puedes trabajar con normalidad\n• Leve: Pequeñas molestias que no impiden trabajar\n• Moderada: Necesitas hacer pausas o ajustes\n• Severa: Dificultad significativa para completar tareas\n• Incapacidad total: No puedes realizar actividades laborales\n\nEsta información puede ser útil para conversaciones con tu médico o empleador.',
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
    description: 'Tu disposición social puede cambiar durante el ciclo.\n\n• Normal: Te sientes cómoda interactuando con otros\n• Con esfuerzo: Puedes socializar pero requiere más energía\n• Tendencia a aislarse: Prefieres estar sola\n\nEs normal querer más tiempo a solas en ciertos momentos del ciclo. Respeta tus necesidades y comunícalas a quienes te rodean.',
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
    description: 'Tu capacidad física puede variar durante el ciclo.\n\n• El ejercicio puede ayudar a aliviar cólicos y mejorar el ánimo\n• Durante la menstruación: Ejercicio suave como yoga o caminatas\n• Fase folicular: Buen momento para entrenamientos intensos\n• Fase lútea: Considera reducir la intensidad\n\nEscucha a tu cuerpo y adapta tu rutina de ejercicio según cómo te sientas.',
  ),
];
