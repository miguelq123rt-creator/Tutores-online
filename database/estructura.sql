/*
    TutoOnline - script para crear la base de datos en otro computador.
    Ejecutar en SQL Server Management Studio (SSMS).
    IMPORTANTE: ejecutar solo si TutoOnline todavía NO existe en ese servidor.
*/

USE [master];
GO

CREATE DATABASE [TutoOnline];
GO

USE [TutoOnline];
GO

/* Tabla de usuarios */
CREATE TABLE dbo.Usuarios (
    id INT IDENTITY(1,1) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    correo VARCHAR(150) NOT NULL,
    contrasena VARCHAR(255) NOT NULL,
    rol VARCHAR(20) NOT NULL
        CONSTRAINT DF_Usuarios_rol DEFAULT ('estudiante'),
    CONSTRAINT PK_Usuarios PRIMARY KEY (id),
    CONSTRAINT UQ_Usuarios_correo UNIQUE (correo),
    CONSTRAINT CK_Usuarios_rol CHECK (rol IN ('tutor', 'estudiante'))
);
GO

/* Perfil de tutor */
CREATE TABLE dbo.TutorPerfiles (
    tutor_correo NVARCHAR(320) NOT NULL,
    materia NVARCHAR(120) NOT NULL,
    precio_hora DECIMAL(10,2) NOT NULL,
    modalidad NVARCHAR(20) NOT NULL,
    CONSTRAINT PK_TutorPerfiles PRIMARY KEY (tutor_correo),
    CONSTRAINT CK_TutorPerfiles_modalidad
        CHECK (modalidad IN (N'ambas', N'presencial', N'online')),
    CONSTRAINT CK_TutorPerfiles_precio CHECK (precio_hora >= 0)
);
GO

/* Reservas de clases */
CREATE TABLE dbo.Reservas (
    reserva_id INT IDENTITY(1,1) NOT NULL,
    estudiante_correo NVARCHAR(320) NOT NULL,
    tutor_correo NVARCHAR(320) NOT NULL,
    materia NVARCHAR(120) NOT NULL,
    fecha_inicio DATETIME2(0) NOT NULL,
    estado NVARCHAR(20) NOT NULL
        CONSTRAINT DF_Reservas_estado DEFAULT (N'pendiente'),
    CONSTRAINT PK_Reservas PRIMARY KEY (reserva_id),
    CONSTRAINT CK_Reservas_estado
        CHECK (estado IN (N'completada', N'cancelada', N'rechazada',
                          N'confirmada', N'aceptada', N'pendiente'))
);
GO

/* Calificaciones */
CREATE TABLE dbo.Calificaciones (
    calificacion_id INT IDENTITY(1,1) NOT NULL,
    reserva_id INT NULL,
    estudiante_correo NVARCHAR(320) NOT NULL,
    tutor_correo NVARCHAR(320) NOT NULL,
    puntuacion TINYINT NOT NULL,
    comentario NVARCHAR(1000) NULL,
    fecha DATETIME2(0) NOT NULL
        CONSTRAINT DF_Calificaciones_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Calificaciones PRIMARY KEY (calificacion_id),
    CONSTRAINT CK_Calificaciones_puntuacion CHECK (puntuacion BETWEEN 1 AND 5)
);
GO

/* Índices */
CREATE NONCLUSTERED INDEX IX_Calificaciones_estudiante_fecha
    ON dbo.Calificaciones (estudiante_correo, fecha DESC);
GO

CREATE NONCLUSTERED INDEX IX_Calificaciones_tutor
    ON dbo.Calificaciones (tutor_correo, puntuacion);
GO

CREATE NONCLUSTERED INDEX IX_Reservas_estudiante_fecha
    ON dbo.Reservas (estudiante_correo, fecha_inicio DESC);
GO

/* Datos de ejemplo. Las contraseñas de prueba deben manejarse con cuidado.
   La cuenta tutorprueba usa un texto temporal como en el script original;
   cambia esto por un hash válido si tu aplicación verifica contraseñas con password_verify(). */
SET IDENTITY_INSERT dbo.Usuarios ON;
GO

INSERT INTO dbo.Usuarios (id, nombre, correo, contrasena, rol)
VALUES
(1, 'Miguel', 'correod1@gmail.com',
 '$2y$10$aKvOxDlrCxCRMCNecjtUiuqlQRSP2.uNufCy7szs2xEqjiG.sQOI6', 'estudiante'),
(2, 'Miguel', 'miguelca@gmail.com',
 '$2y$10$TlIN88W4OIuTTbbaHYFGreG3M/oZzgHiA6sd1QAfrOKke/QljBKCu', 'estudiante'),
(3, 'Carlos Mendoza', 'tutorprueba@gmail.com',
 'ClaveTemporal123', 'tutor'),
(5, 'TutorP', 'tutorprueba1@gmail.com',
 '$2y$10$Nn7scelab314zQ2jLOZw7OLU1CdjKQZ0H0IW0stFCAYu5nE4Pxjmm', 'tutor');
GO

SET IDENTITY_INSERT dbo.Usuarios OFF;
GO

INSERT INTO dbo.TutorPerfiles (tutor_correo, materia, precio_hora, modalidad)
VALUES
(N'tutorprueba@gmail.com', N'Matemáticas', 25000.00, N'online'),
(N'tutorprueba1@gmail.com', N'ingles', 25.00, N'online');
GO

PRINT N'La base de datos TutoOnline y sus tablas se crearon correctamente.';
GO
