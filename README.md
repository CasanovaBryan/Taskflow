# TaskFlow

TaskFlow ayuda a estudiantes a organizar entregas académicas: permite consultar
tareas, abrir su detalle, crear tareas, editar su título, cambiar su estado y
eliminarlas. También incluye búsqueda, filtro de pendientes y una preferencia
local para el nombre.

## Requisitos

- Flutter SDK con Dart `3.13.7` o posterior, según `pubspec.yaml`.
- Android SDK para ejecutar en Android.
- Un emulador o teléfono; se necesita conexión a internet para consultar la API.

## Instalación y ejecución

Desde la raíz del repositorio:

```sh
flutter pub get
flutter run
```

Para comprobar formato, análisis estático y pruebas:

```sh
dart format lib test
flutter analyze
flutter test
```

## Arquitectura

La app separa presentación y acceso a datos:

`View → TasksViewModel → TaskRepository → TaskApiService → JSONPlaceholder`

- `lib/main.dart`: crea el repositorio remoto y carga las tareas al iniciar.
- `lib/app/taskflow_app.dart`: configura tema y rutas (`/`, `/task/:id`,
  `/new` y `/settings`).
- `lib/features/tasks/presentation/`: lista, detalle, formulario, búsqueda y
  estado de presentación.
- `lib/features/tasks/domain/task.dart`: modelo y conversión JSON de `Task`.
- `lib/features/tasks/data/`: contrato del repositorio, implementación remota,
  servicio HTTP y repositorio local usado por pruebas y previsualizaciones.
- `lib/core/`: errores de dominio, tema, configuración y preferencias locales.
- `test/`: pruebas del modelo, pantallas, ViewModel, preferencias y errores.

## API y limitaciones

La API base es `https://jsonplaceholder.typicode.com`; la app consulta
`GET /todos?userId=1`. El JSON remoto aporta `id`, `title`, `completed` y
`userId`; `completed` se mapea a `isCompleted`. La app asigna valores
predeterminados a `description` y `priority`, campos que la API no proporciona.

Crear, editar y eliminar usan `POST /todos`, `PATCH /todos/:id` y
`DELETE /todos/:id`. JSONPlaceholder simula las escrituras y no conserva los
cambios: al reiniciar o volver a consultar la lista, se reciben los datos
originales. La edición disponible actualmente cambia el título; la fecha límite
opcional del formulario no se guarda en el modelo ni en la API.

## Pruebas

