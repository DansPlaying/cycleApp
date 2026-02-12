import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cycleapp/src/data/models/blog_post_model.dart';

/// Abstract interface for blog operations
abstract class IBlogRepository {
  /// Get all published blog posts
  Future<List<BlogPostModel>> getPosts();

  /// Get posts by category
  Future<List<BlogPostModel>> getPostsByCategory(BlogCategory category);

  /// Get a single post by ID
  Future<BlogPostModel?> getPost(String postId);

  /// Stream posts for real-time updates
  Stream<List<BlogPostModel>> watchPosts();

  /// Search posts by title or content
  Future<List<BlogPostModel>> searchPosts(String query);

  /// Seed initial blog posts (for development)
  Future<void> seedInitialPosts();
}

/// Firestore implementation of IBlogRepository
class FirestoreBlogRepository implements IBlogRepository {
  final FirebaseFirestore _firestore;

  FirestoreBlogRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _postsCollection =>
      _firestore.collection('blog_posts');

  @override
  Future<List<BlogPostModel>> getPosts() async {
    final snapshot = await _postsCollection
        .where('isPublished', isEqualTo: true)
        .orderBy('publishedAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => BlogPostModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<List<BlogPostModel>> getPostsByCategory(BlogCategory category) async {
    final snapshot = await _postsCollection
        .where('isPublished', isEqualTo: true)
        .where('category', isEqualTo: category.name)
        .orderBy('publishedAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => BlogPostModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<BlogPostModel?> getPost(String postId) async {
    final doc = await _postsCollection.doc(postId).get();
    if (!doc.exists || doc.data() == null) return null;
    return BlogPostModel.fromMap(doc.data()!, doc.id);
  }

  @override
  Stream<List<BlogPostModel>> watchPosts() {
    return _postsCollection
        .where('isPublished', isEqualTo: true)
        .orderBy('publishedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BlogPostModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  @override
  Future<List<BlogPostModel>> searchPosts(String query) async {
    // Note: Firestore doesn't support full-text search natively
    // For production, consider using Algolia or similar
    final posts = await getPosts();
    final queryLower = query.toLowerCase();

    return posts.where((post) {
      return post.title.toLowerCase().contains(queryLower) ||
          post.summary.toLowerCase().contains(queryLower) ||
          post.tags.any((tag) => tag.toLowerCase().contains(queryLower));
    }).toList();
  }

  @override
  Future<void> seedInitialPosts() async {
    try {
      // Check if posts already exist
      final existing = await _postsCollection.limit(1).get();
      if (existing.docs.isNotEmpty) return;

      final initialPosts = _getInitialPosts();

      final batch = _firestore.batch();
      for (final post in initialPosts) {
        final docRef = _postsCollection.doc();
        batch.set(docRef, post.toMap());
      }

      await batch.commit();
    } catch (e) {
      // Seeding failed - this is okay, posts might already exist or user doesn't have permission
      // The app will still try to load existing posts
      print('Blog seeding skipped: $e');
    }
  }

  List<BlogPostModel> _getInitialPosts() {
    return [
      BlogPostModel(
        id: '',
        title: 'Conoce tu ciclo menstrual: Las 4 fases explicadas',
        summary: 'Descubre cómo funciona tu cuerpo durante las cuatro fases del ciclo menstrual y cómo puedes aprovechar cada una.',
        content: '''# Las 4 Fases del Ciclo Menstrual

Tu ciclo menstrual es mucho más que solo tu período. Es un proceso complejo que involucra cambios hormonales que afectan todo tu cuerpo. Conocer estas fases te ayudará a entender mejor tu cuerpo y optimizar tu bienestar.

## 1. Fase Menstrual (Días 1-5)

Esta fase comienza el primer día de tu período. El revestimiento uterino se desprende, causando el sangrado menstrual.

**Qué esperar:**
- Sangrado de 3 a 7 días
- Posibles cólicos y fatiga
- Niveles hormonales bajos

**Consejos:**
- Descansa lo suficiente
- Aplica calor en el abdomen para aliviar cólicos
- Consume alimentos ricos en hierro

## 2. Fase Folicular (Días 6-14)

Después del período, tu cuerpo se prepara para la ovulación. Los niveles de estrógeno comienzan a subir.

**Qué esperar:**
- Aumento gradual de energía
- Mejor estado de ánimo
- Piel más clara

**Consejos:**
- Es buen momento para ejercicio intenso
- Aprovecha tu energía para proyectos importantes
- Tu concentración está en su mejor momento

## 3. Fase Ovulatoria (Días 14-16)

El óvulo es liberado del ovario. Este es tu período más fértil.

**Qué esperar:**
- Máxima energía y libido
- Flujo cervical tipo clara de huevo
- Posible dolor de ovulación (mittelschmerz)

**Consejos:**
- Si buscas embarazo, estos son tus días más fértiles
- Tu comunicación y sociabilidad están en su punto máximo
- Aprovecha para actividades sociales

## 4. Fase Lútea (Días 17-28)

Después de la ovulación, el cuerpo se prepara para un posible embarazo. Si no hay fecundación, los niveles hormonales bajan.

**Qué esperar:**
- Posibles síntomas premenstruales (SPM)
- Antojos de comida
- Cambios de humor

**Consejos:**
- Reduce cafeína y sal
- Ejercicio moderado ayuda con el SPM
- Practica autocuidado y descanso

---

Cada mujer es diferente, y tu ciclo puede variar. Registrar tus síntomas te ayudará a conocer tus patrones únicos.''',
        category: BlogCategory.menstrualHealth,
        imageUrl: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800',
        publishedAt: DateTime.now().subtract(const Duration(days: 1)),
        readTimeMinutes: 8,
        tags: ['ciclo', 'fases', 'hormonas', 'ovulación'],
      ),
      BlogPostModel(
        id: '',
        title: 'Alimentación y ciclo menstrual: Qué comer en cada fase',
        summary: 'Aprende qué alimentos pueden ayudarte a sentirte mejor durante cada fase de tu ciclo menstrual.',
        content: '''# Alimentación según tu Ciclo Menstrual

La nutrición puede tener un impacto significativo en cómo te sientes durante tu ciclo. Adaptar tu alimentación a cada fase puede ayudarte a reducir síntomas y optimizar tu energía.

## Durante la Menstruación

Tu cuerpo pierde hierro durante el sangrado, por lo que es importante reponerlo.

**Alimentos recomendados:**
- Carnes rojas magras y legumbres (hierro)
- Espinacas y verduras de hoja verde
- Chocolate oscuro (con moderación)
- Té de jengibre (alivia cólicos)
- Alimentos ricos en omega-3 (reduce inflamación)

**Evitar:**
- Exceso de sal (retención de líquidos)
- Cafeína en exceso
- Alcohol
- Alimentos muy procesados

## Durante la Fase Folicular

Con el aumento de estrógeno, tu metabolismo está más activo.

**Alimentos recomendados:**
- Proteínas magras
- Granos integrales
- Frutas y verduras frescas
- Alimentos fermentados (probióticos)

## Durante la Ovulación

Tu cuerpo necesita antioxidantes y fibra.

**Alimentos recomendados:**
- Frutas ricas en antioxidantes (berries)
- Verduras crucíferas
- Agua abundante
- Alimentos ricos en zinc

## Durante la Fase Lútea

El cuerpo puede tener más antojos. Es importante mantener estables los niveles de azúcar.

**Alimentos recomendados:**
- Carbohidratos complejos
- Magnesio (nueces, semillas, chocolate oscuro)
- Vitamina B6 (plátano, pollo, pescado)
- Alimentos ricos en calcio

**Consejos para antojos:**
- Come porciones pequeñas y frecuentes
- Elige snacks saludables
- Mantente hidratada

---

Recuerda: estos son consejos generales. Si tienes condiciones específicas, consulta con un nutricionista.''',
        category: BlogCategory.nutrition,
        imageUrl: 'https://images.unsplash.com/photo-1490645935967-10de6ba17061?w=800',
        publishedAt: DateTime.now().subtract(const Duration(days: 3)),
        readTimeMinutes: 6,
        tags: ['nutrición', 'alimentación', 'dieta', 'bienestar'],
      ),
      BlogPostModel(
        id: '',
        title: 'Ejercicio y menstruación: Guía completa para entrenar con tu ciclo',
        summary: 'Descubre cómo adaptar tu rutina de ejercicios a las diferentes fases de tu ciclo para obtener mejores resultados.',
        content: '''# Ejercicio según tu Ciclo Menstrual

Entrenar con tu ciclo, no contra él, puede mejorar tus resultados y cómo te sientes. Aquí te explicamos cómo adaptar tu ejercicio.

## Fase Menstrual: Movimiento Suave

Durante tu período, es normal sentir menos energía. No es el momento de batir récords.

**Ejercicios recomendados:**
- Yoga suave o restaurativo
- Caminatas ligeras
- Estiramientos
- Natación suave
- Pilates de bajo impacto

**Beneficios:**
- El movimiento suave puede aliviar cólicos
- Mejora la circulación
- Libera endorfinas naturales

## Fase Folicular: Aumenta la Intensidad

Con el aumento de estrógeno, tu cuerpo está listo para más.

**Ejercicios recomendados:**
- Entrenamiento de fuerza
- HIIT (intervalos de alta intensidad)
- Cardio intenso
- Probar actividades nuevas

**Beneficios:**
- Mayor capacidad de recuperación
- Construcción muscular más eficiente
- Más resistencia

## Fase Ovulatoria: Máximo Rendimiento

Este es tu momento de mayor energía y fuerza.

**Ejercicios recomendados:**
- Entrenamientos intensos
- Competencias o pruebas
- Ejercicios que requieren coordinación
- Actividades grupales

**Nota importante:**
- Mayor riesgo de lesiones por la laxitud ligamentosa
- Calienta bien antes de ejercitarte
- Presta atención a tu técnica

## Fase Lútea: Reduce Gradualmente

Tu cuerpo necesita más descanso mientras se acerca el período.

**Ejercicios recomendados:**
- Entrenamiento de fuerza moderado
- Yoga
- Caminatas
- Ejercicio cardiovascular de baja intensidad

**Consejos:**
- Escucha a tu cuerpo
- No te presiones si sientes fatiga
- El ejercicio puede ayudar con síntomas del SPM

---

## Reglas Generales

1. **Escucha a tu cuerpo**: Cada ciclo es diferente
2. **Mantente hidratada**: Especialmente durante el período
3. **No te compares**: Tu rendimiento variará naturalmente
4. **Descansa cuando lo necesites**: El descanso también es entrenamiento

Registrar tu ejercicio junto con tu ciclo te ayudará a identificar tus patrones personales.''',
        category: BlogCategory.exercise,
        imageUrl: 'https://images.unsplash.com/photo-1518611012118-696072aa579a?w=800',
        publishedAt: DateTime.now().subtract(const Duration(days: 5)),
        readTimeMinutes: 7,
        tags: ['ejercicio', 'fitness', 'entrenamiento', 'deporte'],
      ),
      BlogPostModel(
        id: '',
        title: 'SPM: Síntomas, causas y cómo aliviarlo naturalmente',
        summary: 'Todo lo que necesitas saber sobre el Síndrome Premenstrual y estrategias naturales para sentirte mejor.',
        content: '''# Síndrome Premenstrual (SPM)

El SPM afecta hasta al 75% de las mujeres en edad reproductiva. Aunque es común, no tienes que sufrirlo en silencio.

## ¿Qué es el SPM?

El Síndrome Premenstrual es un conjunto de síntomas físicos y emocionales que aparecen 1-2 semanas antes del período y desaparecen cuando comienza la menstruación.

## Síntomas Comunes

**Físicos:**
- Hinchazón abdominal
- Sensibilidad en los senos
- Dolor de cabeza
- Fatiga
- Cambios en el apetito
- Problemas de sueño
- Acné

**Emocionales:**
- Irritabilidad
- Ansiedad
- Tristeza o depresión
- Cambios de humor
- Dificultad para concentrarse
- Ganas de llorar

## Causas

El SPM está relacionado con:
- Cambios hormonales (estrógeno y progesterona)
- Cambios en la serotonina (neurotransmisor del bienestar)
- Factores genéticos
- Estilo de vida

## Estrategias Naturales para Aliviarlo

### 1. Alimentación
- Reduce sal, azúcar y cafeína
- Come porciones pequeñas y frecuentes
- Aumenta fibra y granos integrales
- Consume calcio y magnesio

### 2. Ejercicio
- 30 minutos de ejercicio moderado al día
- Yoga y estiramientos
- Caminatas al aire libre

### 3. Manejo del Estrés
- Meditación y mindfulness
- Técnicas de respiración
- Sueño adecuado (7-9 horas)
- Limitar compromisos estresantes

### 4. Suplementos (consulta con tu médico)
- Calcio
- Magnesio
- Vitamina B6
- Aceite de onagra

### 5. Autocuidado
- Baños calientes
- Masajes
- Tiempo para ti
- Comunicar cómo te sientes a tu entorno

## ¿Cuándo Consultar al Médico?

Si los síntomas:
- Interfieren significativamente con tu vida diaria
- No mejoran con cambios de estilo de vida
- Incluyen pensamientos de hacerte daño
- Son extremadamente severos (podría ser TDPM)

---

Registrar tus síntomas te ayuda a identificar patrones y comunicarte mejor con tu médico.''',
        category: BlogCategory.mentalHealth,
        imageUrl: 'https://images.unsplash.com/photo-1506126613408-eca07ce68773?w=800',
        publishedAt: DateTime.now().subtract(const Duration(days: 7)),
        readTimeMinutes: 8,
        tags: ['SPM', 'premenstrual', 'síntomas', 'bienestar'],
      ),
      BlogPostModel(
        id: '',
        title: 'Fertilidad y ovulación: Cómo identificar tus días fértiles',
        summary: 'Aprende a reconocer las señales de tu cuerpo para identificar tu ventana fértil de forma natural.',
        content: '''# Guía de Fertilidad y Ovulación

Entender tu fertilidad es importante ya sea que busques un embarazo o quieras evitarlo. Tu cuerpo te da señales claras sobre cuándo eres más fértil.

## ¿Qué es la Ovulación?

La ovulación ocurre cuando un óvulo maduro es liberado del ovario. Este óvulo puede ser fertilizado durante aproximadamente 12-24 horas. Sin embargo, los espermatozoides pueden vivir hasta 5 días en el cuerpo, por lo que tu ventana fértil es más amplia.

## Tu Ventana Fértil

La ventana fértil típicamente incluye:
- 5 días antes de la ovulación
- El día de la ovulación
- 1 día después de la ovulación

**Total: aproximadamente 6 días por ciclo**

## Señales de Ovulación

### 1. Moco Cervical

El indicador más confiable. Cambia durante el ciclo:

- **Después del período**: Seco o sin moco
- **Días antes de ovular**: Pegajoso, blanco o cremoso
- **Cerca de ovulación**: Clara de huevo - transparente, elástico, resbaladizo
- **Después de ovulación**: Vuelve a ser seco o pegajoso

### 2. Temperatura Basal

Tu temperatura corporal en reposo aumenta ligeramente (0.2-0.5°C) después de ovular.

**Cómo medirla:**
- Toma tu temperatura al despertar, antes de levantarte
- Usa un termómetro basal (más preciso)
- Registra diariamente
- El aumento indica que ya ovulaste

### 3. Dolor de Ovulación (Mittelschmerz)

Algunas mujeres sienten:
- Dolor leve en un lado del abdomen
- Dura minutos a horas
- Puede alternar de lado cada mes

### 4. Otros Síntomas

- Aumento del deseo sexual
- Senos sensibles
- Ligero manchado
- Mejor ánimo y energía

## Tests de Ovulación

Los tests detectan el aumento de la hormona LH, que ocurre 24-36 horas antes de ovular.

**Cómo usarlos:**
- Comienza a testear unos días antes de la ovulación esperada
- Testea a la misma hora cada día
- Un resultado positivo indica ovulación próxima

## Factores que Afectan la Ovulación

- Estrés
- Cambios de peso significativos
- Ejercicio excesivo
- Enfermedades
- Viajes y cambios de horario
- Algunos medicamentos

## Ciclos Irregulares

Si tus ciclos son muy irregulares o no detectas ovulación:
- Registra tus ciclos por varios meses
- Consulta con un ginecólogo
- Podrían ser necesarios estudios adicionales

---

La clave está en conocer tu cuerpo. Registra tus observaciones para identificar tus patrones personales.''',
        category: BlogCategory.fertility,
        imageUrl: 'https://images.unsplash.com/photo-1557825835-70d97c4aa567?w=800',
        publishedAt: DateTime.now().subtract(const Duration(days: 10)),
        readTimeMinutes: 9,
        tags: ['fertilidad', 'ovulación', 'embarazo', 'concepción'],
      ),
    ];
  }
}
