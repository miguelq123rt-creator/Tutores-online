/*
    TutoOnline - esquema normalizado y compatible con SQL Server 2022.
    Instalacion nueva solamente. No elimina ni migra una base existente.
    Para actualizar una instancia existente, use migracion_tutoresonline_a_tutoonline.sql.
*/

USE [master];
GO

IF DB_ID(N'TutoOnline') IS NOT NULL
    THROW 50001, 'TutoOnline ya existe. No ejecute el instalador sobre una base existente.', 1;
GO

CREATE DATABASE [TutoOnline];
GO

ALTER DATABASE [TutoOnline] SET COMPATIBILITY_LEVEL = 160;
ALTER DATABASE [TutoOnline] SET AUTO_CLOSE OFF;
ALTER DATABASE [TutoOnline] SET AUTO_SHRINK OFF;
ALTER DATABASE [TutoOnline] SET AUTO_UPDATE_STATISTICS ON;
ALTER DATABASE [TutoOnline] SET PAGE_VERIFY CHECKSUM;
ALTER DATABASE [TutoOnline] SET TRUSTWORTHY OFF;
ALTER DATABASE [TutoOnline] SET DB_CHAINING OFF;
ALTER DATABASE [TutoOnline] SET RECOVERY SIMPLE;
ALTER DATABASE [TutoOnline] SET READ_COMMITTED_SNAPSHOT ON;
ALTER DATABASE [TutoOnline] SET QUERY_STORE = ON;
GO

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

CREATE TABLE dbo.Roles (
    id_rol TINYINT IDENTITY(1, 1) NOT NULL,
    nombre VARCHAR(20) NOT NULL,
    descripcion NVARCHAR(150) NULL,
    CONSTRAINT PK_Roles PRIMARY KEY CLUSTERED (id_rol),
    CONSTRAINT UQ_Roles_Nombre UNIQUE (nombre),
    CONSTRAINT UQ_Roles_Id_Nombre UNIQUE (id_rol, nombre)
);
GO

INSERT INTO dbo.Roles (nombre, descripcion)
VALUES
    ('estudiante', N'Solicita y valora tutorias'),
    ('tutor', N'Ofrece tutorias y gestiona disponibilidad'),
    ('administrador', N'Gestiona la plataforma');
GO

CREATE TABLE dbo.Usuarios (
    id INT IDENTITY(1, 1) NOT NULL,
    nombre NVARCHAR(100) NOT NULL,
    apellido NVARCHAR(100) NOT NULL
        CONSTRAINT DF_Usuarios_Apellido DEFAULT (N''),
    correo NVARCHAR(254) NOT NULL,
    contrasena_hash NVARCHAR(255) NOT NULL,
    rol VARCHAR(20) NOT NULL,
    id_rol TINYINT NOT NULL,
    estado BIT NOT NULL
        CONSTRAINT DF_Usuarios_Estado DEFAULT (1),
    fecha_registro DATETIME2(0) NOT NULL
        CONSTRAINT DF_Usuarios_FechaRegistro DEFAULT (SYSDATETIME()),
    legacy_usuario_id INT NULL,
    CONSTRAINT PK_Usuarios PRIMARY KEY CLUSTERED (id),
    CONSTRAINT UQ_Usuarios_Correo UNIQUE (correo),
    CONSTRAINT UQ_Usuarios_Id_Rol UNIQUE (id, rol),
    CONSTRAINT FK_Usuarios_Roles FOREIGN KEY (id_rol, rol)
        REFERENCES dbo.Roles (id_rol, nombre),
    CONSTRAINT CK_Usuarios_Nombre CHECK (LEN(LTRIM(RTRIM(nombre))) > 0),
    CONSTRAINT CK_Usuarios_Correo CHECK (LEN(LTRIM(RTRIM(correo))) > 0),
    CONSTRAINT CK_Usuarios_ContrasenaHash CHECK (LEN(contrasena_hash) > 0),
    CONSTRAINT CK_Usuarios_Rol CHECK (rol IN ('estudiante', 'tutor', 'administrador'))
);
GO

CREATE UNIQUE NONCLUSTERED INDEX UX_Usuarios_LegacyId
    ON dbo.Usuarios (legacy_usuario_id)
    WHERE legacy_usuario_id IS NOT NULL;
GO

