HEAD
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

# Aplicaciones-moviles-project
 3060d3181da83565d664e0be8cb72b9c2650b9a5







## Alcance de TaskFlow

Problema: necesito organizar mis actividades académicas y saber cuáles me faltan por entregar.
Usuario objetivo: estudiante que planifica entregas semanales.

### Historias de usuario y criterios de aceptación
1. Como estudiante, quiero listar mis tareas para ver qué debo hacer.
   Criterio: la lista muestra título, prioridad y estado de cada tarea.
2. Como estudiante, quiero abrir una tarea para leer su descripción.
   Criterio: al tocar una tarjeta aparece el detalle de la tarea elegida.
3. Como estudiante, quiero crear una tarea para registrar un pendiente.
   Criterio: el formulario guarda una tarea válida y la lista la muestra.
4. Como estudiante, quiero editar una tarea para corregir sus datos.
   Criterio: los cambios guardados aparecen en lista y detalle.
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
- Un id inexistente debe mostrar un mensaje en vez de cerrar la app.

### Contrato de API que necesitaremos
| Método | Ruta | Operación |
|--------|------|-----------|
| GET | /tasks | listar tareas |
| GET | /tasks/:id | consultar detalle |
| POST | /tasks | crear tarea |
| PATCH | /tasks/:id | actualizar tarea |
| DELETE | /tasks/:id | eliminar tarea |

La API concreta se elegirá después. Estas rutas son requisitos, no
direcciones de un servidor ya conectado.

## API de tareas

TaskFlow consulta las tareas con una petición HTTP GET a una API pública de práctica (JSONPlaceholder).

- URL exacta: `https://jsonplaceholder.typicode.com/todos?userId=2`
- Parámetro `userId`: filtra las tareas de un solo usuario. Está definido como constante en `TaskApiService` y se eligió el usuario 2.
- Campos que llegan de la API: `userId`, `id`, `title` y `completed`.
- Valores que TaskFlow completa por defecto: `description` = "Sin descripción (API)" y `priority` = "Sin prioridad (API)", porque la API no los entrega. `completed` se guarda como `isCompleted`.
- Marcar una tarea como completada es un cambio solo local, en memoria. La API de práctica no guarda cambios, así que al reiniciar la app vuelve al valor original.
- Flujo: `TaskApiService` (Dio, HTTP) → `RemoteTaskRepository` → `TasksViewModel` → pantallas con Provider.


## Estados de la lista

La lista de tareas distingue cuatro situaciones. Así se provoca cada una:

| Estado | Qué se ve | Cómo provocarlo |
|--------|-----------|-----------------|
| Carga | Indicador circular | Abrir la app o pulsar Actualizar; con red lenta se ve más tiempo |
| Éxito | Tarjetas de tareas del usuario 2 | Abrir la app con internet |
| Vacío | "Todavía no hay tareas para mostrar." y botón Actualizar | Cambiar temporalmente `userId` a 9999 en `TaskApiService` y reiniciar la app |
| Error | "No se pudieron cargar las tareas." y botón Reintentar | Apagar WiFi y datos del celular y pulsar Actualizar |

Reintentar: con el error en pantalla, volver a activar internet y pulsar **Reintentar**; la lista regresa sin reiniciar la app.

Vacío y error son distintos: una lista vacía es una respuesta válida de la API, y un error significa que no se pudo obtener la respuesta. Al actualizar, la marca local de "completada" se pierde porque se vuelve a leer el servidor.


## Formulario de tareas

La pantalla `Nueva tarea` (`/new`) se abre con el botón **Nueva tarea** de la lista.

- **Título:** obligatorio, mínimo 3 caracteres.
- **Descripción:** opcional, máximo 200 caracteres.
- **Prioridad:** Alta, Media o Baja (por defecto Media).
- **Fecha límite:** opcional, se elige con un selector de fecha.

Al pulsar **Guardar** con datos válidos, el formulario devuelve un borrador a la lista, que muestra un mensaje de confirmación. Todavía no se crea nada en la API: el envío con POST se conectará en la sesión 10. **Cancelar** regresa sin mensaje.


## Crear, editar y eliminar tareas (POST, PATCH y DELETE)

TaskFlow completa el CRUD contra JSONPlaceholder:

| Operación | Petición | Dónde se usa |
|-----------|----------|--------------|
| Crear | `POST /todos` | Botón **Nueva tarea** de la lista |
| Editar título | `PATCH /todos/:id` | Botón **Editar título** del detalle |
| Eliminar | `DELETE /todos/:id` | Botón **Eliminar tarea** del detalle, con confirmación |

