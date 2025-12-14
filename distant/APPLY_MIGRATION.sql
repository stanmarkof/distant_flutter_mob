-- SQL скрипт для создания таблицы UserActions
-- Выполните этот скрипт в вашей базе данных SQL Server

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[UserActions]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[UserActions] (
        [Id] int IDENTITY(1,1) NOT NULL,
        [UserId] int NOT NULL,
        [UserName] nvarchar(max) NOT NULL,
        [ActionType] nvarchar(max) NOT NULL,
        [Description] nvarchar(max) NOT NULL,
        [Timestamp] datetime2 NOT NULL,
        [AdditionalData] nvarchar(max) NULL,
        CONSTRAINT [PK_UserActions] PRIMARY KEY ([Id])
    );
END
GO