CREATE TABLE dbo.Estudiantes (
    estudiante_id INT NOT NULL,
    rol VARCHAR(20) NOT NULL
        CONSTRAINT DF_Estudiantes_Rol DEFAULT ('estudiante'),
    programa_academico NVARCHAR(150) NULL,
    semestre INT NULL,
    legacy_estudiante_id INT NULL,
    CONSTRAINT PK_Estudiantes PRIMARY KEY CLUSTERED (estudiante_id),
    CONSTRAINT CK_Estudiantes_Rol CHECK (rol = 'estudiante'),
    CONSTRAINT CK_Estudiantes_Semestre CHECK (semestre IS NULL OR semestre > 0),
    CONSTRAINT FK_Estudiantes_Usuarios FOREIGN KEY (estudiante_id, rol)
        REFERENCES dbo.Usuarios (id, rol)
);
GO

CREATE UNIQUE NONCLUSTERED INDEX UX_Estudiantes_LegacyId
    ON dbo.Estudiantes (legacy_estudiante_id)
    WHERE legacy_estudiante_id IS NOT NULL;
GO

CREATE TABLE dbo.Tutores (
    tutor_id INT NOT NULL,
    rol VARCHAR(20) NOT NULL
        CONSTRAINT DF_Tutores_Rol DEFAULT ('tutor'),
    descripcion NVARCHAR(MAX) NULL,
    experiencia INT NOT NULL
        CONSTRAINT DF_Tutores_Experiencia DEFAULT (0),
    estado BIT NOT NULL
        CONSTRAINT DF_Tutores_Estado DEFAULT (1),
    legacy_tutor_id INT NULL,
    CONSTRAINT PK_Tutores PRIMARY KEY CLUSTERED (tutor_id),
    CONSTRAINT CK_Tutores_Rol CHECK (rol = 'tutor'),
    CONSTRAINT CK_Tutores_Experiencia CHECK (experiencia >= 0),
    CONSTRAINT FK_Tutores_Usuarios FOREIGN KEY (tutor_id, rol)
        REFERENCES dbo.Usuarios (id, rol)
);
GO

CREATE UNIQUE NONCLUSTERED INDEX UX_Tutores_LegacyId
    ON dbo.Tutores (legacy_tutor_id)
    WHERE legacy_tutor_id IS NOT NULL;
GO

CREATE TABLE dbo.TutorPerfiles (
    tutor_id INT NOT NULL,
    precio_hora DECIMAL(10, 2) NULL,
    modalidad NVARCHAR(20) NULL,
    CONSTRAINT PK_TutorPerfiles PRIMARY KEY CLUSTERED (tutor_id),
    CONSTRAINT CK_TutorPerfiles_Precio CHECK (precio_hora IS NULL OR precio_hora >= 0),
    CONSTRAINT CK_TutorPerfiles_Modalidad
        CHECK (modalidad IS NULL OR modalidad IN (N'online', N'presencial', N'ambas')),
    CONSTRAINT FK_TutorPerfiles_Tutores FOREIGN KEY (tutor_id)
        REFERENCES dbo.Tutores (tutor_id)
);
GO

CREATE TABLE dbo.Materias (
    materia_id INT IDENTITY(1, 1) NOT NULL,
    nombre NVARCHAR(120) NOT NULL,
    descripcion NVARCHAR(MAX) NULL,
    estado BIT NOT NULL
        CONSTRAINT DF_Materias_Estado DEFAULT (1),
    legacy_materia_id INT NULL,
    CONSTRAINT PK_Materias PRIMARY KEY CLUSTERED (materia_id),
    CONSTRAINT UQ_Materias_Nombre UNIQUE (nombre),
    CONSTRAINT CK_Materias_Nombre CHECK (LEN(LTRIM(RTRIM(nombre))) > 0)
);
GO

CREATE UNIQUE NONCLUSTERED INDEX UX_Materias_LegacyId
    ON dbo.Materias (legacy_materia_id)
    WHERE legacy_materia_id IS NOT NULL;
GO

CREATE TABLE dbo.TutorMaterias (
    tutor_id INT NOT NULL,
    materia_id INT NOT NULL,
    CONSTRAINT PK_TutorMaterias PRIMARY KEY CLUSTERED (tutor_id, materia_id),
    CONSTRAINT FK_TutorMaterias_TutorPerfiles FOREIGN KEY (tutor_id)
        REFERENCES dbo.TutorPerfiles (tutor_id),
    CONSTRAINT FK_TutorMaterias_Materias FOREIGN KEY (materia_id)
        REFERENCES dbo.Materias (materia_id)
);
GO

