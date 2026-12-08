## Alcance de TaskFlow

Problema: necesito organizar actividades académicas y saber cuáles faltan.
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
Lista: tarjetas de tareas y acción para crear.
Detalle: información completa y futuras acciones de editar o eliminar.
Formulario: campos de título, descripción y prioridad.

### Requisitos no funcionales
La navegación debe tener textos comprensibles.
Un id inexistente debe mostrar un mensaje en vez de cerrar la app.

### Contrato de API que necesitaremos
GET /tasks        listar tareas
GET /tasks/:id    consultar detalle
POST /tasks       crear tarea
PATCH /tasks/:id  actualizar tarea
DELETE /tasks/:id eliminar tarea

La API concreta se elegirá después. Estas rutas son requisitos, no
direcciones de un servidor ya conectado.

## API de tareas

### Objetivo

En la sesión 7 se integró una API REST pública a TaskFlow para obtener tareas mediante solicitudes HTTP. La aplicación conserva la arquitectura MVVM desarrollada anteriormente y utiliza Dio para la comunicación con el servidor.

### Fuente de datos

La API utilizada es JSONPlaceholder, un servicio público de datos de prueba.

- URL base: `https://jsonplaceholder.typicode.com`
- Endpoint: `GET /todos`
- URL de consulta: `https://jsonplaceholder.typicode.com/todos?userId=2`
- Método HTTP: `GET`
- Parámetro de consulta: `userId=2`

Se seleccionó el usuario 2 para realizar el trabajo autónomo y comprobar que TaskFlow puede consultar las tareas de un usuario diferente al utilizado en el ejemplo inicial.

### Datos recibidos

Cada tarea obtenida desde la API contiene los siguientes campos:

- `userId`: identificador del usuario.
- `id`: identificador de la tarea.
- `title`: título de la tarea.
- `completed`: estado de finalización.

El modelo `Task` convierte el campo remoto `completed` en la propiedad `isCompleted`.

Como la API no proporciona descripción ni prioridad, TaskFlow asigna los siguientes valores predeterminados:

- Descripción: `Sin descripción (API)`.
- Prioridad: `Sin prioridad (API)`.

Estos valores son generados por la aplicación y no provienen del servidor.

### Arquitectura utilizada

La consulta sigue el recorrido:

1. `TaskApiService` realiza la solicitud HTTP utilizando Dio.
2. `RemoteTaskRepository` obtiene los datos del servicio.
3. `Task.fromJson()` convierte la respuesta JSON en objetos `Task`.
4. `TasksViewModel` administra los datos y notifica los cambios mediante `ChangeNotifier`.
5. Provider permite actualizar la interfaz y mostrar las tareas en `TaskListScreen`.

### Funcionamiento del cambio de estado

La aplicación permite marcar tareas como completadas o pendientes desde la pantalla de detalle.

Actualmente, esta modificación se realiza únicamente en memoria mediante `RemoteTaskRepository.save()`.

Los cambios no se envían al servidor y desaparecen cuando la aplicación se reinicia y vuelve a consultar la API.

### Alcance de la sesión

La implementación incluye consultas HTTP asíncronas, conversión de JSON, separación de responsabilidades, estados básicos de carga y error y navegación entre lista y detalle.

No se implementan todavía operaciones remotas para crear, editar o eliminar tareas.

## Sesión 8: Estados de carga, éxito, vacío y error

### Objetivo

Mejorar la experiencia de usuario de TaskFlow mediante la implementación de estados explícitos durante las consultas asíncronas a la API REST.

La aplicación conserva la arquitectura MVVM, Provider, Dio y el repositorio remoto implementados en las sesiones anteriores.

### Estados implementados

**Estado de carga**

Se muestra un indicador de progreso acompañado del mensaje "Cargando tus tareas..." mientras se espera la respuesta del servidor. Durante este proceso se deshabilita el botón de actualización y se evita realizar solicitudes simultáneas.

**Estado de éxito**

Cuando la API devuelve tareas correctamente, se presenta un listado de tarjetas con el título, prioridad y estado de cada tarea. Se conserva la navegación hacia la pantalla de detalle.

**Estado vacío**

Cuando la consulta finaliza correctamente, pero no existen tareas disponibles, se muestra el mensaje "Todavía no hay tareas para mostrar." acompañado de un botón Actualizar.

**Estado de error**

Cuando ocurre un fallo durante la consulta, se muestra un mensaje comprensible para el usuario y un botón Reintentar que permite realizar nuevamente la solicitud sin reiniciar la aplicación.

### Actualización de tareas

Se incorporó un botón de actualización en la barra superior y un RefreshIndicator que permite consultar nuevamente los datos mediante el gesto de deslizar hacia abajo.

### Procedimiento de verificación

- Carga: limitar temporalmente la velocidad de conexión y realizar una nueva consulta.
- Éxito: consultar las tareas del usuario 2 con una conexión a internet disponible.
- Vacío: cambiar temporalmente el parámetro userId a 9999 y reiniciar la aplicación.
- Error: simular una pérdida de conexión mediante las herramientas de desarrollador del navegador.
- Reintento: restablecer la conexión y presionar el botón Reintentar sin reiniciar TaskFlow.
- Navegación: seleccionar una tarea y comprobar que se abre el detalle correspondiente.

### Fuente de datos

La aplicación utiliza el endpoint:

`https://jsonplaceholder.typicode.com/todos?userId=2`

El valor 9999 se utiliza exclusivamente para comprobar el estado vacío. La configuración final conserva el usuario 2.

### Arquitectura

TasksViewModel administra los estados de la consulta mediante ChangeNotifier. TaskListScreen utiliza context.watch para observar los cambios y context.read para ejecutar acciones de actualización y reintento.

El servicio HTTP, el modelo de datos y el repositorio mantienen sus responsabilidades independientes.

### Limitaciones actuales

Los cambios realizados al marcar una tarea como completada o pendiente se almacenan únicamente en memoria. Una nueva consulta al servidor puede recuperar el estado remoto original.

La persistencia remota será implementada en sesiones posteriores.


## Preferencias de usuario

TaskFlow utiliza el paquete `shared_preferences` para almacenar
preferencias pequeñas de manera local.

Actualmente permite:

- Guardar el nombre mostrado del usuario.
- Recuperar el nombre al iniciar nuevamente la aplicación.
- Modificar el nombre desde la pantalla Configuración.
- Mostrar un saludo personalizado en la pantalla principal.

La preferencia se almacena utilizando la clave `user_name`
mediante `SharedPreferencesAsync`.

Esta funcionalidad no implementa autenticación ni almacena
contraseñas o tokens de sesión.


## Búsqueda y filtros de tareas

TaskFlow permite buscar tareas por título y filtrar las tareas pendientes.

Actualmente incluye:

- Búsqueda por título sin distinguir mayúsculas y minúsculas.
- Filtro para mostrar únicamente tareas pendientes.
- Combinación de búsqueda y filtro de estado.
- Botón para limpiar los filtros y recuperar la lista completa.
- Mensaje cuando no existen resultados para los criterios seleccionados.
- Etiquetas accesibles para identificar el estado de las tareas.
- Tooltips en los botones de icono.

Los filtros se calculan a partir de la lista original almacenada
en el ViewModel. No eliminan tareas del repositorio ni realizan
consultas adicionales a la API al escribir en el buscador.
