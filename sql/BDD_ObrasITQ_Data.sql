USE inventarios;
GO

-- Catálogos
INSERT INTO tabla (id_tabla, descripcion)
VALUES 
    ('TRN', 'Tipo de transacción a ejecutar'),
    ('EOB', 'Estado de una obra literaria'),
    ('GEN', 'Géneros de obra literaria'),
    ('RAN', 'Clasificación o ranking de una obra literaria'),
    ('PLA', 'Tipo de plataforma de venta');

INSERT INTO catalogo (id_catalogo, id_tabla, descripcion)
VALUES 
    ('TR01', 'TRN', 'Mantenimiento de obra literaria'),
    ('TR02', 'TRN', 'Mantenimiento de lote'),
    ('TR03', 'TRN', 'Mantenimiento de usuarios'),
    ('TR04', 'TRN', 'Venta de obra'),
    ('B',    'EOB', 'Borrador'),
    ('E',    'EOB', 'Entregado'),
    ('P',    'EOB', 'Publicado'),
    ('DOC',  'GEN', 'Documental'),
    ('CEX',  'GEN', 'Ciencias Exactas'),
    ('COM',  'GEN', 'Computación'),
    ('TEC',  'GEN', 'Técnico'),
    ('SSS',  'RAN', 'Legendario'),
    ('SS',   'RAN', 'Extremadamente alto'),
    ('S',    'RAN', 'Superior'),
    ('A',    'RAN', 'Alto'),
    ('B',    'RAN', 'Medio'),
    ('C',    'RAN', 'Promedio'),
    ('ON',   'PLA', 'Venta online'),
    ('FI',   'PLA', 'Venta física');

-- Roles
INSERT INTO rol (id_rol, descripcion)
VALUES 
    ('R01', 'Administrador'),
    ('R02', 'Usuario');

-- Autores
INSERT INTO autor (nombres)
VALUES 
    ('Gabriel García Márquez'),
    ('Isabel Allende'),
    ('Jorge Luis Borges'),
    ('Mario Vargas Llosa'),
    ('Julio Cortázar'),
    ('Gabriela Mistral'),
    ('Pablo Neruda'),
    ('Laura Esquivel'),
    ('Carlos Fuentes'),
    ('Elena Poniatowska');

-- Carreras
INSERT INTO carrera (nombre)
VALUES 
    ('Ingeniería de Sistemas'),
    ('Derecho'),
    ('Medicina'),
    ('Administración de Empresas'),
    ('Psicología'),
    ('Arquitectura'),
    ('Comunicación Social'),
    ('Contaduría Pública'),
    ('Ingeniería Civil'),
    ('Diseño Gráfico');

-- Obras
INSERT INTO obra (id_autor, id_carrera, titulo, id_estado, id_genero, id_clasificacion)
VALUES 
    (1, 1, 'Sistemas Operativos en Macondo', 'P', 'COM', 'SSS'),
    (2, 5, 'Psicología de la Identidad Femenina', 'E', 'DOC', 'S'),
    (3, 2, 'El Laberinto Jurídico de los Espejos', 'B', 'TEC', 'SS'),
    (4, 3, 'Anatomía de la Ciudad y los Perros', 'P', 'CEX', 'A'),
    (5, 7, 'Comunicación Social en la Rayuela', 'P', 'DOC', 'SSS'),
    (6, 4, 'Administración de Recursos Poéticos', 'E', 'TEC', 'B'),
    (7, 9, 'Ingeniería Civil en Residencia en la Tierra', 'P', 'TEC', 'S'),
    (8, 8, 'Contabilidad Gastronómica de Laura', 'B', 'DOC', 'C'),
    (9, 6, 'Arquitectura de la Región Transparente', 'P', 'TEC', 'SS'),
    (10, 10, 'Diseño Gráfico y Crónica Periodística', 'E', 'CEX', 'A'),
    (1, 2, 'Leyes del Realismo Mágico', 'P', 'DOC', 'SSS'),
    (3, 1, 'Algoritmos Infinitos de Borges', 'B', 'COM', 'S'),
    (5, 10, 'Estética de los Cronopios', 'P', 'CEX', 'SS'),
    (7, 9, 'Cálculo de Estructuras Nerudianas', 'E', 'TEC', 'A'),
    (2, 5, 'Análisis Terapéutico de Paula', 'P', 'DOC', 'S');

-- Lotes
INSERT INTO lote (id_obra, edicion, id_plataforma, factor_ganancia, costo_unitario, precio_unitario, stock)
VALUES 
    (1,  'Primera Edición', 'ON', 0.30, 100.00, 130.00, 50),
    (2,  'Edición Especial', 'FI', 0.30, 200.00, 260.00, 30),
    (3,  'Reimpresión 2024', 'ON', 0.30, 150.00, 195.00, 100),
    (4,  'Edición Bolsillo', 'FI', 0.30, 80.00,  104.00, 200),
    (5,  'Primera Edición', 'ON', 0.30, 250.00, 325.00, 40),
    (6,  'Edición de Lujo',   'FI', 0.30, 500.00, 650.00, 10),
    (7,  'Segunda Edición',  'ON', 0.30, 120.00, 156.00, 85),
    (8,  'Edición Limitada', 'FI', 0.30, 300.00, 390.00, 15),
    (9,  'Reimpresión 2023', 'ON', 0.30, 180.00, 234.00, 60),
    (10, 'Primera Edición', 'FI', 0.30, 220.00, 286.00, 45),
    (11, 'Edición Conmemorativa', 'ON', 0.30, 350.00, 455.00, 25),
    (12, 'Edición Económica', 'FI', 0.30, 50.00,  65.00,  500),
    (13, 'Segunda Edición',  'ON', 0.30, 140.00, 182.00, 70),
    (14, 'Primera Edición', 'FI', 0.30, 280.00, 364.00, 35),
    (15, 'Edición Digital Pack', 'ON', 0.30, 10.00,  13.00,  1000);

GO