# taskflow

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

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

### Pantallas previstas

- Lista: tarjetas de tareas y acción para crear.
- Detalle: información completa y futuras acciones de editar o eliminar.
- Formulario: campos de título, descripción y prioridad.

### Requisitos no funcionales

- La navegación debe tener textos comprensibles.
- Un id inexistente debe mostrar un mensaje en lugar de cerrar la app.

### Contrato de API que necesitaremos

- `GET /tasks`: listar tareas.
- `GET /tasks/:id`: consultar detalle.
- `POST /tasks`: crear tarea.
- `PATCH /tasks/:id`: actualizar tarea.
- `DELETE /tasks/:id`: eliminar tarea.

La API concreta se elegirá después. Estas rutas son requisitos, no direcciones
de un servidor ya conectado.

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
