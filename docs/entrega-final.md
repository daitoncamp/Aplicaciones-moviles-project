# Presentación escrita de TaskFlow

## 1. Proyecto
- Repositorio: https://github.com/daitoncamp/Aplicaciones-moviles-project
- APK: `app-release.apk` (generado con `flutter build apk --release`, ruta `build/app/outputs/flutter-apk/app-release.apk`), entregado como archivo adjunto junto con este documento.
- Problema que resuelve: organizar las actividades académicas y saber cuáles faltan por entregar. TaskFlow muestra las tareas del usuario, permite abrir su detalle, crear, editar el título, completar y eliminar tareas, y buscarlas o filtrarlas.
- Usuario objetivo: estudiante que planifica entregas semanales.
- Historial: el repositorio muestra al menos 16 commits del curso.

## 2. Resultado de la aplicación
![Listado remoto de tareas](capturas/01-lista.png)
![Detalle de una tarea](capturas/02-detalle.png)
![Formulario y validación](capturas/03-formulario.png)
![Error recuperable y Reintentar](capturas/04-error.png)

1. **Lista:** al abrir la app se cargan las tareas del usuario 2 desde la API y se pueden buscar por título o filtrar con "Solo pendientes".
2. **Detalle:** al tocar una tarjeta se abre la tarea elegida, con su estado y las acciones de completar, editar el título y eliminar.
3. **Formulario:** "Nueva tarea" pide título (mínimo 3 caracteres), descripción opcional, prioridad y fecha límite opcional, y valida antes de guardar.
4. **Error:** sin conexión a internet la lista muestra "Revisa tu conexión a internet." y el botón **Reintentar** recupera la carga al volver la red.

## 3. Cómo funciona
- Arquitectura: View → ViewModel → Repository → TaskApiService → API (Flutter, Provider, go_router y Dio).
- API y endpoint utilizado: JSONPlaceholder (`https://jsonplaceholder.typicode.com`): `GET /todos?userId=2` para listar, `POST /todos` para crear, `PATCH /todos/:id` para editar el título y `DELETE /todos/:id` para eliminar.
- Flujo comprobado: listar tareas, abrir el detalle, crear, editar y eliminar una tarea, provocar el error sin conexión y recuperarlo con Reintentar.
- Pruebas: `flutter analyze` termina con "No issues found!" y `flutter test` con "All tests passed!" (25 pruebas, sin usar internet).
- Limitación conocida: JSONPlaceholder simula las escrituras y no guarda nada de forma permanente, así que al actualizar o reiniciar la app la lista vuelve a los datos originales. La descripción y la prioridad solo existen en la app, y la fecha límite del formulario todavía no se guarda en la tarea.
