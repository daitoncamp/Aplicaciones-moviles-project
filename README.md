# TaskFlow

TaskFlow es una app Flutter para que un estudiante organice sus actividades académicas y vea cuáles le faltan por entregar.

**Problema:** necesito organizar mis actividades académicas y saber cuáles me faltan por entregar.
**Usuario objetivo:** estudiante que planifica entregas semanales.

Qué hace hoy la app: consulta tareas desde una API pública de práctica, muestra lista y detalle, permite crear, editar el título, completar y eliminar tareas, busca y filtra, y recuerda un nombre de usuario en el dispositivo.

## Requisitos

- Flutter SDK con Dart `^3.13.7` (versión indicada en `pubspec.yaml`). Comprueba tu instalación con `flutter doctor`.
- Android SDK (se instala con Android Studio) para compilar en Android.
- Un emulador Android o un teléfono Android con depuración USB activada.
- Conexión a internet: la lista se carga desde una API pública.

## Instalación

Desde la raíz del proyecto (la carpeta que contiene `pubspec.yaml`):

```bash
git clone https://github.com/daitoncamp/aplicaciones-moviles-project.git
cd aplicaciones-moviles-project
flutter pub get
flutter devices      # confirma que ves tu emulador o teléfono
flutter run
```

No se necesitan claves, tokens ni archivos de configuración privados. El permiso de internet ya está declarado en `android/app/src/main/AndroidManifest.xml`.

## Arquitectura

```
View → ViewModel → Repository → TaskApiService → API
```

| Capa | Archivo | Responsabilidad |
|------|---------|-----------------|
| Vistas | `lib/features/tasks/presentation/*_screen.dart`, `task_card.dart`, `task_search_controls.dart` | Pantallas y widgets; solo leen el ViewModel y le piden acciones |
| ViewModel | `lib/features/tasks/presentation/tasks_view_model.dart` | Estado (`isLoading`, `isSaving`, `errorMessage`), búsqueda y filtros, operaciones CRUD |
| Repositorio | `lib/features/tasks/data/task_repository.dart` (contrato), `remote_task_repository.dart` (API), `local_task_repository.dart` (datos en memoria) | Entrega tareas al ViewModel y traduce errores a `TaskFailure` |
| Servicio | `lib/features/tasks/data/task_api_service.dart` | Peticiones HTTP con Dio |
| Modelo | `lib/features/tasks/domain/task.dart` | Clase `Task` y conversión desde JSON |
| Núcleo | `lib/core/` | Tema, `TaskFailure`, preferencias (`user_preferences.dart`) y pantalla de configuración |

**Por dónde empezar a leer:**
1. `lib/main.dart`: crea el repositorio y el `TasksViewModel` con Provider.
2. `lib/app/taskflow_app.dart`: define las rutas con `go_router`.
3. `task_list_screen.dart` → `task_detail_screen.dart` → `tasks_view_model.dart`.

Rutas: `/` lista, `/task/:id` detalle, `/new` formulario, `/settings` configuración.

Nota: `welcome_screen.dart` es una pantalla de bienvenida de una sesión anterior; actualmente no forma parte del flujo de navegación.

## API y limitaciones

- **URL base:** `https://jsonplaceholder.typicode.com` (API pública de práctica, sin autenticación).
- **Endpoints usados** (recurso `/todos`):

| Método | Ruta | Uso en la app |
|--------|------|---------------|
| GET | `/todos?userId=2` | Cargar la lista |
| POST | `/todos` | Crear tarea |
| PATCH | `/todos/:id` | Editar título |
| DELETE | `/todos/:id` | Eliminar tarea |

- **Campos JSON de la API:** `userId`, `id`, `title`, `completed`. TaskFlow guarda `completed` como `isCompleted`.
- **Campos solo de la app:** `description` y `priority` no existen en la API; se muestran como "Sin descripción (API)" y "Sin prioridad (API)" para las tareas que llegan de ella.
- **Los cambios son simulados:** JSONPlaceholder responde como si guardara, pero **no guarda nada de forma permanente**. Al actualizar o reiniciar la app, la lista vuelve a los datos originales.
- Marcar una tarea como completada es un cambio local en memoria.
- Las tareas creadas en la sesión no se envían con PATCH ni DELETE, porque el servidor nunca las almacenó.
- La fecha límite del formulario todavía no se guarda en la tarea.
- El nombre de usuario guardado en Configuración es una preferencia local del dispositivo, no una sesión autenticada.

## Verificación de calidad

Antes de entregar se ejecutan, desde la raíz del proyecto:

```bash
dart format lib test
flutter analyze
flutter test
```

Lista de verificación de flujos:

- [x] La app inicia y consulta la API
- [x] Lista y detalle muestran la tarea correcta
- [x] Crear, editar y eliminar muestran éxito o error
- [x] Reintentar recupera una carga fallida
- [x] Filtros y preferencias funcionan
- [x] `flutter analyze` y `flutter test` terminan bien

## Capturas

Las capturas están en `docs/capturas/`. La presentación escrita de la entrega final está en [`docs/entrega-final.md`](docs/entrega-final.md).

| Pantalla | Archivo |
|----------|---------|
| Lista de tareas | `docs/capturas/01-lista.png` |
| Detalle de una tarea | `docs/capturas/02-detalle.png` |
| Formulario de nueva tarea | `docs/capturas/03-formulario.png` |
| Manejo de errores (sin conexión) | `docs/capturas/04-error.png` |

![Lista](docs/capturas/01-lista.png)
![Detalle](docs/capturas/02-detalle.png)
![Formulario](docs/capturas/03-formulario.png)
![Error](docs/capturas/04-error.png)


---

# Historial de diseño por sesiones

Las secciones siguientes documentan cada etapa del desarrollo.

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
- Detalle: información completa y acciones de completar, editar título y eliminar.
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

Nota: estas rutas eran el requisito inicial. La API real elegida usa el recurso `/todos` (ver "API y limitaciones").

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
| Error | Mensaje comprensible del error (ver "Manejo de errores") y botón Reintentar | Apagar WiFi y datos del celular y pulsar Actualizar |

Reintentar: con el error en pantalla, volver a activar internet y pulsar **Reintentar**; la lista regresa sin reiniciar la app.

Vacío y error son distintos: una lista vacía es una respuesta válida de la API, y un error significa que no se pudo obtener la respuesta. Al actualizar, la marca local de "completada" se pierde porque se vuelve a leer el servidor.


## Formulario de tareas

La pantalla `Nueva tarea` (`/new`) se abre con el botón **Nueva tarea** de la lista.

- **Título:** obligatorio, mínimo 3 caracteres.
- **Descripción:** opcional, máximo 200 caracteres.
- **Prioridad:** Alta, Media o Baja (por defecto Media).
- **Fecha límite:** opcional, se elige con un selector de fecha.

Al pulsar **Guardar** con datos válidos, el formulario devuelve un borrador a la lista, que muestra un mensaje de confirmación. La lista envía la tarea con POST a la API (ver la sección de CRUD más abajo). **Cancelar** regresa sin mensaje.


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
