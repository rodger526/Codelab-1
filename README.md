# TaskFlow

AplicaciÃƒÂ³n de gestiÃƒÂ³n de tareas desarrollada con Flutter y Dart. Permite consultar, visualizar, crear, editar y eliminar tareas, ademÃƒÂ¡s de organizarlas mediante bÃƒÂºsqueda y filtros.

TaskFlow utiliza una arquitectura MVVM con Provider y Repository para separar la interfaz, la lÃƒÂ³gica de presentaciÃƒÂ³n y el acceso a los datos.

## 1. Alcance de TaskFlow

**Problema:** necesito organizar actividades acadÃƒÂ©micas y saber cuÃƒÂ¡les faltan.

**Usuario objetivo:** estudiante que planifica entregas semanales.

### Historias de usuario y criterios de aceptaciÃƒÂ³n

1. Como estudiante, quiero listar mis tareas para ver quÃƒÂ© debo hacer.  
   **Criterio:** la lista muestra tÃƒÂ­tulo, prioridad y estado de cada tarea.

2. Como estudiante, quiero abrir una tarea para leer su descripciÃƒÂ³n.  
   **Criterio:** al tocar una tarjeta aparece el detalle de la tarea elegida.

3. Como estudiante, quiero crear una tarea para registrar un pendiente.  
   **Criterio:** el formulario guarda una tarea vÃƒÂ¡lida y la lista la muestra.

4. Como estudiante, quiero editar una tarea para corregir sus datos.  
   **Criterio:** los cambios guardados aparecen en lista y detalle.

5. Como estudiante, quiero eliminar una tarea terminada para limpiar la lista.  
   **Criterio:** despuÃƒÂ©s de confirmar, la tarea desaparece de la lista.

### Modelo de datos

La entidad `Task` contiene:

| Campo | DescripciÃƒÂ³n |
|---|---|
| `id` | Identificador entero de la tarea. |
| `title` | TÃƒÂ­tulo de la tarea. |
| `description` | DescripciÃƒÂ³n de la tarea. |
| `priority` | Prioridad: Alta, Media o Baja. |
| `isCompleted` | Estado de finalizaciÃƒÂ³n. |
| `userId` | Identificador del usuario de prueba. |

### Pantallas

- **Lista:** tarjetas de tareas, bÃƒÂºsqueda, filtros y acciÃƒÂ³n para crear.
- **Detalle:** informaciÃƒÂ³n completa de la tarea y acciones para editar, eliminar o cambiar su estado.
- **Formulario:** campos de tÃƒÂ­tulo, descripciÃƒÂ³n, prioridad y estado.
- **ConfiguraciÃƒÂ³n:** permite modificar el nombre mostrado del usuario.

### Requisitos no funcionales

- La navegaciÃƒÂ³n debe presentar textos comprensibles.
- Un identificador inexistente debe mostrar un mensaje en vez de cerrar la aplicaciÃƒÂ³n.
- Las operaciones asÃƒÂ­ncronas deben mostrar estados de carga y error.
- La interfaz debe permitir identificar el estado de las tareas.

## 2. TecnologÃƒÂ­as utilizadas

- **Flutter:** desarrollo de la interfaz multiplataforma.
- **Dart:** lenguaje de programaciÃƒÂ³n.
- **Provider:** administraciÃƒÂ³n del estado y comunicaciÃƒÂ³n con los ViewModels.
- **GoRouter:** navegaciÃƒÂ³n entre pantallas.
- **Dio:** comunicaciÃƒÂ³n HTTP con la API.
- **SharedPreferences:** almacenamiento local de preferencias.
- **JSONPlaceholder:** API REST pÃƒÂºblica utilizada como fuente de datos de prueba.

## 3. Requisitos previos

Para instalar y ejecutar el proyecto necesitas:

- Flutter SDK instalado.
- Dart compatible con la versiÃƒÂ³n indicada en `pubspec.yaml`.
- Git.
- Visual Studio Code u otro editor compatible.
- ConexiÃƒÂ³n a Internet para consultar JSONPlaceholder.
- Un navegador compatible, emulador o dispositivo configurado.

Para comprobar las instalaciones:

```bash
flutter --version
dart --version
git --version
```

## 4. InstalaciÃƒÂ³n y ejecuciÃƒÂ³n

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

Ejecuta la aplicaciÃƒÂ³n:

```bash
flutter run
```

Para ejecutarla especÃƒÂ­ficamente en Microsoft Edge, si estÃƒÂ¡ disponible:

```bash
flutter run -d edge
```

## 5. API de tareas

### Fuente de datos

TaskFlow utiliza JSONPlaceholder, un servicio pÃƒÂºblico de datos de prueba.

- **URL base:** `https://jsonplaceholder.typicode.com`
- **Endpoint de consulta:** `/todos`
- **URL utilizada:** `https://jsonplaceholder.typicode.com/todos?userId=2`
- **MÃƒÂ©todo HTTP de consulta:** GET
- **ParÃƒÂ¡metro:** `userId=2`