CREATE NONCLUSTERED INDEX IX_TutorMaterias_Materia_Tutor
    ON dbo.TutorMaterias (materia_id, tutor_id);
GO

CREATE TABLE dbo.Disponibilidad (
    disponibilidad_id INT IDENTITY(1, 1) NOT NULL,
    tutor_id INT NOT NULL,
    dia NVARCHAR(20) NOT NULL,
    hora_inicio TIME(0) NOT NULL,
    hora_fin TIME(0) NOT NULL,
    estado BIT NOT NULL
        CONSTRAINT DF_Disponibilidad_Estado DEFAULT (1),
    legacy_disponibilidad_id INT NULL,
    CONSTRAINT PK_Disponibilidad PRIMARY KEY CLUSTERED (disponibilidad_id),
    CONSTRAINT CK_Disponibilidad_Horas CHECK (hora_fin > hora_inicio),
    CONSTRAINT FK_Disponibilidad_Tutores FOREIGN KEY (tutor_id)
        REFERENCES dbo.Tutores (tutor_id)
);
GO

CREATE UNIQUE NONCLUSTERED INDEX UX_Disponibilidad_LegacyId
    ON dbo.Disponibilidad (legacy_disponibilidad_id)
    WHERE legacy_disponibilidad_id IS NOT NULL;
GO

CREATE NONCLUSTERED INDEX IX_Disponibilidad_Tutor_Dia
    ON dbo.Disponibilidad (tutor_id, dia, hora_inicio)
    INCLUDE (hora_fin, estado);
GO

CREATE TABLE dbo.Reservas (
    reserva_id INT IDENTITY(1, 1) NOT NULL,
    estudiante_id INT NOT NULL,
    tutor_id INT NOT NULL,
    materia_id INT NOT NULL,
    fecha_inicio DATETIME2(0) NOT NULL,
    fecha DATE NULL,
    hora_fin TIME(0) NULL,
    modalidad NVARCHAR(50) NULL,
    legacy_tutoria_id INT NULL,
    estado NVARCHAR(20) NOT NULL
        CONSTRAINT DF_Reservas_Estado DEFAULT (N'pendiente'),
    CONSTRAINT PK_Reservas PRIMARY KEY CLUSTERED (reserva_id),
    CONSTRAINT CK_Reservas_DistintosUsuarios CHECK (estudiante_id <> tutor_id),
    CONSTRAINT CK_Reservas_Estado
        CHECK (estado IN (N'pendiente', N'aceptada', N'confirmada',
                          N'rechazada', N'cancelada', N'completada')),
    CONSTRAINT FK_Reservas_Estudiantes FOREIGN KEY (estudiante_id)
        REFERENCES dbo.Estudiantes (estudiante_id),
    CONSTRAINT FK_Reservas_TutorPerfiles FOREIGN KEY (tutor_id)
        REFERENCES dbo.TutorPerfiles (tutor_id),
    CONSTRAINT FK_Reservas_Materias FOREIGN KEY (materia_id)
        REFERENCES dbo.Materias (materia_id)
);
GO

CREATE UNIQUE NONCLUSTERED INDEX UX_Reservas_LegacyId
    ON dbo.Reservas (legacy_tutoria_id)
    WHERE legacy_tutoria_id IS NOT NULL;
GO

CREATE TRIGGER dbo.TR_Reservas_ValidarTutorMateria
ON dbo.Reservas
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        LEFT JOIN deleted AS d ON d.reserva_id = i.reserva_id
        WHERE (d.reserva_id IS NULL
               OR i.tutor_id <> d.tutor_id
               OR i.materia_id <> d.materia_id)
          AND NOT EXISTS (
              SELECT 1
              FROM dbo.TutorMaterias AS tm
              WHERE tm.tutor_id = i.tutor_id
                AND tm.materia_id = i.materia_id
          )
    )
    BEGIN
        ;THROW 50002, 'La materia no esta asociada al perfil del tutor.', 1;
    END;
END;
GO

