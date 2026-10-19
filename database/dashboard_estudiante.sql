/*
    Estructura opcional del dashboard de estudiante para SQL Server.
    Ejecutar en la base de datos TutoOnline.
    El script crea únicamente las tablas que faltan y no elimina ni modifica
    las tablas o datos existentes.

    dbo.TutorPerfiles: los tutores completan aquí sus datos de búsqueda.
    dbo.Reservas: solicitudes y clases asociadas al correo del estudiante.
    dbo.Calificaciones: opiniones reales enviadas por estudiantes.
*/

IF OBJECT_ID(N'dbo.TutorPerfiles', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TutorPerfiles (
        tutor_correo NVARCHAR(320) NOT NULL,
        materia NVARCHAR(120) NOT NULL,
        precio_hora DECIMAL(10, 2) NOT NULL,
        modalidad NVARCHAR(20) NOT NULL,
        CONSTRAINT PK_TutorPerfiles PRIMARY KEY (tutor_correo),
        CONSTRAINT CK_TutorPerfiles_precio CHECK (precio_hora >= 0),
        CONSTRAINT CK_TutorPerfiles_modalidad CHECK (modalidad IN (N'online', N'presencial', N'ambas'))
    );
END;
GO

IF OBJECT_ID(N'dbo.Reservas', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Reservas (
        reserva_id INT IDENTITY(1, 1) NOT NULL,
        estudiante_correo NVARCHAR(320) NOT NULL,
        tutor_correo NVARCHAR(320) NOT NULL,
        materia NVARCHAR(120) NOT NULL,
        fecha_inicio DATETIME2(0) NOT NULL,
        estado NVARCHAR(20) NOT NULL CONSTRAINT DF_Reservas_estado DEFAULT N'pendiente',
        CONSTRAINT PK_Reservas PRIMARY KEY (reserva_id),
        CONSTRAINT CK_Reservas_estado CHECK (estado IN (N'pendiente', N'aceptada', N'confirmada', N'rechazada', N'cancelada', N'completada'))
    );

    CREATE INDEX IX_Reservas_estudiante_fecha
        ON dbo.Reservas (estudiante_correo, fecha_inicio DESC);
END;
GO

IF OBJECT_ID(N'dbo.Calificaciones', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Calificaciones (
        calificacion_id INT IDENTITY(1, 1) NOT NULL,
        reserva_id INT NULL,
        estudiante_correo NVARCHAR(320) NOT NULL,
        tutor_correo NVARCHAR(320) NOT NULL,
        puntuacion TINYINT NOT NULL,
        comentario NVARCHAR(1000) NULL,
        fecha DATETIME2(0) NOT NULL CONSTRAINT DF_Calificaciones_fecha DEFAULT SYSDATETIME(),
        CONSTRAINT PK_Calificaciones PRIMARY KEY (calificacion_id),
        CONSTRAINT CK_Calificaciones_puntuacion CHECK (puntuacion BETWEEN 1 AND 5)
    );

    CREATE INDEX IX_Calificaciones_estudiante_fecha
        ON dbo.Calificaciones (estudiante_correo, fecha DESC);
    CREATE INDEX IX_Calificaciones_tutor
        ON dbo.Calificaciones (tutor_correo, puntuacion);
END;
GO
