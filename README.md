# CycleApp

Una aplicación para el seguimiento del ciclo menstrual y control de salud femenina.

<p align="center">
  <img src="assets/images/cyclo-app.png" alt="CycleApp Explorar" width="300">
</p>

## Descripción

CycleApp es una aplicación móvil desarrollada en Flutter que ayuda a las mujeres a:

- **Registrar y predecir ciclos menstruales** - Seguimiento preciso con predicciones basadas en tu historial
- **Seguimiento de síntomas** - Registra cómo te sientes cada día (dolor, energía, estado de ánimo, etc.)
- **Identificar patrones** - Detecta si tu ciclo es regular o irregular
- **Explorar contenido educativo** - Artículos sobre salud menstrual, nutrición, ejercicio y más
- **Calendario visual** - Visualiza tu ciclo y planifica con anticipación

## Características

### Seguimiento del Ciclo

- Registro de inicio y fin del período
- Predicción de próximos períodos
- Detección de fase actual (menstruación, folicular, ovulación, lútea)
- Cálculo de fertilidad

### Seguimiento Diario

- 13 categorías de síntomas con más de 80 opciones
- Registro de flujo, manchado, dolor, energía
- Seguimiento de estado emocional
- Actividad física y laboral

### Blog Educativo

- Artículos sobre salud femenina
- Categorías: Salud Menstrual, Nutrición, Ejercicio, Salud Mental, Fertilidad
- Contenido en español

## Tecnologías

- **Flutter** - Framework de desarrollo multiplataforma
- **Firebase** - Backend (Auth, Firestore, Cloud Messaging)
- **BLoC/Cubit** - Gestión de estado
- **auto_route** - Navegación
- **get_it** - Inyección de dependencias

## Instalación

1. Clona el repositorio:

```bash
git clone https://github.com/DansPlaying/cycle-app.git
cd cycle-app
```

2. Instala las dependencias:

```bash
flutter pub get
```

3. Configura Firebase:
   - Crea un proyecto en [Firebase Console](https://console.firebase.google.com/)
   - Descarga los archivos de configuración (google-services.json, GoogleService-Info.plist)
   - Colócalos en las carpetas correspondientes

4. Ejecuta la aplicación:

```bash
flutter run
```

## Estructura del Proyecto

```
lib/
├── src/
│   ├── core/
│   │   ├── blocs/          # Cubits (estado)
│   │   ├── screens/        # Pantallas principales
│   │   ├── widgets/        # Widgets reutilizables
│   │   ├── theme/          # Tema y colores
│   │   └── router/         # Navegación
│   ├── data/
│   │   ├── models/         # Modelos de datos
│   │   ├── repositories/   # Repositorios Firebase
│   │   └── services/       # Servicios (notificaciones)
│   └── features/
│       └── auth/           # Autenticación
```

## Contribuir

Las contribuciones son bienvenidas. Por favor:

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/nueva-funcionalidad`)
3. Commit tus cambios (`git commit -m 'Agrega nueva funcionalidad'`)
4. Push a la rama (`git push origin feature/nueva-funcionalidad`)
5. Abre un Pull Request

## Licencia

Este proyecto está bajo la Licencia MIT.

## Contacto

Daniel Alejandro Urbina - [@DansPlaying](https://github.com/DansPlaying)

Link del proyecto: [https://github.com/DansPlaying/cycle-app](https://github.com/DansPlaying/cycle-app)
