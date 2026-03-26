USE inventarios
GO

DROP PROCEDURE IF EXISTS sp_catalogo;
GO

CREATE PROCEDURE sp_catalogo
    @operacion CHAR(1),
    @tabla CHAR(3)
AS
BEGIN
    SET NOCOUNT ON;

    -- Consulta de catalogos
    IF @operacion = 'Q'
    BEGIN
        -- Catalogos
        IF @tabla IN ('EOB', 'GEN', 'RAN', 'PLA')
        BEGIN
            SELECT id_catalogo,
                   descripcion
            FROM catalogo
            WHERE id_tabla = @tabla
        END

        -- Autor
        IF @tabla = 'AUT'
        BEGIN
            SELECT id_autor,
                   nombres
            FROM autor
        END

        -- Carrera
        IF @tabla = 'CAR'
        BEGIN
            SELECT id_carrera,
                   nombre
            FROM carrera
        END

        -- Obra
        IF @tabla = 'OBR'
        BEGIN
            SELECT id_obra,
                   titulo
            FROM obra
            WHERE id_estado = 'P'
        END

        RETURN;
    END
END;
GO