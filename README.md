# TaskFlow

Aplicación de gestión de tareas desarrollada con Flutter y Dart. Permite consultar, visualizar, crear, editar y eliminar tareas, además de organizarlas mediante búsqueda y filtros.

TaskFlow utiliza una arquitectura MVVM con Provider y Repository para separar la interfaz, la lógica de presentación y el acceso a los datos.

## 1. Alcance de TaskFlow

**Problema:** necesito organizar actividades académicas y saber cuáles faltan.

**Usuario objetivo:** estudiante que planifica entregas semanales.

### Historias de usuario y criterios de aceptación

1. Como estudiante, quiero listar mis tareas para ver qué debo hacer.  
   **Criterio:** la lista muestra título, prioridad y estado de cada tarea.

2. Como estudiante, quiero abrir una tarea para leer su descripción.  
   **Criterio:** al tocar una tarjeta aparece el detalle de la tarea elegida.

3. Como estudiante, quiero crear una tarea para registrar un pendiente.  
   **Criterio:** el formulario guarda una tarea válida y la lista la muestra.

4. Como estudiante, quiero editar una tarea para corregir sus datos.  
   **Criterio:** los cambios guardados aparecen en lista y detalle.

5. Como estudiante, quiero eliminar una tarea terminada para limpiar la lista.  
   **Criterio:** después de confirmar, la tarea desaparece de la lista.

### Modelo de datos

La entidad `Task` contiene:

| Campo | Descripción |
|---|---|
| `id` | Identificador entero de la tarea. |
| `title` | Título de la tarea. |
| `description` | Descripción de la tarea. |
| `priority` | Prioridad: Alta, Media o Baja. |
| `isCompleted` | Estado de finalización. |
| `userId` | Identificador del usuario de prueba. |

### Pantallas

- **Lista:** tarjetas de tareas, búsqueda, filtros y acción para crear.
- **Detalle:** información completa de la tarea y acciones para editar, eliminar o cambiar su estado.
- **Formulario:** campos de título, descripción, prioridad y estado.
- **Configuración:** permite modificar el nombre mostrado del usuario.

### Requisitos no funcionales

- La navegación debe presentar textos comprensibles.
- Un identificador inexistente debe mostrar un mensaje en vez de cerrar la aplicación.
- Las operaciones asíncronas deben mostrar estados de carga y error.
- La interfaz debe permitir identificar el estado de las tareas.

## 2. Tecnologías utilizadas

- **Flutter:** desarrollo de la interfaz multiplataforma.
- **Dart:** lenguaje de programación.
- **Provider:** administración del estado y comunicación con los ViewModels.
- **GoRouter:** navegación entre pantallas.
- **Dio:** comunicación HTTP con la API.
- **SharedPreferences:** almacenamiento local de preferencias.
- **JSONPlaceholder:** API REST pública utilizada como fuente de datos de prueba.

## 3. Requisitos previos

Para instalar y ejecutar el proyecto necesitas:

- Flutter SDK instalado.
- Dart compatible con la versión indicada en `pubspec.yaml`.
- Git.
- Visual Studio Code u otro editor compatible.
- Conexión a Internet para consultar JSONPlaceholder.
- Un navegador compatible, emulador o dispositivo configurado.

Para comprobar las instalaciones:

```bash
flutter --version
dart --version
git --version
```

## 4. Instalación y ejecución

Clona el repositorio:

```bash
git clone https://github.com/rodger526/Codelab-1.git
```

Entra en la carpeta:

```bash
cd Codelab-1
```

Instala las dependencias:

```bash
flutter pub get
```

Comprueba los dispositivos disponibles:

```bash
flutter devices
```

Ejecuta la aplicación:

```bash
flutter run
```

Para ejecutarla específicamente en Microsoft Edge, si está disponible:

```bash
flutter run -d edge
```

## 5. API de tareas

### Fuente de datos

TaskFlow utiliza JSONPlaceholder, un servicio público de datos de prueba.

- **URL base:** `https://jsonplaceholder.typicode.com`
- **Endpoint de consulta:** `/todos`
- **URL utilizada:** `https://jsonplaceholder.typicode.com/todos?userId=2`
- **Método HTTP de consulta:** GET
- **Parámetro:** `userId=2`

