# Tutores On-Line

## SQL Server: instalacion y migracion

- Instalacion nueva: ejecutar `database/script_mejorado.sql` en SSMS. Se detiene si `TutoOnline` ya existe.
- Migracion desde la base del esquema anterior: restaurar la base original `tutoresonline` en la misma instancia y ejecutar `database/migracion_tutoresonline_a_tutoonline.sql` sobre `TutoOnline`.
- No ejecutar el script original descargado para crear la base: contiene instrucciones `SINGLE_USER` y `DROP DATABASE`.
- Consultar `database/PLAN_MIGRACION.md` antes de migrar. El origen se conserva intacto; no borrar ni renombrar bases como parte de esta migracion.

La aplicacion PHP usa `TutoOnline`. Desplegar el codigo actualizado despues de aplicar la migracion, porque el registro requiere `Roles.id_rol` y el inicio de sesion respeta `Usuarios.estado`.