- La API solo conoce `title`, `completed` y `userId`. La descripción y la prioridad se guardan solo en la app.
- Cada operación muestra un mensaje de éxito solo después de recibir la respuesta; si falla, se muestra un mensaje de error.
- **JSONPlaceholder simula las escrituras:** responde como si guardara, pero no persiste nada. Al recargar o reiniciar la app, la lista vuelve a los datos originales.
- Como la API responde siempre con el mismo id al crear, la app asigna el siguiente id libre para no duplicar tareas. Las tareas creadas en la sesión no se envían con PATCH/DELETE, porque el servidor nunca las almacenó.
- La fecha límite del formulario todavía no se guarda en la tarea.


## Manejo de errores

Los errores técnicos de la API se traducen a mensajes comprensibles (`TaskFailure`, en `lib/core/task_failure.dart`). La traducción se hace en `RemoteTaskRepository`; las pantallas nunca muestran el error técnico, que queda solo en la consola.

| Situación | Mensaje | Cómo provocarla |
|-----------|---------|-----------------|
| Sin conexión | "Revisa tu conexión a internet." | Apagar WiFi y datos del celular y pulsar Actualizar |
| Espera agotada | "El servidor tardó demasiado." | Conexión muy lenta: la petición supera los 10 segundos |
| Recurso inexistente | "No se encontró el recurso (HTTP 404)." | Cambiar temporalmente `/todos` por `/ruta-inexistente` en `TaskApiService` |
| Fallo del servidor | "El servidor tuvo un problema (HTTP 5xx)…" | Respuesta 5xx de la API |
| Otro código HTTP | "La API respondió con HTTP XXX." | Respuesta 4xx distinta de 404 |
| Datos inesperados | "La API devolvió datos inesperados." | Respuesta con un formato distinto al esperado |

- **Recuperación:** con el error en pantalla, restaurar la conexión (o la ruta) y pulsar **Reintentar**.
- **Sin envíos duplicados:** mientras se crea, edita o elimina una tarea (`isSaving`), se deshabilita **Nueva tarea**, **Editar título** y **Eliminar tarea**, y aparece una barra de progreso. No se reintenta automáticamente ningún POST, porque podría duplicar una creación.
- Para las pruebas de error se cambió temporalmente la ruta o la conexión; la ruta de prueba no quedó en el código.


## Pruebas

Las pruebas no usan internet: en lugar de `RemoteTaskRepository` utilizan `FakeTaskRepository` (`test/fake_task_repository.dart`), que guarda las tareas en memoria y permite provocar éxito, lista vacía, error y espera.

| Archivo | Qué comprueba |
|---------|---------------|
| `test/task_model_test.dart` | Conversión de JSON (`completed`, campos ausentes) y `copyWith` |
| `test/tasks_view_model_test.dart` | Carga, lista vacía, error, completar y crear/editar/eliminar |
| `test/task_widgets_test.dart` | Validación del formulario y estados de la lista (carga, vacío, error) |
| `test/widget_test.dart` | Detalle de una tarea y mensaje de error del ViewModel |

Para ejecutarlas: `flutter test`.


## Preferencias de usuario

Desde el icono de **Configuración** de la lista se abre una pantalla donde se escribe y guarda el nombre mostrado.

- Se guarda con `shared_preferences` (`SharedPreferencesAsync`) bajo la clave `user_name`; si todavía no hay nada guardado, se muestra "Estudiante".
- Es una **preferencia local y no sensible** de este dispositivo: **no es una sesión autenticada**. La API de práctica no exige autenticación, así que no se guarda ningún token ni contraseña.
- Para probarlo: escribir un nombre, pulsar **Guardar**, cerrar por completo la app y abrirla otra vez; la pantalla de configuración debe mostrar el nombre recordado. Hot Reload no sirve para esta prueba.


## Búsqueda y filtros

Sobre la lista hay controles para encontrar tareas sin volver a consultar la API:

- **Buscar por título:** compara el texto con el título sin distinguir mayúsculas.
- **Solo pendientes:** oculta las tareas completadas. Se puede combinar con la búsqueda.
- **Limpiar filtros:** borra el texto y el filtro, y vuelve a mostrar todas las tareas cargadas.
- Si ninguna tarea coincide, se muestra "No hay resultados para estos filtros." (distinto de "Todavía no hay tareas para mostrar.", que significa que la API no devolvió tareas).

Los filtros solo cambian qué se muestra (`visibleTasks`); la lista original del ViewModel no se modifica.

**Accesibilidad:** los botones con solo icono tienen `tooltip` (Actualizar tareas, Configuración) y el icono de estado de cada tarea tiene una etiqueta para lectores de pantalla ("Completada" o "Pendiente"). El estado nunca se indica solo con el color: también cambia el icono y el texto del detalle.