Se seleccionó el usuario 2 para consultar las tareas de un usuario diferente al utilizado en el ejemplo inicial.

### Datos recibidos

Cada tarea obtenida desde la API contiene:

- `userId`: identificador del usuario.
- `id`: identificador de la tarea.
- `title`: título de la tarea.
- `completed`: estado de finalización.

El modelo `Task` convierte el campo remoto `completed` en la propiedad `isCompleted`.

Como la API no proporciona descripción ni prioridad, TaskFlow asigna valores predeterminados:

- Descripción: `Sin descripción (API)`.
- Prioridad: `Sin prioridad (API)`.

Estos valores son generados por la aplicación y no provienen del servidor.

### Operaciones HTTP

El servicio `TaskApiService` implementa las siguientes operaciones:

| Operación | Método | Endpoint |
|---|---|---|
| Consultar tareas | GET | `/todos?userId=2` |
| Crear tarea | POST | `/todos` |
| Actualizar tarea | PUT | `/todos/:id` |
| Eliminar tarea | DELETE | `/todos/:id` |

### Limitaciones de JSONPlaceholder

JSONPlaceholder es una API de prueba. Las operaciones de escritura simulan respuestas del servidor, pero no almacenan permanentemente los cambios.

TaskFlow administra los cambios realizados durante la ejecución mediante `RemoteTaskRepository`.

Por tanto:

- Las tareas obtenidas inicialmente proceden del servidor.
- Las operaciones de creación, actualización y eliminación se simulan mediante los endpoints de prueba.
- Los cambios administrados en memoria pueden desaparecer al reiniciar la aplicación o volver a consultar la API.
- No existe una base de datos propia ni persistencia remota permanente de las tareas.

## 6. Arquitectura del proyecto

TaskFlow utiliza una arquitectura MVVM combinada con Repository.

El recorrido de los datos es:

1. `TaskApiService` realiza las solicitudes HTTP utilizando Dio.
2. `RemoteTaskRepository` administra el acceso a los datos y las operaciones sobre las tareas.
3. `Task.fromJson()` convierte las respuestas JSON en objetos `Task`.
4. `TasksViewModel` administra el estado de presentación y las acciones de las tareas mediante `ChangeNotifier`.
5. Provider permite que las pantallas observen los cambios y actualicen la interfaz.

### Estructura de carpetas

```text
lib/
├── main.dart
├── app/
│   └── taskflow_app.dart
├── core/
│   ├── app_theme.dart
│   ├── settings_screen.dart
│   ├── task_failure.dart
│   └── user_preferences.dart
└── features/
    └── tasks/
        ├── data/
        │   ├── local_task_repository.dart
        │   ├── remote_task_repository.dart
        │   ├── task_api_service.dart
        │   └── task_repository.dart
        ├── domain/
        │   └── task.dart
        └── presentation/
            ├── tasks_view_model.dart
            ├── task_list_screen.dart
            ├── task_detail_screen.dart
            ├── task_form_screen.dart
            └── task_search_controls.dart
```

### Archivos principales

| Archivo | Responsabilidad |
|---|---|
| `main.dart` | Inicialización e inyección de dependencias. |
| `taskflow_app.dart` | Configuración de la aplicación y rutas. |
| `task.dart` | Modelo de datos de las tareas. |
| `task_api_service.dart` | Solicitudes HTTP mediante Dio. |
| `remote_task_repository.dart` | Administración de tareas mediante la API. |
| `task_repository.dart` | Contrato del repositorio. |
| `tasks_view_model.dart` | Estado y lógica de presentación. |
| `task_list_screen.dart` | Lista, búsqueda y filtros. |
| `task_detail_screen.dart` | Detalle y acciones de una tarea. |
| `task_form_screen.dart` | Formulario para crear y editar. |
| `user_preferences.dart` | Preferencias locales del usuario. |
| `settings_screen.dart` | Configuración del nombre mostrado. |

## 7. Estados de carga, éxito, vacío y error

TaskFlow implementa estados explícitos para mejorar la experiencia durante las consultas asíncronas.

