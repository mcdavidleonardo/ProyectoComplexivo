USE master
GO

DROP DATABASE inventarios
GO

CREATE DATABASE inventarios;
GO

USE inventarios;
GO

CREATE TABLE tabla (
    id_tabla CHAR(3) NOT NULL,
    descripcion VARCHAR(100) NOT NULL,
    CONSTRAINT PK_tabla PRIMARY KEY (id_tabla)
);

CREATE TABLE catalogo (
    id_catalogo VARCHAR(5) NOT NULL,
    id_tabla CHAR(3) NOT NULL,
    descripcion VARCHAR(100) NOT NULL,
    CONSTRAINT PK_catalogo PRIMARY KEY (id_catalogo, id_tabla),
    CONSTRAINT FK_catalogo_tabla FOREIGN KEY (id_tabla) REFERENCES tabla(id_tabla)
);

CREATE TABLE rol (
    id_rol CHAR(3) NOT NULL,
    descripcion VARCHAR(50) NOT NULL,
    CONSTRAINT PK_rol PRIMARY KEY (id_rol)
);

CREATE TABLE usuario (
    id_usuario INT IDENTITY(1,1) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    clave VARCHAR(255) NOT NULL,
    CONSTRAINT PK_usuario PRIMARY KEY (id_usuario),
    CONSTRAINT UQ_usuario_email UNIQUE (email)
);

CREATE TABLE usuario_rol (
    id_usuariorol INT IDENTITY(1,1) NOT NULL,
    id_usuario INT NOT NULL,
    id_rol CHAR(3) NOT NULL,
    CONSTRAINT PK_usuario_rol PRIMARY KEY (id_usuariorol),
    CONSTRAINT FK_usuario_rol_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario),
    CONSTRAINT FK_usuario_rol_rol FOREIGN KEY (id_rol) REFERENCES rol(id_rol),
    CONSTRAINT UQ_usuario_rol UNIQUE (id_usuario, id_rol)
);

CREATE TABLE autor (
    id_autor INT IDENTITY(1,1) NOT NULL,
    nombres VARCHAR(150) NOT NULL,
    CONSTRAINT PK_autor PRIMARY KEY (id_autor)
);

CREATE TABLE carrera (
    id_carrera INT IDENTITY(1,1) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    CONSTRAINT PK_carrera PRIMARY KEY (id_carrera)
);

CREATE TABLE obra (
    id_obra INT IDENTITY(1,1) NOT NULL,
    id_autor INT NOT NULL,
    id_carrera INT NOT NULL,
    titulo VARCHAR(250) NOT NULL,
    -- Para ID_ESTADO 'EOB'
    id_estado VARCHAR(5) NOT NULL,
    _ref_eob AS CAST('EOB' AS CHAR(3)) PERSISTED,
    -- Para ID_GENERO 'GEN'
    id_genero VARCHAR(5) NOT NULL,
    _ref_gen AS CAST('GEN' AS CHAR(3)) PERSISTED,
    -- Para ID_CLASIFICACION 'RAN'
    id_clasificacion VARCHAR(5) NOT NULL,
    _ref_ran AS CAST('RAN' AS CHAR(3)) PERSISTED,
    CONSTRAINT PK_obra PRIMARY KEY (id_obra),
    CONSTRAINT FK_obra_autor FOREIGN KEY (id_autor) REFERENCES autor(id_autor),
    CONSTRAINT FK_obra_carrera FOREIGN KEY (id_carrera) REFERENCES carrera(id_carrera),
    CONSTRAINT FK_obra_cat_estado FOREIGN KEY (id_estado, _ref_eob) REFERENCES catalogo (id_catalogo, id_tabla),
    CONSTRAINT FK_obra_cat_genero FOREIGN KEY (id_genero, _ref_gen) REFERENCES catalogo (id_catalogo, id_tabla),
    CONSTRAINT FK_obra_cat_ran FOREIGN KEY (id_clasificacion, _ref_ran) REFERENCES catalogo (id_catalogo, id_tabla)
);

CREATE TABLE lote (
    id_lote INT IDENTITY(1,1) NOT NULL,
    id_obra INT NOT NULL,
    edicion VARCHAR(50) NOT NULL,
    -- Para ID_PLATAFORMA 'PLA'
    id_plataforma VARCHAR(5) NOT NULL,
    _ref_pla AS CAST('PLA' AS CHAR(3)) PERSISTED,
    factor_ganancia DECIMAL(5,2) NOT NULL,
    costo_unitario DECIMAL(18,2) NOT NULL,
    precio_unitario DECIMAL(18,2) NOT NULL,
    stock INT NOT NULL,
    CONSTRAINT PK_lote PRIMARY KEY (id_lote),
    CONSTRAINT FK_lote_obra FOREIGN KEY (id_obra) REFERENCES obra(id_obra),
    CONSTRAINT FK_lote_catalogo_pla FOREIGN KEY (id_plataforma, _ref_pla) REFERENCES catalogo (id_catalogo, id_tabla)
);

CREATE TABLE trn_auditoria (
    id_tran INT IDENTITY(1,1) NOT NULL,
    id_obra INT NULL,
    id_lote INT NULL,
    id_usuario INT NOT NULL,
    fecha DATETIME DEFAULT GETDATE() NOT NULL,
    -- Para ID_ACCION 'TRN'
    id_accion VARCHAR(5) NOT NULL,
    _ref_trn AS CAST('TRN' AS CHAR(3)) PERSISTED,
    -- Para ID_ESTADO 'EOB'
    id_estado VARCHAR(5) NULL,
    _ref_eob AS CAST('EOB' AS CHAR(3)) PERSISTED,
    precio_anterior DECIMAL(18,2) NULL,
    precio_unitario DECIMAL(18,2) NULL,
    cantidad INT NULL,
    stock_final INT NULL,
    valor_total DECIMAL(18,2) NULL,
    CONSTRAINT PK_trn_auditoria PRIMARY KEY (id_tran),
    CONSTRAINT FK_auditoria_obra FOREIGN KEY (id_obra) REFERENCES obra(id_obra),
    CONSTRAINT FK_auditoria_lote FOREIGN KEY (id_lote) REFERENCES lote(id_lote),
    CONSTRAINT FK_auditoria_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario),
    CONSTRAINT FK_auditoria_cat_accion FOREIGN KEY (id_accion, _ref_trn) REFERENCES catalogo (id_catalogo, id_tabla),
    CONSTRAINT FK_auditoria_cat_estado FOREIGN KEY (id_estado, _ref_eob) REFERENCES catalogo (id_catalogo, id_tabla)
);

GO
