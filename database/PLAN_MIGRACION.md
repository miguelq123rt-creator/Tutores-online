# Comparacion y plan de migracion SQL Server

## Alcance y precaucion

El esquema fuente es el de `tutoresonline` del archivo descargado. El destino es el esquema normalizado consumido por la aplicacion, en `TutoOnline`. Se asume que ambas bases estan en la misma instancia de SQL Server y que el destino ya existe con el esquema base actual o se crea con `script_mejorado.sql`.

El SQL original elimina `tutoresonline` si ya existe (`SINGLE_USER ... ROLLBACK IMMEDIATE` y `DROP DATABASE`). No usarlo para migrar ni volver a ejecutarlo en un servidor con datos.

## Equivalencias

| Origen `tutoresonline` | Destino `TutoOnline` | Tratamiento |
|---|---|---|
| `roles` | `Roles` + `Usuarios.id_rol` | Conserva Estudiante, Tutor y Administrador; `Usuarios.rol` se mantiene para compatibilidad con PHP. |
| `usuarios` | `Usuarios` | `id_usuario` se registra en `legacy_usuario_id`; nombre/apellido, hash, estado y fecha se conservan. |
| `estudiantes` | `Estudiantes` | El ID de destino es el ID del usuario; el ID académico original va en `legacy_estudiante_id`; se conservan programa y semestre. |
| `tutores` | `Tutores` + `TutorPerfiles` | El tutor de destino usa el ID del usuario; el ID original va en `legacy_tutor_id`; se conservan descripción, experiencia y estado. Se crea un perfil con precio/modalidad `NULL` porque esos datos no existen en el origen. |
| `materias` | `Materias` | Se conservan nombre, descripción, estado e ID original en `legacy_materia_id`. |
| `tutor_materia` | `TutorMaterias` | La relación N:M se conserva usando los IDs nuevos. También se agregan asociaciones faltantes que sean necesarias para reservas históricas. |
| `disponibilidad` | `Disponibilidad` | Tabla nueva con horarios e ID original. |
| `tutorias` | `Reservas` | Fecha y horas se guardan en `fecha_inicio`, `fecha` y `hora_fin`; estado/modalidad e ID original se conservan. |
| `resenas` | `Calificaciones` | Se vinculan por reserva; se conservan comentario completo, fecha, ID de reseña e ID de estudiante original. Una reseña que choque con una calificación ya existente queda informada en `MigracionIncidencias` y sigue en la base fuente. |
| `sesiones_recordadas` | `SesionesRecordadas` | Conserva selector, hash y expiración; no copia tokens en texto plano. |
| `archivos` | `Archivos` | Conserva metadata e ID original; los binarios siguen en su almacenamiento original, fuera de SQL. |

## ALTER y objetos nuevos

`migracion_tutoresonline_a_tutoonline.sql` amplía las tablas actuales sin borrar columnas: agrega la relación normalizada de roles; apellidos, estado, fechas y IDs de origen; datos académicos/de perfil; campos de fecha/hora/modalidad; y permite calificaciones largas y precios/modalidades no especificados. Crea `Disponibilidad`, `SesionesRecordadas`, `Archivos` y `MigracionIncidencias`, más índices de IDs heredados.

Los IDs de negocio nuevos no dependen de correos ni de los `IDENTITY` del origen. Las columnas `legacy_*_id` hacen auditable la correspondencia y evitan duplicar filas al volver a ejecutar el script. No se eliminan las tablas ni los datos del origen.

## Secuencia recomendada

1. Hacer y verificar backups de ambas bases; probar primero en una restauración de ensayo.
2. Confirmar que `tutoresonline` y `TutoOnline` están en la misma instancia. Si el destino no existe, crear una instalación completa con `script_mejorado.sql`; si ya existe con el esquema anterior, no reinstalarlo.
3. Pausar escrituras en el sistema antiguo durante la copia. Ejecutar `migracion_tutoresonline_a_tutoonline.sql` desde SSMS conectado a la instancia. El script aborta ante roles desconocidos, materias demasiado largas, reservas sin correspondencia o colisiones relevantes.
4. Revisar los conteos que devuelve el script y `dbo.MigracionIncidencias`. Verificar también cuentas activas/inactivas, perfiles, horarios, reservas, reseñas y archivos.
5. Desplegar el PHP actualizado apuntando a `TutoOnline`; hacer pruebas de registro, login, búsqueda, perfil, reservas y calificaciones.
6. Mantener `tutoresonline` intacta como respaldo y vía de reversión hasta aprobar la validación. Después de la migración inicial, no mantener escrituras simultáneas independientes: este script no replica actualizaciones/borrados posteriores. Para un corte gradual con ambas aplicaciones escribiendo, hace falta una estrategia adicional de sincronización/CDC y resolución de conflictos.

## Cambios compatibles en PHP

El registro obtiene `id_rol` desde `Roles`, el login deniega cuentas con `estado = 0`, y la actualización de un perfil ya no elimina las demás materias del tutor. Para tutores migrados sin precio o modalidad, la interfaz muestra “por definir” hasta que completen el perfil.

Los registros de Administrador se conservan en SQL, pero la aplicación actual no incluye panel ni flujo de autenticación de administrador; no desplegar esa capacidad hasta implementar autorización y pantallas específicas.
