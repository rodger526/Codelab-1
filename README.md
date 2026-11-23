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