Ejecuta `flutter analyze` y `flutter test` desde la raíz. Las pruebas actuales
cubren el modelo, la lógica del ViewModel, widgets, formulario, preferencias y
errores. La guía para revisar los estados de carga y reintento está en
[Evidencia manual](#evidencia-manual).

## Capturas

No hay capturas de las pantallas de la app en el repositorio todavía. Al
añadirlas, guárdalas en `screenshots/` y enlaza aquí la lista, el detalle, el
formulario y el estado de error/reintento. Los iconos de plataforma no son
capturas de la interfaz.

## Recursos oficiales de Flutter

### Guías y documentación

Para seguir aprendiendo sobre Flutter, consulta estos recursos oficiales:

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Alcance de TaskFlow

Problema: necesito organizar actividades académicas y saber cuáles faltan.
Usuario objetivo: estudiante que planifica entregas semanales.

### Historias de usuario y criterios de aceptación

1. Como estudiante, quiero listar mis tareas para ver qué debo hacer.
   Criterio: la lista muestra el título, la prioridad y el estado de cada tarea.
2. Como estudiante, quiero abrir una tarea para leer su descripción.
   Criterio: al tocar una tarjeta aparece el detalle de la tarea elegida.
3. Como estudiante, quiero crear una tarea para registrar un pendiente.
   Criterio: el formulario guarda una tarea válida y la lista la muestra.
4. Como estudiante, quiero editar una tarea para corregir sus datos.
   Criterio: los cambios guardados aparecen en la lista y el detalle.
5. Como estudiante, quiero eliminar una tarea terminada para limpiar la lista.
   Criterio: después de confirmar, la tarea desaparece de la lista.

### Modelo de datos

Task: id (entero único), title (texto), description (texto),
priority (Alta, Media o Baja), isCompleted (verdadero/falso),
userId (entero que identifica al usuario de prueba).

### Pantallas implementadas

- Lista: tarjetas de tareas, búsqueda, filtro y acción para crear.
- Detalle: información completa, estado, edición de título y eliminación.
- Formulario: título, descripción, prioridad y fecha límite opcional.
- Configuración: guarda localmente el nombre mostrado.

### Requisitos no funcionales

- La navegación debe tener textos comprensibles.
- Un id inexistente debe mostrar un mensaje en lugar de cerrar la app.

### Operaciones de API

- La lista y el detalle se basan en `GET /todos?userId=1`; el detalle se busca
  en las tareas cargadas en memoria.
- `POST /todos`: crear tarea.
- `PATCH /todos/:id`: actualizar tarea.
- `DELETE /todos/:id`: eliminar tarea.

## API de tareas

- Fuente: JSONPlaceholder, `https://jsonplaceholder.typicode.com`.
- Endpoint: `GET /todos`.
- Filtro configurado: `userId=1`.
- Campos recibidos: `id`, `title`, `completed` y `userId`.
- `completed` se convierte a `isCompleted`.
- Los campos `description` y `priority` no existen en la API y TaskFlow les
  asigna respectivamente `Sin descripción (API)` y `Sin prioridad (API)`.
- Marcar una tarea como completada modifica únicamente una copia en memoria.
  Reiniciar la app vuelve a cargar los datos originales desde la API.

## Estados de carga de la sesión 8

- **Carga:** se muestra un indicador mientras `loadTasks()` consulta la API.
- **Éxito:** una respuesta con tareas dibuja una tarjeta por cada tarea.
- **Vacío:** una respuesta válida sin elementos muestra
  "Todavía no hay tareas para mostrar." y permite actualizar.
- **Error:** una falla de red, servidor o formato muestra el mensaje
  "No se pudieron cargar las tareas." junto al botón "Reintentar".

### Evidencia manual

1. Con internet disponible, confirmar que aparece el indicador y luego las tareas
   remotas. Abrir una tarea y verificar que conserva su identificador y título.
2. Para provocar un error, desactivar la conexión del emulador, pulsar
   "Actualizar" y observar el botón "Reintentar". Reactivar la conexión y
   pulsar "Reintentar" para recuperar el listado sin reiniciar la aplicación.
3. Para provocar el vacío, cambiar temporalmente `TaskApiService.userId` a
   `9999`, reiniciar la aplicación y comprobar el mensaje de respuesta vacía.
   Restaurar `userId` a `1` al finalizar.

## CRUD y persistencia simulada

TaskFlow crea, actualiza y elimina tareas mediante `POST /todos`, `PATCH /todos/:id`
y `DELETE /todos/:id` en JSONPlaceholder. Los cambios se reflejan en la lista
después de recibir una respuesta correcta.

JSONPlaceholder simula estas escrituras y no conserva los cambios: al reiniciar la
aplicación o volver a consultar `/todos`, reaparecen los datos originales remotos.

## Preferencia local

El nombre mostrado se guarda localmente con `shared_preferences` usando la clave
`user_name` y se recupera al abrir Configuración. Es una preferencia pequeña del
dispositivo, no una sesión autenticada ni una credencial; no se deben guardar
contraseñas ni tokens aquí.

## Búsqueda y filtros

La lista permite buscar tareas por título sin distinguir mayúsculas y filtrar
para mostrar solo las pendientes. Los resultados se calculan desde las tareas
cargadas, sin modificar los datos del repositorio; **Limpiar filtros** recupera
la lista completa. Si una búsqueda o filtro no coincide con ninguna tarea, se
muestra un mensaje distinto del estado vacío de la API.
