USE inventarios
GO

DROP PROCEDURE IF EXISTS sp_lote;
GO

CREATE PROCEDURE sp_lote
    @operacion CHAR(1),            -- 'I' (Insertar), 'A' (Actualizar)
    @id_obra INT = NULL,
    @edicion VARCHAR(50) = NULL,
    @id_plataforma VARCHAR(5) = NULL,
    @costo_unitario DECIMAL(18,2) = NULL,
    @stock INT = NULL,
    @email_usuario VARCHAR(150) = NULL,
    @cantidad INT = NULL,
    @id_lote INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @factor_ganancia DECIMAL(5,2) = 0.30,
            @precio_calculado DECIMAL(18,2),
            @precio_unitario DECIMAL(18,2),
            @precio_anterior DECIMAL(18,2),
            @nuevo_id_lote INT,
            @id_usuario INT,
            @w_id_obra INT,
            @stock_actual INT

    -- Cálculo del PVP
    SET @precio_calculado = @costo_unitario * (1 + @factor_ganancia);
    
    -- Busqueda de obras listas para la venta
    IF @operacion = 'S'
    BEGIN
        SELECT 
            l.id_lote,
            o.titulo,
            a.nombres AS autor,
            c.nombre AS carrera,
            (SELECT c.descripcion FROM catalogo AS c
             WHERE c.id_tabla = 'EOB'
             AND id_catalogo = o.id_estado) AS estado,
            (SELECT c.descripcion FROM catalogo AS c
             WHERE c.id_tabla = 'GEN'
             AND id_catalogo = o.id_genero) AS genero,
            (SELECT c.descripcion FROM catalogo AS c
             WHERE c.id_tabla = 'RAN'
             AND id_catalogo = o.id_clasificacion) AS clasificacion,
            l.edicion,
            (SELECT c.descripcion FROM catalogo AS c
             WHERE c.id_tabla = 'PLA'
             AND id_catalogo = l.id_plataforma) AS plataforma,
            l.precio_unitario AS precio,
            l.stock
        FROM lote l
        INNER JOIN obra o ON l.id_obra = o.id_obra
        INNER JOIN autor a ON o.id_autor = a.id_autor
        INNER JOIN carrera c ON o.id_carrera = c.id_carrera
        WHERE o.id_estado = 'P' AND l.stock > 0
        RETURN;
    END

    -- Registro de lote
    IF @operacion = 'I'
    BEGIN

        IF @id_obra IS NULL
        BEGIN
            RAISERROR('Debe proporcionar el @id_obra para registrar.', 16, 1);
            RETURN;
        END

        IF @email_usuario IS NULL
        BEGIN
            RAISERROR('Debe proporcionar el ID de usuario(email) para registrar.', 16, 1);
            RETURN;
        END

        IF @edicion IS NULL OR @id_plataforma IS NULL
        BEGIN
            RAISERROR('Para crear un lote, la edición y plataforma son obligatorias.', 16, 1);
            RETURN;
        END

        IF @costo_unitario IS NULL OR @stock IS NULL
        BEGIN
            RAISERROR('Para crear un lote, el costo y stock son obligatorios.', 16, 1);
            RETURN;
        END

        -- Validación de que el libro este en estado publicado (P)
        IF NOT EXISTS (SELECT 1 FROM obra WHERE id_obra = @id_obra and id_estado = 'P')
        BEGIN
            RAISERROR('La obra no se encuentra publicada.', 16, 1);
            RETURN;
        END

        -- Validación de edicion
        IF EXISTS (SELECT 1 FROM lote
                   WHERE edicion = @edicion
                   AND id_obra = @id_obra
                   AND id_plataforma = @id_plataforma)
        BEGIN
            RAISERROR('La edición [%s] para la obra ya existe', 16, 1, @edicion);
            RETURN;
        END
    END

    -- Actualizacion de stock
    IF @operacion = 'A'
    BEGIN
        IF @id_lote IS NULL
        BEGIN
            RAISERROR('Debe proporcionar el id_lote para actualizar.', 16, 1);
            RETURN;
        END

        IF @email_usuario IS NULL
        BEGIN
            RAISERROR('Debe proporcionar el ID de usuario(email) para actualizar.', 16, 1);
            RETURN;
        END

        IF @costo_unitario IS NULL OR @stock IS NULL
        BEGIN
            RAISERROR('Para actualizar un lote, el costo y stock son obligatorios.', 16, 1);
            RETURN;
        END

        -- Se obtiene el ID de obra
        select @w_id_obra = id_obra,
               @precio_anterior = precio_unitario,
               @stock_actual = stock
        from lote
        where id_lote = @id_lote
    END

    -- Venta de Obra
    IF @operacion = 'B'
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM lote WHERE id_lote = @id_lote)
        BEGIN
            RAISERROR('El lote [%d] no existe.', 16, 1, @id_lote);
            RETURN;
        END
    
        IF @cantidad IS NULL OR @cantidad <= 0
        BEGIN
            RAISERROR('La cantidad ingresada [%d] es incorrecta.', 16, 1, @cantidad);
            RETURN;
        END

        SELECT @stock_actual = stock FROM lote WHERE id_lote = @id_lote;
    
        IF @stock_actual < @cantidad
        BEGIN
            RAISERROR('Stock actual [%d] insuficiente para ejecutar la transaccion ([%d]).', 16, 1, @stock_actual, @cantidad);
            RETURN;
        END

        -- Se obtiene el ID de obra
        select @w_id_obra = id_obra,
               @precio_unitario = precio_unitario
        from lote
        where id_lote = @id_lote

    END

    -- Se obtiene el ID de usuario
    select @id_usuario = id_usuario
    from usuario
    where email = @email_usuario

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @operacion = 'I'
        BEGIN
            
            INSERT INTO lote (id_obra, edicion, id_plataforma, factor_ganancia, costo_unitario, precio_unitario, stock)
            VALUES (@id_obra, @edicion, @id_plataforma, @factor_ganancia, @costo_unitario, @precio_calculado, @stock);

            SET @nuevo_id_lote = SCOPE_IDENTITY();

            INSERT INTO trn_auditoria (id_obra, id_lote, id_usuario, id_accion, precio_unitario, stock_final)
            VALUES (@id_obra, @nuevo_id_lote, @id_usuario, 'TR02', @precio_calculado, @stock);

        END

        IF @operacion = 'A'
        BEGIN
            
            UPDATE lote
            SET costo_unitario = @costo_unitario,
                precio_unitario = @precio_calculado,
                stock = stock + @stock
            WHERE id_lote = @id_lote;

            INSERT INTO trn_auditoria (id_obra, id_lote, id_usuario, id_accion, precio_anterior, precio_unitario, stock_final)
            VALUES (@w_id_obra, @id_lote, @id_usuario, 'TR02', @precio_anterior, @precio_calculado, (@stock_actual + @stock));

        END

        IF @operacion = 'B'
        BEGIN
        
            UPDATE lote 
            SET stock = stock - @cantidad 
            WHERE id_lote = @id_lote;
        
            INSERT INTO trn_auditoria(id_obra, id_lote, id_usuario, id_accion, precio_unitario, cantidad, stock_final, valor_total)
            VALUES (@w_id_obra, @id_lote, @id_usuario, 'TR04', @precio_unitario, @cantidad, (@stock_actual - @cantidad), (@precio_unitario*@cantidad));

            SELECT stock AS nuevo_stock FROM lote WHERE id_lote = @id_lote;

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