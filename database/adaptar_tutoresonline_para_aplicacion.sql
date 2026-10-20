/*
    Extiende el esquema tutoresonline compartido para los campos de perfil
    que usa la aplicacion. Es aditivo y no elimina tablas ni datos.
    Ejecutar una sola vez (o volver a ejecutar de forma segura) en tutoresonline.
*/

USE [tutoresonline];
GO

IF OBJECT_ID(N'dbo.tutores', N'U') IS NULL
    THROW 50020, 'No existe dbo.tutores en tutoresonline.', 1;
GO

IF COL_LENGTH(N'dbo.tutores', N'precio_hora') IS NULL
    ALTER TABLE dbo.tutores ADD precio_hora DECIMAL(10, 2) NULL;
GO

IF COL_LENGTH(N'dbo.tutores', N'modalidad') IS NULL
    ALTER TABLE dbo.tutores ADD modalidad NVARCHAR(20) NULL;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.check_constraints
    WHERE name = N'ck_tutores_precio_hora'
      AND parent_object_id = OBJECT_ID(N'dbo.tutores')
)
    ALTER TABLE dbo.tutores
        ADD CONSTRAINT ck_tutores_precio_hora
        CHECK (precio_hora IS NULL OR precio_hora >= 0);
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.check_constraints
    WHERE name = N'ck_tutores_modalidad'
      AND parent_object_id = OBJECT_ID(N'dbo.tutores')
)
    ALTER TABLE dbo.tutores
        ADD CONSTRAINT ck_tutores_modalidad
        CHECK (modalidad IS NULL OR modalidad IN (N'online', N'presencial', N'ambas'));
GO
