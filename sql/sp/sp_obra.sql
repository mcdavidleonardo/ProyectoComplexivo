USE inventarios
GO

DROP PROCEDURE IF EXISTS sp_obra;
GO

CREATE PROCEDURE sp_obra
    @operacion CHAR(1),            -- 'I' para Insertar, 'A' para Actualizar
    @id_autor INT = NULL,
    @id_carrera INT = NULL,
    @titulo VARCHAR(250) = NULL,
    @id_genero VARCHAR(5) = NULL,
    @id_estado VARCHAR(5) = 'B',   -- Default 'B' (Borrador)
    @id_clasificacion VARCHAR(5) = 'C', -- Default 'C' (Promedio)
    @id_obra INT = NULL,
    @email_usuario VARCHAR(150) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @nuevo_id_obra INT,
            @id_usuario INT

    IF @operacion = 'Q'
    BEGIN

        IF @id_obra IS NULL
        BEGIN
            RAISERROR('Debe proporcionar el id_obra.', 16, 1);
            RETURN;
        END

        SELECT 
            id_obra,
            titulo,
            id_estado,
            (SELECT c.descripcion FROM catalogo AS c
             WHERE c.id_tabla = 'EOB'
             AND id_catalogo = id_estado) AS estado,
            id_clasificacion,
            (SELECT c.descripcion FROM catalogo AS c
             WHERE c.id_tabla = 'RAN'
             AND id_catalogo = id_clasificacion) AS clasificacion
        FROM obra
        WHERE id_obra = @id_obra
        RETURN;
    END

    IF @operacion = 'S'
    BEGIN
        SELECT 
            o.id_obra,
            l.id_lote,
            o.titulo,
            l.edicion,
            (SELECT c.descripcion FROM catalogo AS c
             WHERE c.id_tabla = 'PLA'
             AND id_catalogo = l.id_plataforma) AS plataforma,
            l.factor_ganancia * 100 AS factor_ganancia,
            l.costo_unitario,
            l.precio_unitario,
            l.stock
        FROM obra o
        INNER JOIN lote l ON o.id_obra = l.id_obra
        WHERE o.id_estado = 'P'
        ORDER BY o.titulo ASC, l.id_lote DESC;
        RETURN;
    END

    IF @operacion = 'I'
    BEGIN
        -- Valida autor, carrera y titulo
        IF @id_autor IS NULL OR @id_carrera IS NULL OR @titulo IS NULL
        BEGIN
            RAISERROR('Para insertar una obra, id_autor, id_carrera y titulo son obligatorios.', 16, 1);
            RETURN;
        END

        -- Validación de existencia de obra por nombre
        IF EXISTS (SELECT 1 FROM obra WHERE titulo = @titulo)
        BEGIN
            RAISERROR('La obra [%s] ya se encuentra registrada.', 16, 1, @titulo);
            RETURN;
        END
    END

    IF @operacion = 'A'
    BEGIN
        IF @id_obra IS NULL
        BEGIN
            RAISERROR('Para actualizar, debe proporcionar el id_obra.', 16, 1);
            RETURN;
        END
    END

    -- Se obtiene el ID de usuario
    select @id_usuario = id_usuario
    from usuario
    where email = @email_usuario

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Ingresar obra
        IF @operacion = 'I'
        BEGIN

            INSERT INTO obra (id_autor, id_carrera, titulo, id_estado, id_genero, id_clasificacion)
            VALUES (@id_autor, @id_carrera, @titulo, @id_estado, @id_genero, @id_clasificacion);

            SET @nuevo_id_obra = SCOPE_IDENTITY();

            -- Log de auditoría
            INSERT INTO trn_auditoria (id_obra, id_usuario, id_accion, id_estado)
            VALUES (@nuevo_id_obra, @id_usuario, 'TR01', @id_estado);

        END

        -- Actualizar obra
        IF @operacion = 'A'
        BEGIN
            
            UPDATE obra
            SET id_estado = @id_estado,
                id_clasificacion = @id_clasificacion
            WHERE id_obra = @id_obra;

            -- Auditoría de Actualización
            INSERT INTO trn_auditoria (id_obra, id_usuario, id_accion, id_estado)
            VALUES (@id_obra, @id_usuario, 'TR01', @id_estado);

        END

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
END;
GO