Se seleccionÃƒÂ³ el usuario 2 para consultar las tareas de un usuario diferente al utilizado en el ejemplo inicial.

### Datos recibidos

Cada tarea obtenida desde la API contiene:

- `userId`: identificador del usuario.
- `id`: identificador de la tarea.
- `title`: tÃƒÂ­tulo de la tarea.
- `completed`: estado de finalizaciÃƒÂ³n.

El modelo `Task` convierte el campo remoto `completed` en la propiedad `isCompleted`.

Como la API no proporciona descripciÃƒÂ³n ni prioridad, TaskFlow asigna valores predeterminados:

- DescripciÃƒÂ³n: `Sin descripciÃƒÂ³n (API)`.
- Prioridad: `Sin prioridad (API)`.

Estos valores son generados por la aplicaciÃƒÂ³n y no provienen del servidor.

### Operaciones HTTP

El servicio `TaskApiService` implementa las siguientes operaciones:

| OperaciÃƒÂ³n | MÃƒÂ©todo | Endpoint |
|---|---|---|
| Consultar tareas | GET | `/todos?userId=2` |
| Crear tarea | POST | `/todos` |
| Actualizar tarea | PUT | `/todos/:id` |
| Eliminar tarea | DELETE | `/todos/:id` |

### Limitaciones de JSONPlaceholder

JSONPlaceholder es una API de prueba. Las operaciones de escritura simulan respuestas del servidor, pero no almacenan permanentemente los cambios.

TaskFlow administra los cambios realizados durante la ejecuciÃƒÂ³n mediante `RemoteTaskRepository`.

Por tanto:

- Las tareas obtenidas inicialmente proceden del servidor.
- Las operaciones de creaciÃƒÂ³n, actualizaciÃƒÂ³n y eliminaciÃƒÂ³n se simulan mediante los endpoints de prueba.
- Los cambios administrados en memoria pueden desaparecer al reiniciar la aplicaciÃƒÂ³n o volver a consultar la API.
- No existe una base de datos propia ni persistencia remota permanente de las tareas.

## 6. Arquitectura del proyecto

TaskFlow utiliza una arquitectura MVVM combinada con Repository.

El recorrido de los datos es:

1. `TaskApiService` realiza las solicitudes HTTP utilizando Dio.
2. `RemoteTaskRepository` administra el acceso a los datos y las operaciones sobre las tareas.
3. `Task.fromJson()` convierte las respuestas JSON en objetos `Task`.
4. `TasksViewModel` administra el estado de presentaciÃƒÂ³n y las acciones de las tareas mediante `ChangeNotifier`.
5. Provider permite que las pantallas observen los cambios y actualicen la interfaz.

### Estructura de carpetas

```text
lib/
Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ main.dart
Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ app/
Ã¢â€â€š   Ã¢â€â€Ã¢â€â‚¬Ã¢â€â‚¬ taskflow_app.dart
Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ core/
Ã¢â€â€š   Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ app_theme.dart
Ã¢â€â€š   Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ settings_screen.dart
Ã¢â€â€š   Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ task_failure.dart
Ã¢â€â€š   Ã¢â€â€Ã¢â€â‚¬Ã¢â€â‚¬ user_preferences.dart
Ã¢â€â€Ã¢â€â‚¬Ã¢â€â‚¬ features/
    Ã¢â€â€Ã¢â€â‚¬Ã¢â€â‚¬ tasks/
        Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ data/
        Ã¢â€â€š   Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ local_task_repository.dart
        Ã¢â€â€š   Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ remote_task_repository.dart
        Ã¢â€â€š   Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ task_api_service.dart
        Ã¢â€â€š   Ã¢â€â€Ã¢â€â‚¬Ã¢â€â‚¬ task_repository.dart
        Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ domain/
        Ã¢â€â€š   Ã¢â€â€Ã¢â€â‚¬Ã¢â€â‚¬ task.dart
        Ã¢â€â€Ã¢â€â‚¬Ã¢â€â‚¬ presentation/
            Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ tasks_view_model.dart
            Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ task_list_screen.dart
            Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ task_detail_screen.dart
            Ã¢â€Å“Ã¢â€â‚¬Ã¢â€â‚¬ task_form_screen.dart
            Ã¢â€â€Ã¢â€â‚¬Ã¢â€â‚¬ task_search_controls.dart
```

### Archivos principales

| Archivo | Responsabilidad |
|---|---|
| `main.dart` | InicializaciÃƒÂ³n e inyecciÃƒÂ³n de dependencias. |
| `taskflow_app.dart` | ConfiguraciÃƒÂ³n de la aplicaciÃƒÂ³n y rutas. |
| `task.dart` | Modelo de datos de las tareas. |
| `task_api_service.dart` | Solicitudes HTTP mediante Dio. |
| `remote_task_repository.dart` | AdministraciÃƒÂ³n de tareas mediante la API. |
| `task_repository.dart` | Contrato del repositorio. |
| `tasks_view_model.dart` | Estado y lÃƒÂ³gica de presentaciÃƒÂ³n. |
| `task_list_screen.dart` | Lista, bÃƒÂºsqueda y filtros. |
| `task_detail_screen.dart` | Detalle y acciones de una tarea. |
| `task_form_screen.dart` | Formulario para crear y editar. |
| `user_preferences.dart` | Preferencias locales del usuario. |
| `settings_screen.dart` | ConfiguraciÃƒÂ³n del nombre mostrado. |

