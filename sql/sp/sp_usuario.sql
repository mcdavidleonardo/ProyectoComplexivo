USE inventarios
GO

DROP PROCEDURE IF EXISTS sp_usuario;
GO

CREATE PROCEDURE sp_usuario
    @operacion CHAR(1),   -- 'I' para Insertar, 'Q' para Consulta (Query)
    @id_rol CHAR(3) = NULL,
    @nombre VARCHAR(100) = NULL,
    @email VARCHAR(150),
    @clave VARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Variables para capturar IDs generados
    DECLARE @id_usuario INT;

    -- Devuelve datos de usuario por email y clave
    IF @operacion = 'Q'
    BEGIN
        SELECT u.nombre, ur.id_rol 
        FROM usuario u
        INNER JOIN usuario_rol ur ON u.id_usuario = ur.id_usuario
        WHERE u.email = @email
        AND u.clave = @clave
        RETURN;
    END

    -- Devuelve usuario que coincide con correo
    IF @operacion = 'V'
    BEGIN
        SELECT u.nombre, ur.id_rol, u.clave
        FROM usuario u
        INNER JOIN usuario_rol ur ON u.id_usuario = ur.id_usuario
        WHERE u.email = @email
        RETURN;
    END

    -- Registra nuevo usuario con rol
    IF @operacion = 'I'
    BEGIN
        -- Validacón de rol
        IF NOT EXISTS (SELECT 1 FROM rol WHERE id_rol = @id_rol)
        BEGIN
            RAISERROR('El id_rol [%s] no es válido.', 16, 1, @id_rol);
            RETURN;
        END
        
        -- Validación de existencia de email
        IF EXISTS (SELECT 1 FROM usuario WHERE email = @email)
        BEGIN
            RAISERROR('El correo [%s] ya está registrado.', 16, 1, @email);
            RETURN;
        END
        
        BEGIN TRY
            BEGIN TRANSACTION;
        
            -- Registro de usuario
            INSERT INTO usuario (nombre, email, clave)
            VALUES (@nombre, @email, @clave);
        
            SET @id_usuario = SCOPE_IDENTITY();
        
            -- Registro de rol de usuario
            INSERT INTO usuario_rol (id_usuario, id_rol)
            VALUES (@id_usuario, @id_rol);
        
            -- Registro de log de auditoría
            INSERT INTO trn_auditoria(id_usuario, id_accion)
            VALUES (@id_usuario, 'TR03');
        
            COMMIT TRANSACTION;
       
        END TRY
        BEGIN CATCH
            IF @@TRANCOUNT > 0
                ROLLBACK TRANSACTION;
        
            DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
            DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
            DECLARE @ErrorState INT = ERROR_STATE();
        
            -- Se devuelve el error
            RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
        END CATCH
    END
END;
GO