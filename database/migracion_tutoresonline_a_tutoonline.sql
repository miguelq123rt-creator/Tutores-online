/*
    Migracion aditiva de dbo.* en [tutoresonline] a dbo.* en [TutoOnline].

    Requisitos:
    - Ejecutar en una instancia que tenga ambas bases de datos.
    - TutoOnline debe tener primero el esquema base de database/script.sql.
    - Realizar backup y pausar escrituras en TutoresOnline durante la copia.
    - Este script no elimina ni modifica datos de la base de origen.
    - Una repeticion no vuelve a insertar filas ya migradas; no sincroniza cambios
      posteriores del origen con el destino.
*/

USE [TutoOnline];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO

IF DB_ID(N'tutoresonline') IS NULL
    THROW 50100, 'No se encuentra la base de origen tutoresonline en esta instancia.', 1;
IF OBJECT_ID(N'dbo.Usuarios', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Estudiantes', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Tutores', N'U') IS NULL
   OR OBJECT_ID(N'dbo.TutorPerfiles', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Materias', N'U') IS NULL
   OR OBJECT_ID(N'dbo.TutorMaterias', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Reservas', N'U') IS NULL
   OR OBJECT_ID(N'dbo.Calificaciones', N'U') IS NULL
    THROW 50101, 'Falta el esquema base de TutoOnline. Ejecute database/script.sql en una base nueva.', 1;
IF OBJECT_ID(N'tutoresonline.dbo.usuarios', N'U') IS NULL
   OR OBJECT_ID(N'tutoresonline.dbo.roles', N'U') IS NULL
   OR OBJECT_ID(N'tutoresonline.dbo.estudiantes', N'U') IS NULL
   OR OBJECT_ID(N'tutoresonline.dbo.tutores', N'U') IS NULL
   OR OBJECT_ID(N'tutoresonline.dbo.materias', N'U') IS NULL
   OR OBJECT_ID(N'tutoresonline.dbo.tutor_materia', N'U') IS NULL
   OR OBJECT_ID(N'tutoresonline.dbo.disponibilidad', N'U') IS NULL
   OR OBJECT_ID(N'tutoresonline.dbo.tutorias', N'U') IS NULL
   OR OBJECT_ID(N'tutoresonline.dbo.resenas', N'U') IS NULL
   OR OBJECT_ID(N'tutoresonline.dbo.sesiones_recordadas', N'U') IS NULL
   OR OBJECT_ID(N'tutoresonline.dbo.archivos', N'U') IS NULL
    THROW 50102, 'La base de origen no coincide con el esquema tutoresonline esperado.', 1;
GO

SET XACT_ABORT ON;
GO

IF OBJECT_ID(N'dbo.Roles', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Roles (
        id_rol TINYINT IDENTITY(1, 1) NOT NULL,
        nombre VARCHAR(20) NOT NULL,
        descripcion NVARCHAR(150) NULL,
        CONSTRAINT PK_Roles PRIMARY KEY CLUSTERED (id_rol),
        CONSTRAINT UQ_Roles_Nombre UNIQUE (nombre),
        CONSTRAINT UQ_Roles_Id_Nombre UNIQUE (id_rol, nombre)
    );
END;
GO

IF COL_LENGTH(N'dbo.Usuarios', N'id_rol') IS NULL
    ALTER TABLE dbo.Usuarios ADD id_rol TINYINT NULL;
IF COL_LENGTH(N'dbo.Usuarios', N'apellido') IS NULL
    ALTER TABLE dbo.Usuarios ADD apellido NVARCHAR(100) NOT NULL
        CONSTRAINT DF_Usuarios_Apellido DEFAULT (N'') WITH VALUES;
IF COL_LENGTH(N'dbo.Usuarios', N'estado') IS NULL
    ALTER TABLE dbo.Usuarios ADD estado BIT NOT NULL
        CONSTRAINT DF_Usuarios_Estado DEFAULT (1) WITH VALUES;
IF COL_LENGTH(N'dbo.Usuarios', N'fecha_registro') IS NULL
    ALTER TABLE dbo.Usuarios ADD fecha_registro DATETIME2(0) NOT NULL
        CONSTRAINT DF_Usuarios_FechaRegistro DEFAULT (SYSDATETIME()) WITH VALUES;
IF COL_LENGTH(N'dbo.Usuarios', N'legacy_usuario_id') IS NULL
    ALTER TABLE dbo.Usuarios ADD legacy_usuario_id INT NULL;
GO

IF COL_LENGTH(N'dbo.Estudiantes', N'programa_academico') IS NULL
    ALTER TABLE dbo.Estudiantes ADD programa_academico NVARCHAR(150) NULL;
IF COL_LENGTH(N'dbo.Estudiantes', N'semestre') IS NULL
    ALTER TABLE dbo.Estudiantes ADD semestre INT NULL;
IF COL_LENGTH(N'dbo.Estudiantes', N'legacy_estudiante_id') IS NULL
    ALTER TABLE dbo.Estudiantes ADD legacy_estudiante_id INT NULL;
GO

IF COL_LENGTH(N'dbo.Tutores', N'descripcion') IS NULL
    ALTER TABLE dbo.Tutores ADD descripcion NVARCHAR(MAX) NULL;
IF COL_LENGTH(N'dbo.Tutores', N'experiencia') IS NULL
    ALTER TABLE dbo.Tutores ADD experiencia INT NOT NULL
        CONSTRAINT DF_Tutores_Experiencia DEFAULT (0) WITH VALUES;
IF COL_LENGTH(N'dbo.Tutores', N'estado') IS NULL
    ALTER TABLE dbo.Tutores ADD estado BIT NOT NULL
        CONSTRAINT DF_Tutores_Estado DEFAULT (1) WITH VALUES;
IF COL_LENGTH(N'dbo.Tutores', N'legacy_tutor_id') IS NULL
    ALTER TABLE dbo.Tutores ADD legacy_tutor_id INT NULL;
GO

IF COL_LENGTH(N'dbo.Materias', N'descripcion') IS NULL
    ALTER TABLE dbo.Materias ADD descripcion NVARCHAR(MAX) NULL;
IF COL_LENGTH(N'dbo.Materias', N'estado') IS NULL
    ALTER TABLE dbo.Materias ADD estado BIT NOT NULL
        CONSTRAINT DF_Materias_Estado DEFAULT (1) WITH VALUES;
IF COL_LENGTH(N'dbo.Materias', N'legacy_materia_id') IS NULL
    ALTER TABLE dbo.Materias ADD legacy_materia_id INT NULL;
GO

IF COL_LENGTH(N'dbo.TutorPerfiles', N'precio_hora') IS NOT NULL
    ALTER TABLE dbo.TutorPerfiles ALTER COLUMN precio_hora DECIMAL(10, 2) NULL;
IF COL_LENGTH(N'dbo.TutorPerfiles', N'modalidad') IS NOT NULL
    ALTER TABLE dbo.TutorPerfiles ALTER COLUMN modalidad NVARCHAR(20) NULL;
GO

IF COL_LENGTH(N'dbo.Reservas', N'fecha') IS NULL
    ALTER TABLE dbo.Reservas ADD fecha DATE NULL;
IF COL_LENGTH(N'dbo.Reservas', N'hora_fin') IS NULL
    ALTER TABLE dbo.Reservas ADD hora_fin TIME(0) NULL;
IF COL_LENGTH(N'dbo.Reservas', N'modalidad') IS NULL
    ALTER TABLE dbo.Reservas ADD modalidad NVARCHAR(50) NULL;
IF COL_LENGTH(N'dbo.Reservas', N'legacy_tutoria_id') IS NULL
    ALTER TABLE dbo.Reservas ADD legacy_tutoria_id INT NULL;
GO

IF COL_LENGTH(N'dbo.Calificaciones', N'legacy_resena_id') IS NULL
    ALTER TABLE dbo.Calificaciones ADD legacy_resena_id INT NULL;
IF COL_LENGTH(N'dbo.Calificaciones', N'legacy_estudiante_id') IS NULL
    ALTER TABLE dbo.Calificaciones ADD legacy_estudiante_id INT NULL;
IF COL_LENGTH(N'dbo.Calificaciones', N'comentario') IS NOT NULL
    ALTER TABLE dbo.Calificaciones ALTER COLUMN comentario NVARCHAR(MAX) NULL;
GO

IF OBJECT_ID(N'dbo.Disponibilidad', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Disponibilidad (
        disponibilidad_id INT IDENTITY(1, 1) NOT NULL
            CONSTRAINT PK_Disponibilidad PRIMARY KEY,
        tutor_id INT NOT NULL,
        dia NVARCHAR(20) NOT NULL,
        hora_inicio TIME(0) NOT NULL,
        hora_fin TIME(0) NOT NULL,
        estado BIT NOT NULL
            CONSTRAINT DF_Disponibilidad_Estado DEFAULT (1),
        legacy_disponibilidad_id INT NULL,
        CONSTRAINT CK_Disponibilidad_Horas CHECK (hora_fin > hora_inicio),
        CONSTRAINT FK_Disponibilidad_Tutores FOREIGN KEY (tutor_id)
            REFERENCES dbo.Tutores (tutor_id)
    );
END;

IF OBJECT_ID(N'dbo.SesionesRecordadas', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.SesionesRecordadas (
        id_token INT IDENTITY(1, 1) NOT NULL
            CONSTRAINT PK_SesionesRecordadas PRIMARY KEY,
        usuario_id INT NOT NULL,
        selector CHAR(24) NOT NULL,
        token_hash CHAR(64) NOT NULL,
        expira DATETIME2(0) NOT NULL,
        CONSTRAINT UQ_SesionesRecordadas_Selector UNIQUE (selector),
        CONSTRAINT FK_SesionesRecordadas_Usuarios FOREIGN KEY (usuario_id)
            REFERENCES dbo.Usuarios (id)
    );
END;

IF OBJECT_ID(N'dbo.Archivos', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Archivos (
        archivo_id INT IDENTITY(1, 1) NOT NULL
            CONSTRAINT PK_Archivos PRIMARY KEY,
        usuario_id INT NOT NULL,
        tipo NVARCHAR(20) NOT NULL,
        nombre_original NVARCHAR(255) NOT NULL,
        nombre_guardado NVARCHAR(100) NOT NULL,
        mime NVARCHAR(100) NOT NULL,
        tamano INT NOT NULL,
        fecha_subida DATETIME2(0) NOT NULL
            CONSTRAINT DF_Archivos_FechaSubida DEFAULT (SYSDATETIME()),
        legacy_archivo_id INT NULL,
        CONSTRAINT UQ_Archivos_NombreGuardado UNIQUE (nombre_guardado),
        CONSTRAINT CK_Archivos_Tamano CHECK (tamano >= 0),
        CONSTRAINT FK_Archivos_Usuarios FOREIGN KEY (usuario_id)
            REFERENCES dbo.Usuarios (id)
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.Usuarios') AND name = N'UX_Usuarios_LegacyId')
    CREATE UNIQUE INDEX UX_Usuarios_LegacyId ON dbo.Usuarios (legacy_usuario_id) WHERE legacy_usuario_id IS NOT NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.Estudiantes') AND name = N'UX_Estudiantes_LegacyId')
    CREATE UNIQUE INDEX UX_Estudiantes_LegacyId ON dbo.Estudiantes (legacy_estudiante_id) WHERE legacy_estudiante_id IS NOT NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.Tutores') AND name = N'UX_Tutores_LegacyId')
    CREATE UNIQUE INDEX UX_Tutores_LegacyId ON dbo.Tutores (legacy_tutor_id) WHERE legacy_tutor_id IS NOT NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.Materias') AND name = N'UX_Materias_LegacyId')
    CREATE UNIQUE INDEX UX_Materias_LegacyId ON dbo.Materias (legacy_materia_id) WHERE legacy_materia_id IS NOT NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.Reservas') AND name = N'UX_Reservas_LegacyId')
    CREATE UNIQUE INDEX UX_Reservas_LegacyId ON dbo.Reservas (legacy_tutoria_id) WHERE legacy_tutoria_id IS NOT NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.Calificaciones') AND name = N'UX_Calificaciones_LegacyId')
    CREATE UNIQUE INDEX UX_Calificaciones_LegacyId ON dbo.Calificaciones (legacy_resena_id) WHERE legacy_resena_id IS NOT NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.Disponibilidad') AND name = N'UX_Disponibilidad_LegacyId')
    CREATE UNIQUE INDEX UX_Disponibilidad_LegacyId ON dbo.Disponibilidad (legacy_disponibilidad_id) WHERE legacy_disponibilidad_id IS NOT NULL;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.Archivos') AND name = N'UX_Archivos_LegacyId')
    CREATE UNIQUE INDEX UX_Archivos_LegacyId ON dbo.Archivos (legacy_archivo_id) WHERE legacy_archivo_id IS NOT NULL;
GO

IF OBJECT_ID(N'dbo.MigracionIncidencias', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.MigracionIncidencias (
        entidad NVARCHAR(30) NOT NULL,
        legacy_id INT NOT NULL,
        detalle NVARCHAR(1000) NOT NULL,
        fecha_registro DATETIME2(0) NOT NULL
            CONSTRAINT DF_MigracionIncidencias_Fecha DEFAULT (SYSDATETIME()),
        CONSTRAINT PK_MigracionIncidencias PRIMARY KEY (entidad, legacy_id)
    );
END;
GO

IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'dbo.Usuarios') AND name = N'CK_Usuarios_Rol')
    ALTER TABLE dbo.Usuarios DROP CONSTRAINT CK_Usuarios_Rol;
GO

ALTER TABLE dbo.Usuarios WITH CHECK
    ADD CONSTRAINT CK_Usuarios_Rol
    CHECK (rol IN ('estudiante', 'tutor', 'administrador'));
GO

IF EXISTS (SELECT 1 FROM [tutoresonline].dbo.usuarios AS u
           LEFT JOIN [tutoresonline].dbo.roles AS r ON r.id_rol = u.id_rol
           WHERE r.id_rol IS NULL
              OR LOWER(LTRIM(RTRIM(r.nombre))) NOT IN ('estudiante', 'tutor', 'administrador'))
    THROW 50103, 'Hay roles de origen no reconocidos. Revise tutoresonline.dbo.roles antes de migrar.', 1;
GO

INSERT INTO dbo.Roles (nombre, descripcion)
SELECT LOWER(LTRIM(RTRIM(r.nombre))), r.descripcion
FROM [tutoresonline].dbo.roles AS r
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.Roles AS destino
    WHERE destino.nombre = LOWER(LTRIM(RTRIM(r.nombre)))
);
GO

UPDATE destino
SET id_rol = r.id_rol
FROM dbo.Usuarios AS destino
INNER JOIN dbo.Roles AS r ON r.nombre = destino.rol
WHERE destino.id_rol IS NULL;
GO

IF EXISTS (SELECT 1 FROM dbo.Usuarios WHERE id_rol IS NULL)
    THROW 50104, 'No se pudo asignar un rol normalizado a cada usuario de destino.', 1;
IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE parent_object_id = OBJECT_ID(N'dbo.Usuarios') AND name = N'FK_Usuarios_Roles')
    ALTER TABLE dbo.Usuarios DROP CONSTRAINT FK_Usuarios_Roles;
GO

ALTER TABLE dbo.Usuarios ALTER COLUMN id_rol TINYINT NOT NULL;
ALTER TABLE dbo.Usuarios WITH CHECK ADD CONSTRAINT FK_Usuarios_Roles
    FOREIGN KEY (id_rol, rol) REFERENCES dbo.Roles (id_rol, nombre);
GO

IF EXISTS (
    SELECT 1
    FROM [tutoresonline].dbo.usuarios AS origen
    INNER JOIN dbo.Usuarios AS destino
        ON destino.correo = origen.correo COLLATE DATABASE_DEFAULT
    WHERE destino.rol <> CASE LOWER(LTRIM(RTRIM(
        (SELECT r.nombre FROM [tutoresonline].dbo.roles AS r WHERE r.id_rol = origen.id_rol)
    )))
        WHEN 'estudiante' THEN 'estudiante'
        WHEN 'tutor' THEN 'tutor'
        ELSE 'administrador'
    END
       OR (destino.legacy_usuario_id IS NOT NULL AND destino.legacy_usuario_id <> origen.id_usuario)
)
    THROW 50105, 'Hay correos de origen que chocan con cuentas destino de otro rol o ID.', 1;
GO

UPDATE destino
SET nombre = LEFT(LTRIM(RTRIM(origen.nombre)), 100),
    apellido = LTRIM(RTRIM(origen.apellido)),
    contrasena_hash = origen.contrasena,
    rol = LOWER(LTRIM(RTRIM(rol_origen.nombre))),
    id_rol = rol_destino.id_rol,
    estado = origen.estado,
    fecha_registro = CONVERT(DATETIME2(0), origen.fecha_registro),
    legacy_usuario_id = origen.id_usuario
FROM dbo.Usuarios AS destino
INNER JOIN [tutoresonline].dbo.usuarios AS origen
    ON destino.correo = origen.correo COLLATE DATABASE_DEFAULT
INNER JOIN [tutoresonline].dbo.roles AS rol_origen
    ON rol_origen.id_rol = origen.id_rol
INNER JOIN dbo.Roles AS rol_destino
    ON rol_destino.nombre = LOWER(LTRIM(RTRIM(rol_origen.nombre)))
WHERE destino.legacy_usuario_id IS NULL;
GO

IF EXISTS (
    SELECT 1 FROM [tutoresonline].dbo.usuarios AS origen
    WHERE LEN(LTRIM(RTRIM(origen.nombre))) > 100
       OR LEN(LTRIM(RTRIM(origen.apellido))) > 100
)
    THROW 50108, 'Hay nombres que exceden la longitud del esquema destino.', 1;
IF EXISTS (SELECT 1 FROM [tutoresonline].dbo.materias WHERE LEN(nombre) > 120)
    THROW 50109, 'Hay materias que exceden 120 caracteres; no se truncaron.', 1;
IF EXISTS (
    SELECT nombre COLLATE DATABASE_DEFAULT
    FROM [tutoresonline].dbo.materias
    GROUP BY nombre COLLATE DATABASE_DEFAULT
    HAVING COUNT(*) > 1
)
    THROW 50113, 'Hay nombres de materias duplicados segun la intercalacion de destino.', 1;
IF EXISTS (
    SELECT 1
    FROM [tutoresonline].dbo.archivos AS origen
    INNER JOIN dbo.Archivos AS destino
        ON destino.nombre_guardado = origen.nombre_guardado
    WHERE destino.legacy_archivo_id IS NULL
       OR destino.legacy_archivo_id <> origen.id_archivo
)
    THROW 50110, 'Hay archivos con nombre_guardado duplicado en destino; resuelva el conflicto antes de copiar.', 1;
IF EXISTS (
    SELECT 1
    FROM [tutoresonline].dbo.sesiones_recordadas AS origen
    INNER JOIN dbo.SesionesRecordadas AS destino
        ON destino.selector = origen.selector
    INNER JOIN dbo.Usuarios AS usuario_destino
        ON usuario_destino.id = destino.usuario_id
    WHERE usuario_destino.legacy_usuario_id <> origen.id_usuario
       OR usuario_destino.legacy_usuario_id IS NULL
)
    THROW 50111, 'Hay selectores de sesion que chocan con otra cuenta en destino.', 1;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Usuarios
        (nombre, apellido, correo, contrasena_hash, rol, id_rol, estado, fecha_registro, legacy_usuario_id)
    SELECT
        LEFT(LTRIM(RTRIM(origen.nombre)), 100),
        LTRIM(RTRIM(origen.apellido)),
        origen.correo,
        origen.contrasena,
        LOWER(LTRIM(RTRIM(rol_origen.nombre))),
        rol_destino.id_rol,
        origen.estado,
        CONVERT(DATETIME2(0), origen.fecha_registro),
        origen.id_usuario
    FROM [tutoresonline].dbo.usuarios AS origen
    INNER JOIN [tutoresonline].dbo.roles AS rol_origen ON rol_origen.id_rol = origen.id_rol
    INNER JOIN dbo.Roles AS rol_destino
        ON rol_destino.nombre = LOWER(LTRIM(RTRIM(rol_origen.nombre)))
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.Usuarios AS destino
        WHERE destino.legacy_usuario_id = origen.id_usuario
    );

    INSERT INTO dbo.Estudiantes
        (estudiante_id, programa_academico, semestre, legacy_estudiante_id)
    SELECT
        u.id,
        origen.programa_academico,
        origen.semestre,
        origen.id_estudiante
    FROM [tutoresonline].dbo.estudiantes AS origen
    INNER JOIN [tutoresonline].dbo.usuarios AS usuario_origen
        ON usuario_origen.id_usuario = origen.id_usuario
    INNER JOIN dbo.Usuarios AS u ON u.legacy_usuario_id = usuario_origen.id_usuario
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.Estudiantes AS destino
        WHERE destino.estudiante_id = u.id
           OR destino.legacy_estudiante_id = origen.id_estudiante
    );

    UPDATE destino
    SET programa_academico = origen.programa_academico,
        semestre = origen.semestre,
        legacy_estudiante_id = origen.id_estudiante
    FROM dbo.Estudiantes AS destino
    INNER JOIN dbo.Usuarios AS u ON u.id = destino.estudiante_id
    INNER JOIN [tutoresonline].dbo.usuarios AS usuario_origen
        ON usuario_origen.id_usuario = u.legacy_usuario_id
    INNER JOIN [tutoresonline].dbo.estudiantes AS origen
        ON origen.id_usuario = usuario_origen.id_usuario
    WHERE destino.legacy_estudiante_id IS NULL;

    INSERT INTO dbo.Tutores
        (tutor_id, descripcion, experiencia, estado, legacy_tutor_id)
    SELECT
        u.id,
        origen.descripcion,
        origen.experiencia,
        origen.estado,
        origen.id_tutor
    FROM [tutoresonline].dbo.tutores AS origen
    INNER JOIN [tutoresonline].dbo.usuarios AS usuario_origen
        ON usuario_origen.id_usuario = origen.id_usuario
    INNER JOIN dbo.Usuarios AS u ON u.legacy_usuario_id = usuario_origen.id_usuario
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.Tutores AS destino
        WHERE destino.tutor_id = u.id
           OR destino.legacy_tutor_id = origen.id_tutor
    );

    UPDATE destino
    SET descripcion = origen.descripcion,
        experiencia = origen.experiencia,
        estado = origen.estado,
        legacy_tutor_id = origen.id_tutor
    FROM dbo.Tutores AS destino
    INNER JOIN dbo.Usuarios AS u ON u.id = destino.tutor_id
    INNER JOIN [tutoresonline].dbo.usuarios AS usuario_origen
        ON usuario_origen.id_usuario = u.legacy_usuario_id
    INNER JOIN [tutoresonline].dbo.tutores AS origen
        ON origen.id_usuario = usuario_origen.id_usuario
    WHERE destino.legacy_tutor_id IS NULL;

    INSERT INTO dbo.TutorPerfiles (tutor_id, precio_hora, modalidad)
    SELECT tutor_id, NULL, NULL
    FROM dbo.Tutores
    WHERE legacy_tutor_id IS NOT NULL
      AND NOT EXISTS (
          SELECT 1 FROM dbo.TutorPerfiles AS p
          WHERE p.tutor_id = dbo.Tutores.tutor_id
      );

    INSERT INTO dbo.Materias (nombre, descripcion, estado, legacy_materia_id)
    SELECT
        LEFT(origen.nombre, 120),
        origen.descripcion,
        origen.estado,
        origen.id_materia
    FROM [tutoresonline].dbo.materias AS origen
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.Materias AS destino
        WHERE destino.legacy_materia_id = origen.id_materia
           OR destino.nombre = origen.nombre COLLATE DATABASE_DEFAULT
    );

    UPDATE destino
    SET descripcion = origen.descripcion,
        estado = origen.estado,
        legacy_materia_id = origen.id_materia
    FROM dbo.Materias AS destino
    INNER JOIN [tutoresonline].dbo.materias AS origen
        ON destino.nombre = origen.nombre COLLATE DATABASE_DEFAULT
    WHERE destino.legacy_materia_id IS NULL;

    INSERT INTO dbo.TutorMaterias (tutor_id, materia_id)
    SELECT tutor_destino.tutor_id, materia_destino.materia_id
    FROM [tutoresonline].dbo.tutor_materia AS tm
    INNER JOIN [tutoresonline].dbo.tutores AS tutor_origen
        ON tutor_origen.id_tutor = tm.id_tutor
    INNER JOIN dbo.Tutores AS tutor_destino
        ON tutor_destino.legacy_tutor_id = tutor_origen.id_tutor
    INNER JOIN dbo.Materias AS materia_destino
        ON materia_destino.legacy_materia_id = tm.id_materia
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.TutorMaterias AS actual
        WHERE actual.tutor_id = tutor_destino.tutor_id
          AND actual.materia_id = materia_destino.materia_id
    );

    INSERT INTO dbo.TutorMaterias (tutor_id, materia_id)
    SELECT DISTINCT tutor_destino.tutor_id, materia_destino.materia_id
    FROM [tutoresonline].dbo.tutorias AS tutoria
    INNER JOIN dbo.Tutores AS tutor_destino
        ON tutor_destino.legacy_tutor_id = tutoria.id_tutor
    INNER JOIN dbo.Materias AS materia_destino
        ON materia_destino.legacy_materia_id = tutoria.id_materia
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.TutorMaterias AS actual
        WHERE actual.tutor_id = tutor_destino.tutor_id
          AND actual.materia_id = materia_destino.materia_id
    );

    INSERT INTO dbo.Disponibilidad
        (tutor_id, dia, hora_inicio, hora_fin, estado, legacy_disponibilidad_id)
    SELECT
        tutor_destino.tutor_id,
        origen.dia,
        origen.hora_inicio,
        origen.hora_fin,
        origen.estado,
        origen.id_disponibilidad
    FROM [tutoresonline].dbo.disponibilidad AS origen
    INNER JOIN dbo.Tutores AS tutor_destino
        ON tutor_destino.legacy_tutor_id = origen.id_tutor
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.Disponibilidad AS destino
        WHERE destino.legacy_disponibilidad_id = origen.id_disponibilidad
    );

    IF EXISTS (
        SELECT 1
        FROM [tutoresonline].dbo.tutorias AS t
        WHERE LOWER(LTRIM(RTRIM(t.estado))) NOT IN
              ('pendiente', 'confirmada', 'completada', 'cancelada')
    )
        THROW 50106, 'Hay estados de tutoria no reconocidos; revise los datos antes de migrar.', 1;

    INSERT INTO dbo.Reservas
        (estudiante_id, tutor_id, materia_id, fecha_inicio, fecha, hora_fin,
         modalidad, legacy_tutoria_id, estado)
    SELECT
        estudiante_destino.estudiante_id,
        tutor_destino.tutor_id,
        materia_destino.materia_id,
        DATEADD(SECOND, DATEDIFF(SECOND, CONVERT(TIME(0), '00:00:00'), origen.hora_inicio),
                CONVERT(DATETIME2(0), origen.fecha)),
        origen.fecha,
        origen.hora_fin,
        origen.modalidad,
        origen.id_tutoria,
        CASE LOWER(LTRIM(RTRIM(origen.estado)))
            WHEN 'pendiente' THEN N'pendiente'
            WHEN 'confirmada' THEN N'confirmada'
            WHEN 'completada' THEN N'completada'
            WHEN 'cancelada' THEN N'cancelada'
        END
    FROM [tutoresonline].dbo.tutorias AS origen
    INNER JOIN dbo.Estudiantes AS estudiante_destino
        ON estudiante_destino.legacy_estudiante_id = origen.id_estudiante
    INNER JOIN dbo.Tutores AS tutor_destino
        ON tutor_destino.legacy_tutor_id = origen.id_tutor
    INNER JOIN dbo.Materias AS materia_destino
        ON materia_destino.legacy_materia_id = origen.id_materia
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.Reservas AS destino
        WHERE destino.legacy_tutoria_id = origen.id_tutoria
    );

    IF EXISTS (
        SELECT 1
        FROM [tutoresonline].dbo.tutorias AS origen
        LEFT JOIN dbo.Reservas AS destino
            ON destino.legacy_tutoria_id = origen.id_tutoria
        WHERE destino.reserva_id IS NULL
    )
        THROW 50107, 'Quedaron tutorias sin correspondencia. Se cancelo la transaccion para evitar una migracion parcial.', 1;

    INSERT INTO dbo.Calificaciones
        (reserva_id, puntuacion, comentario, fecha, legacy_resena_id, legacy_estudiante_id)
    SELECT
        reserva.reserva_id,
        CONVERT(TINYINT, origen.calificacion),
        origen.comentario,
        CONVERT(DATETIME2(0), origen.fecha),
        origen.id_resena,
        origen.id_estudiante
    FROM [tutoresonline].dbo.resenas AS origen
    INNER JOIN dbo.Reservas AS reserva
        ON reserva.legacy_tutoria_id = origen.id_tutoria
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.Calificaciones AS destino
        WHERE destino.legacy_resena_id = origen.id_resena
           OR destino.reserva_id = reserva.reserva_id
    );

    INSERT INTO dbo.MigracionIncidencias (entidad, legacy_id, detalle)
    SELECT N'resena-duplicada', origen.id_resena,
           N'La reserva ya tiene una calificacion en TutoOnline. La resena original se conserva en tutoresonline.'
    FROM [tutoresonline].dbo.resenas AS origen
    INNER JOIN dbo.Reservas AS reserva
        ON reserva.legacy_tutoria_id = origen.id_tutoria
    INNER JOIN dbo.Calificaciones AS actual
        ON actual.reserva_id = reserva.reserva_id
    WHERE actual.legacy_resena_id IS NULL
      AND NOT EXISTS (
          SELECT 1 FROM dbo.MigracionIncidencias AS incidencia
          WHERE incidencia.entidad = N'resena-duplicada'
            AND incidencia.legacy_id = origen.id_resena
      );

    INSERT INTO dbo.MigracionIncidencias (entidad, legacy_id, detalle)
    SELECT N'resena', origen.id_resena,
           N'El estudiante de la reseña difiere del estudiante de la tutoria. El dato original se conserva en legacy_estudiante_id.'
    FROM [tutoresonline].dbo.resenas AS origen
    INNER JOIN dbo.Reservas AS reserva
        ON reserva.legacy_tutoria_id = origen.id_tutoria
    INNER JOIN dbo.Estudiantes AS estudiante
        ON estudiante.estudiante_id = reserva.estudiante_id
    WHERE estudiante.legacy_estudiante_id <> origen.id_estudiante
      AND NOT EXISTS (
          SELECT 1 FROM dbo.MigracionIncidencias AS incidencia
          WHERE incidencia.entidad = N'resena'
            AND incidencia.legacy_id = origen.id_resena
      );

    INSERT INTO dbo.SesionesRecordadas (usuario_id, selector, token_hash, expira)
    SELECT u.id, origen.selector, origen.token_hash, CONVERT(DATETIME2(0), origen.expira)
    FROM [tutoresonline].dbo.sesiones_recordadas AS origen
    INNER JOIN dbo.Usuarios AS u ON u.legacy_usuario_id = origen.id_usuario
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.SesionesRecordadas AS destino
        WHERE destino.selector = origen.selector
    );

    INSERT INTO dbo.Archivos
        (usuario_id, tipo, nombre_original, nombre_guardado, mime, tamano, fecha_subida, legacy_archivo_id)
    SELECT
        u.id,
        origen.tipo,
        origen.nombre_original,
        origen.nombre_guardado,
        origen.mime,
        origen.tamano,
        CONVERT(DATETIME2(0), origen.fecha_subida),
        origen.id_archivo
    FROM [tutoresonline].dbo.archivos AS origen
    INNER JOIN dbo.Usuarios AS u ON u.legacy_usuario_id = origen.id_usuario
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.Archivos AS destino
        WHERE destino.legacy_archivo_id = origen.id_archivo
           OR destino.nombre_guardado = origen.nombre_guardado
    );

    IF EXISTS (
        SELECT 1
        FROM [tutoresonline].dbo.usuarios AS origen
        LEFT JOIN dbo.Usuarios AS destino
            ON destino.legacy_usuario_id = origen.id_usuario
        WHERE destino.id IS NULL
    )
        THROW 50112, 'Quedaron usuarios sin mapear; se cancelo la transaccion.', 1;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

SELECT N'Usuarios' AS entidad,
       (SELECT COUNT(*) FROM [tutoresonline].dbo.usuarios) AS origen,
       (SELECT COUNT(*) FROM dbo.Usuarios WHERE legacy_usuario_id IS NOT NULL) AS destino;
SELECT N'Tutorias' AS entidad,
       (SELECT COUNT(*) FROM [tutoresonline].dbo.tutorias) AS origen,
       (SELECT COUNT(*) FROM dbo.Reservas WHERE legacy_tutoria_id IS NOT NULL) AS destino;
SELECT N'Resenas' AS entidad,
       (SELECT COUNT(*) FROM [tutoresonline].dbo.resenas) AS origen,
       (SELECT COUNT(*) FROM dbo.Calificaciones WHERE legacy_resena_id IS NOT NULL) AS destino;
SELECT entidad, legacy_id, detalle, fecha_registro
FROM dbo.MigracionIncidencias
ORDER BY entidad, legacy_id;
GO