## 7. Estados de carga, ÃƒÂ©xito, vacÃƒÂ­o y error

TaskFlow implementa estados explÃƒÂ­citos para mejorar la experiencia durante las consultas asÃƒÂ­ncronas.

### Estado de carga

Se muestra un indicador de progreso acompaÃƒÂ±ado del mensaje:

`Cargando tus tareas...`

Durante la carga se evita ejecutar solicitudes simultÃƒÂ¡neas mediante los controles correspondientes.

### Estado de ÃƒÂ©xito

Cuando la API devuelve tareas correctamente, se muestra un listado de tarjetas con tÃƒÂ­tulo, prioridad y estado.

### Estado vacÃƒÂ­o

Cuando la consulta finaliza correctamente, pero no existen tareas, se muestra:

`TodavÃƒÂ­a no hay tareas para mostrar.`

### Estado de error

Cuando ocurre un fallo durante la consulta, se presenta un mensaje comprensible y un botÃƒÂ³n **Reintentar** para volver a realizar la solicitud sin reiniciar la aplicaciÃƒÂ³n.

### ActualizaciÃƒÂ³n y recuperaciÃƒÂ³n

La aplicaciÃƒÂ³n incorpora:

- BotÃƒÂ³n de actualizaciÃƒÂ³n en la barra superior.
- `RefreshIndicator` para actualizar deslizando hacia abajo.
- AcciÃƒÂ³n de reintento despuÃƒÂ©s de un error.

## 8. GestiÃƒÂ³n de tareas

La aplicaciÃƒÂ³n permite:

- Consultar la lista de tareas.
- Abrir el detalle de una tarea.
- Crear tareas mediante un formulario.
- Editar tareas existentes.
- Eliminar tareas con confirmaciÃƒÂ³n.
- Marcar tareas como completadas o pendientes.

Las operaciones de escritura utilizan los endpoints de prueba de JSONPlaceholder. Debido a las limitaciones de este servicio, no representan persistencia permanente en un servidor.

## 9. Preferencias de usuario

TaskFlow utiliza el paquete `shared_preferences` para almacenar preferencias pequeÃƒÂ±as de manera local.

Actualmente permite:

- Guardar el nombre mostrado del usuario.
- Recuperar el nombre al iniciar nuevamente la aplicaciÃƒÂ³n.
- Modificar el nombre desde la pantalla ConfiguraciÃƒÂ³n.
- Mostrar un saludo personalizado en la pantalla principal.

La preferencia se almacena mediante la clave `user_name` utilizando `SharedPreferencesAsync`.

Esta funcionalidad no implementa autenticaciÃƒÂ³n ni almacena contraseÃƒÂ±as o tokens de sesiÃƒÂ³n.

## 10. BÃƒÂºsqueda y filtros de tareas

TaskFlow permite buscar tareas por tÃƒÂ­tulo y filtrar las tareas pendientes.

Actualmente incluye:

- BÃƒÂºsqueda por tÃƒÂ­tulo sin distinguir mayÃƒÂºsculas y minÃƒÂºsculas.
- Filtro para mostrar ÃƒÂºnicamente tareas pendientes.
- CombinaciÃƒÂ³n de bÃƒÂºsqueda y filtro de estado.
- BotÃƒÂ³n para limpiar los filtros y recuperar la lista completa.
- Mensaje cuando no existen resultados para los criterios seleccionados.
- Etiquetas accesibles para identificar el estado de las tareas.
- Tooltips en los botones de icono.

Los filtros se calculan a partir de la lista original almacenada en el ViewModel. No eliminan tareas del repositorio ni realizan consultas adicionales a la API al escribir en el buscador.

## 11. Pruebas y calidad del cÃƒÂ³digo

Para verificar el proyecto se utilizan las herramientas de anÃƒÂ¡lisis y pruebas de Flutter y Dart.

### Formatear el cÃƒÂ³digo

```bash
dart format lib test
```

### Analizar el cÃƒÂ³digo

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

Estas comprobaciones permiten revisar el formato, detectar problemas estÃƒÂ¡ticos, ejecutar las pruebas automatizadas y verificar los cambios antes de publicar.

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

### BÃƒÂºsqueda y filtros

![BÃƒÂºsqueda y filtros](docs/capturas/busqueda-filtros.png)

### ConfiguraciÃƒÂ³n

![ConfiguraciÃƒÂ³n](docs/capturas/configuracion.png)

### Evidencia adicional: filtro de tareas pendientes

![Filtro de tareas pendientes](docs/capturas/filtro-pendiente.png)

## 13. Repositorio

**Proyecto:** TaskFlow

**Repositorio:** https://github.com/rodger526/Codelab-1

**Rama principal:** `main`






