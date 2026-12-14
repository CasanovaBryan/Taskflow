# Presentación escrita de TaskFlow

## 1. Proyecto

- Repositorio: https://github.com/CasanovaBryan/Taskflow
- APK: `build/app/outputs/flutter-apk/app-release.apk` (compilado en modo
  release; 51,6 MB). Se entrega como archivo separado y no se versiona en Git.
- Problema que resuelve: TaskFlow ayuda a estudiantes a organizar entregas
  académicas, revisar sus pendientes y registrar nuevas tareas. La lista se
  consulta desde una API y permite buscar, filtrar y abrir el detalle.
- Usuario objetivo: estudiantes que planifican entregas y actividades
  académicas.
- Historial: `origin/main` muestra 16 commits del curso al preparar esta
  entrega.

## 2. Resultado de la aplicación

![Listado remoto de tareas](capturas/01-lista.png)

La lista muestra tareas remotas, su estado, búsqueda, filtro de pendientes y
el acceso al formulario.

![Detalle de una tarea](capturas/02-detalle.png)

El detalle presenta el título, la prioridad, el estado y las acciones para
actualizar o eliminar la tarea.

![Formulario y validación](capturas/03-formulario.png)

El formulario permite escribir título y descripción, elegir prioridad y
guardar una nueva tarea.

![Error recuperable y Reintentar](capturas/04-error.png)

Al fallar la conexión, la aplicación explica el problema y ofrece Reintentar.

Las capturas muestran la interfaz de Flutter en una vista web de tamaño móvil;
no contienen datos personales.

## 3. Cómo funciona

- Arquitectura: View → ViewModel → Repository → TaskApiService → API.
- API: `https://jsonplaceholder.typicode.com`. La lista usa
  `GET /todos?userId=1`; el detalle se busca en las tareas cargadas en memoria.
  Crear usa `POST /todos`, editar usa `PATCH /todos/:id` y eliminar usa
  `DELETE /todos/:id`.
- Flujo comprobado: consultar la lista, abrir el detalle y mostrar el estado
  recuperable de error de red con la opción Reintentar.
- Pruebas: `flutter analyze` finalizó sin incidencias y `flutter test` pasó
  las 16 pruebas.
- APK: `flutter build apk --release` finalizó correctamente. No se pudo instalar
  ni abrir en Android durante esta sesión porque no había un teléfono ni un
  emulador conectado.
- Limitación conocida: JSONPlaceholder simula las escrituras y no conserva los
  cambios; al volver a consultar la API, se recuperan los datos originales.
  La fecha límite opcional del formulario tampoco se guarda en el modelo ni en
  la API.