CREATE TABLE dbo.Calificaciones (
    calificacion_id INT IDENTITY(1, 1) NOT NULL,
    reserva_id INT NOT NULL,
    puntuacion TINYINT NOT NULL,
    comentario NVARCHAR(MAX) NULL,
    fecha DATETIME2(0) NOT NULL
        CONSTRAINT DF_Calificaciones_Fecha DEFAULT (SYSDATETIME()),
    legacy_resena_id INT NULL,
    legacy_estudiante_id INT NULL,
    CONSTRAINT PK_Calificaciones PRIMARY KEY CLUSTERED (calificacion_id),
    CONSTRAINT UQ_Calificaciones_Reserva UNIQUE (reserva_id),
    CONSTRAINT CK_Calificaciones_Puntuacion CHECK (puntuacion BETWEEN 1 AND 5),
    CONSTRAINT FK_Calificaciones_Reservas FOREIGN KEY (reserva_id)
        REFERENCES dbo.Reservas (reserva_id)
);
GO

CREATE UNIQUE NONCLUSTERED INDEX UX_Calificaciones_LegacyId
    ON dbo.Calificaciones (legacy_resena_id)
    WHERE legacy_resena_id IS NOT NULL;
GO

CREATE NONCLUSTERED INDEX IX_Calificaciones_Fecha
    ON dbo.Calificaciones (fecha DESC)
    INCLUDE (reserva_id, puntuacion);
GO

CREATE TABLE dbo.SesionesRecordadas (
    id_token INT IDENTITY(1, 1) NOT NULL,
    usuario_id INT NOT NULL,
    selector CHAR(24) NOT NULL,
    token_hash CHAR(64) NOT NULL,
    expira DATETIME2(0) NOT NULL,
    CONSTRAINT PK_SesionesRecordadas PRIMARY KEY CLUSTERED (id_token),
    CONSTRAINT UQ_SesionesRecordadas_Selector UNIQUE (selector),
    CONSTRAINT FK_SesionesRecordadas_Usuarios FOREIGN KEY (usuario_id)
        REFERENCES dbo.Usuarios (id)
);
GO

CREATE TABLE dbo.Archivos (
    archivo_id INT IDENTITY(1, 1) NOT NULL,
    usuario_id INT NOT NULL,
    tipo NVARCHAR(20) NOT NULL,
    nombre_original NVARCHAR(255) NOT NULL,
    nombre_guardado NVARCHAR(100) NOT NULL,
    mime NVARCHAR(100) NOT NULL,
    tamano INT NOT NULL,
    fecha_subida DATETIME2(0) NOT NULL
        CONSTRAINT DF_Archivos_FechaSubida DEFAULT (SYSDATETIME()),
    legacy_archivo_id INT NULL,
    CONSTRAINT PK_Archivos PRIMARY KEY CLUSTERED (archivo_id),
    CONSTRAINT UQ_Archivos_NombreGuardado UNIQUE (nombre_guardado),
    CONSTRAINT CK_Archivos_Tamano CHECK (tamano >= 0),
    CONSTRAINT FK_Archivos_Usuarios FOREIGN KEY (usuario_id)
        REFERENCES dbo.Usuarios (id)
);
GO

CREATE UNIQUE NONCLUSTERED INDEX UX_Archivos_LegacyId
    ON dbo.Archivos (legacy_archivo_id)
    WHERE legacy_archivo_id IS NOT NULL;
GO

CREATE NONCLUSTERED INDEX IX_Archivos_Usuario_Fecha
    ON dbo.Archivos (usuario_id, fecha_subida DESC);
GO

CREATE NONCLUSTERED INDEX IX_Reservas_Estudiante_Fecha
    ON dbo.Reservas (estudiante_id, fecha_inicio DESC)
    INCLUDE (estado, tutor_id, materia_id);
GO

CREATE NONCLUSTERED INDEX IX_Reservas_Tutor_Fecha
    ON dbo.Reservas (tutor_id, fecha_inicio DESC)
    INCLUDE (estado, estudiante_id, materia_id);
GO

CREATE NONCLUSTERED INDEX IX_Reservas_Materia
    ON dbo.Reservas (materia_id)
    INCLUDE (tutor_id, estudiante_id, fecha_inicio);
GO

PRINT N'Esquema TutoOnline creado. No se cargaron usuarios ni credenciales de ejemplo.';
GO