### Estado de carga

Se muestra un indicador de progreso acompañado del mensaje:

`Cargando tus tareas...`

Durante la carga se evita ejecutar solicitudes simultáneas mediante los controles correspondientes.

### Estado de éxito

Cuando la API devuelve tareas correctamente, se muestra un listado de tarjetas con título, prioridad y estado.

### Estado vacío

Cuando la consulta finaliza correctamente, pero no existen tareas, se muestra:

`Todavía no hay tareas para mostrar.`

### Estado de error

Cuando ocurre un fallo durante la consulta, se presenta un mensaje comprensible y un botón **Reintentar** para volver a realizar la solicitud sin reiniciar la aplicación.

### Actualización y recuperación

La aplicación incorpora:

- Botón de actualización en la barra superior.
- `RefreshIndicator` para actualizar deslizando hacia abajo.
- Acción de reintento después de un error.

## 8. Gestión de tareas

La aplicación permite:

- Consultar la lista de tareas.
- Abrir el detalle de una tarea.
- Crear tareas mediante un formulario.
- Editar tareas existentes.
- Eliminar tareas con confirmación.
- Marcar tareas como completadas o pendientes.

Las operaciones de escritura utilizan los endpoints de prueba de JSONPlaceholder. Debido a las limitaciones de este servicio, no representan persistencia permanente en un servidor.

## 9. Preferencias de usuario

TaskFlow utiliza el paquete `shared_preferences` para almacenar preferencias pequeñas de manera local.

Actualmente permite:

- Guardar el nombre mostrado del usuario.
- Recuperar el nombre al iniciar nuevamente la aplicación.
- Modificar el nombre desde la pantalla Configuración.
- Mostrar un saludo personalizado en la pantalla principal.

La preferencia se almacena mediante la clave `user_name` utilizando `SharedPreferencesAsync`.

Esta funcionalidad no implementa autenticación ni almacena contraseñas o tokens de sesión.

## 10. Búsqueda y filtros de tareas

TaskFlow permite buscar tareas por título y filtrar las tareas pendientes.

Actualmente incluye:

- Búsqueda por título sin distinguir mayúsculas y minúsculas.
- Filtro para mostrar únicamente tareas pendientes.
- Combinación de búsqueda y filtro de estado.
- Botón para limpiar los filtros y recuperar la lista completa.
- Mensaje cuando no existen resultados para los criterios seleccionados.
- Etiquetas accesibles para identificar el estado de las tareas.
- Tooltips en los botones de icono.

Los filtros se calculan a partir de la lista original almacenada en el ViewModel. No eliminan tareas del repositorio ni realizan consultas adicionales a la API al escribir en el buscador.

## 11. Pruebas y calidad del código

Para verificar el proyecto se utilizan las herramientas de análisis y pruebas de Flutter y Dart.

### Formatear el código

```bash
dart format lib test
```

### Analizar el código

```bash
flutter analyze
```

### Ejecutar las pruebas

```bash
flutter test
```

### Verificar los cambios de Git

```bash
git diff --check
git status
```

Estas comprobaciones permiten revisar el formato, detectar problemas estáticos, ejecutar las pruebas automatizadas y verificar los cambios antes de publicar.

## 12. Evidencias de funcionamiento

Las siguientes capturas documentan las principales funcionalidades de TaskFlow.

### Lista de tareas

![Lista de tareas](docs/capturas/lista-tareas.png)

### Detalle de tarea

![Detalle de tarea](docs/capturas/detalle-tarea.png)

### Formulario de tarea

![Formulario de tarea](docs/capturas/formulario-tarea.png)

### Manejo de errores

![Manejo de errores](docs/capturas/manejo-errores.png)

### Búsqueda y filtros

![Búsqueda y filtros](docs/capturas/busqueda-filtros.png)

### Configuración

![Configuración](docs/capturas/configuracion.png)

### Evidencia adicional: filtro de tareas pendientes

![Filtro de tareas pendientes](docs/capturas/filtro-pendiente.png)

## 13. Repositorio

**Proyecto:** TaskFlow

**Repositorio:** https://github.com/rodger526/Codelab-1

**Rama principal:** `main`

