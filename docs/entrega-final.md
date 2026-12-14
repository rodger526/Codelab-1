# Presentación escrita de TaskFlow

## 1. Proyecto

- **Nombre:** TaskFlow.
- **Repositorio:** https://github.com/rodger526/Codelab-1
- **APK:** `build/app/outputs/flutter-apk/app-release.apk`.
- **Problema que resuelve:** TaskFlow permite organizar y consultar tareas desde una aplicación móvil.
- **Usuario objetivo:** Personas que necesitan administrar sus tareas personales desde Android.

## 2. Resultado de la aplicación

### Listado de tareas

![Listado de tareas](capturas/01-lista.png)

### Detalle de una tarea

![Detalle de tarea](capturas/02-detalle.png)

### Formulario

![Formulario de tarea](capturas/03-formulario.png)

### Manejo de errores

![Manejo de errores](capturas/04-error.png)

## 3. Cómo funciona

### Arquitectura

El proyecto utiliza MVVM y Repository:

**View → ViewModel → Repository → TaskApiService → API**

- **View:** presenta las pantallas.
- **ViewModel:** administra el estado de la interfaz.
- **Repository:** separa el acceso a los datos.
- **TaskApiService:** realiza solicitudes HTTP mediante Dio.
- **API:** proporciona los datos remotos.

### API utilizada

Se utiliza JSONPlaceholder como servicio REST de prueba.

- **GET `/todos?userId=2`:** obtiene las tareas.
- **POST `/todos`:** simula la creación.
- **PUT `/todos/:id`:** simula la actualización.
- **DELETE `/todos/:id`:** simula la eliminación.

Las solicitudes HTTP se gestionan desde la capa de datos y no directamente desde los widgets.

### Pruebas y calidad

- `dart format lib test`: formato verificado.
- `flutter analyze`: sin problemas reportados.
- `flutter test`: pruebas automatizadas completadas.
- `flutter build apk --release`: compilación completada.
- `flutter install --release`: instalación en Android 13 completada.

La aplicación se abrió en el dispositivo y se comprobaron manualmente sus principales funcionalidades.

### Limitaciones conocidas

JSONPlaceholder es un servicio de demostración. Las operaciones POST, PUT y DELETE simulan escrituras, pero no persisten los cambios en el servidor.

La aplicación requiere conexión a Internet para consultar el servicio remoto.

## 4. Entrega

El código fuente y la documentación se encuentran en el repositorio indicado. El APK Release se entrega como archivo independiente.

El historial de GitHub debe mostrar al menos 16 commits correspondientes al trabajo realizado durante el curso.
