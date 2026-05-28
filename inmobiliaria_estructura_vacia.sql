-- ============================================================
-- Proyecto inmobiliario - Estructura vacía de tablas
-- Basado en el diagrama proporcionado por Xavier Royes
-- Motor recomendado: MySQL / MariaDB
-- Charset: utf8mb4
-- ============================================================

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET time_zone = "+00:00";

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS propiedad_caracteristicas;
DROP TABLE IF EXISTS propiedad_imagenes;
DROP TABLE IF EXISTS anuncios;
DROP TABLE IF EXISTS direcciones;
DROP TABLE IF EXISTS propiedades;
DROP TABLE IF EXISTS tipos_propiedad;
DROP TABLE IF EXISTS usuario_roles;
DROP TABLE IF EXISTS roles;
DROP TABLE IF EXISTS usuarios;
DROP TABLE IF EXISTS codigos_postales;
DROP TABLE IF EXISTS provincias_es;
DROP TABLE IF EXISTS comunidades_es;
DROP TABLE IF EXISTS paises;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
-- 1. Tablas geográficas
-- ============================================================

CREATE TABLE paises (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre_es VARCHAR(120) NOT NULL,
    nombre_en VARCHAR(120) NULL,
    iso2 CHAR(2) NOT NULL,
    iso3 CHAR(3) NULL,
    prefijo_tel VARCHAR(10) NULL,
    moneda VARCHAR(20) NULL,
    continente VARCHAR(50) NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,

    PRIMARY KEY (id),
    UNIQUE KEY uk_paises_iso2 (iso2),
    UNIQUE KEY uk_paises_iso3 (iso3),
    KEY idx_paises_nombre_es (nombre_es),
    KEY idx_paises_activo (activo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE comunidades_es (
    id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    codigo_ine CHAR(2) NULL,

    PRIMARY KEY (id),
    UNIQUE KEY uk_comunidades_nombre (nombre),
    UNIQUE KEY uk_comunidades_codigo_ine (codigo_ine)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE provincias_es (
    codigo CHAR(2) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    comunidad_id TINYINT UNSIGNED NOT NULL,

    PRIMARY KEY (codigo),
    KEY idx_provincias_nombre (nombre),
    KEY idx_provincias_comunidad_id (comunidad_id),

    CONSTRAINT fk_provincias_comunidad
        FOREIGN KEY (comunidad_id)
        REFERENCES comunidades_es(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE codigos_postales (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo_postal CHAR(5) NOT NULL,
    provincia_codigo CHAR(2) NOT NULL,
    poblacion VARCHAR(150) NOT NULL,
    municipio_id CHAR(5) NULL,

    PRIMARY KEY (id),
    KEY idx_cp_codigo_postal (codigo_postal),
    KEY idx_cp_poblacion (poblacion),
    KEY idx_cp_provincia_codigo (provincia_codigo),
    KEY idx_cp_municipio_id (municipio_id),
    UNIQUE KEY uk_cp_codigo_poblacion_provincia (codigo_postal, poblacion, provincia_codigo),

    CONSTRAINT fk_cp_provincia
        FOREIGN KEY (provincia_codigo)
        REFERENCES provincias_es(codigo)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 2. Usuarios y roles
-- ============================================================

CREATE TABLE usuarios (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    apellidos VARCHAR(150) NULL,
    email VARCHAR(190) NOT NULL,
    telefono VARCHAR(30) NULL,
    pais_id INT UNSIGNED NULL,
    password_hash VARCHAR(255) NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,

    PRIMARY KEY (id),
    UNIQUE KEY uk_usuarios_email (email),
    KEY idx_usuarios_nombre (nombre),
    KEY idx_usuarios_telefono (telefono),
    KEY idx_usuarios_pais_id (pais_id),
    KEY idx_usuarios_activo (activo),

    CONSTRAINT fk_usuarios_pais
        FOREIGN KEY (pais_id)
        REFERENCES paises(id)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE roles (
    id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo VARCHAR(50) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT NULL,

    PRIMARY KEY (id),
    UNIQUE KEY uk_roles_codigo (codigo),
    KEY idx_roles_nombre (nombre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE usuario_roles (
    usuario_id INT UNSIGNED NOT NULL,
    rol_id SMALLINT UNSIGNED NOT NULL,
    fecha_asignacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (usuario_id, rol_id),
    KEY idx_usuario_roles_rol_id (rol_id),

    CONSTRAINT fk_usuario_roles_usuario
        FOREIGN KEY (usuario_id)
        REFERENCES usuarios(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_usuario_roles_rol
        FOREIGN KEY (rol_id)
        REFERENCES roles(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 3. Propiedades
-- ============================================================

CREATE TABLE tipos_propiedad (
    id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo VARCHAR(50) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,

    PRIMARY KEY (id),
    UNIQUE KEY uk_tipos_propiedad_codigo (codigo),
    KEY idx_tipos_propiedad_nombre (nombre),
    KEY idx_tipos_propiedad_activo (activo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE propiedades (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    usuario_id INT UNSIGNED NOT NULL,
    tipo_propiedad_id SMALLINT UNSIGNED NOT NULL,
    referencia VARCHAR(80) NOT NULL,
    titulo VARCHAR(180) NOT NULL,
    descripcion TEXT NULL,
    operacion ENUM('venta','alquiler','renta') NOT NULL,
    precio DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    superficie_m2 DECIMAL(10,2) NULL,
    habitaciones TINYINT UNSIGNED NULL,
    banos DECIMAL(4,1) NULL,
    estado ENUM('borrador','pendiente','publicada','rechazada','inactiva','vendida','alquilada') NOT NULL DEFAULT 'borrador',

    PRIMARY KEY (id),
    UNIQUE KEY uk_propiedades_referencia (referencia),
    KEY idx_propiedades_usuario_id (usuario_id),
    KEY idx_propiedades_tipo_propiedad_id (tipo_propiedad_id),
    KEY idx_propiedades_operacion (operacion),
    KEY idx_propiedades_precio (precio),
    KEY idx_propiedades_estado (estado),
    KEY idx_propiedades_habitaciones (habitaciones),

    CONSTRAINT fk_propiedades_usuario
        FOREIGN KEY (usuario_id)
        REFERENCES usuarios(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_propiedades_tipo
        FOREIGN KEY (tipo_propiedad_id)
        REFERENCES tipos_propiedad(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE direcciones (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    propiedad_id INT UNSIGNED NOT NULL,
    pais_id INT UNSIGNED NOT NULL,
    comunidad_id TINYINT UNSIGNED NULL,
    provincia_codigo CHAR(2) NULL,
    codigo_postal_id INT UNSIGNED NULL,
    codigo_postal CHAR(5) NULL,
    poblacion VARCHAR(150) NULL,
    direccion VARCHAR(255) NOT NULL,
    latitud DECIMAL(10,8) NULL,
    longitud DECIMAL(11,8) NULL,

    PRIMARY KEY (id),
    UNIQUE KEY uk_direcciones_propiedad_id (propiedad_id),
    KEY idx_direcciones_pais_id (pais_id),
    KEY idx_direcciones_comunidad_id (comunidad_id),
    KEY idx_direcciones_provincia_codigo (provincia_codigo),
    KEY idx_direcciones_codigo_postal_id (codigo_postal_id),
    KEY idx_direcciones_codigo_postal (codigo_postal),
    KEY idx_direcciones_poblacion (poblacion),
    KEY idx_direcciones_lat_lng (latitud, longitud),

    CONSTRAINT fk_direcciones_propiedad
        FOREIGN KEY (propiedad_id)
        REFERENCES propiedades(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_direcciones_pais
        FOREIGN KEY (pais_id)
        REFERENCES paises(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_direcciones_comunidad
        FOREIGN KEY (comunidad_id)
        REFERENCES comunidades_es(id)
        ON UPDATE CASCADE
        ON DELETE SET NULL,

    CONSTRAINT fk_direcciones_provincia
        FOREIGN KEY (provincia_codigo)
        REFERENCES provincias_es(codigo)
        ON UPDATE CASCADE
        ON DELETE SET NULL,

    CONSTRAINT fk_direcciones_codigo_postal
        FOREIGN KEY (codigo_postal_id)
        REFERENCES codigos_postales(id)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 4. Anuncios e imágenes
-- ============================================================

CREATE TABLE anuncios (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    propiedad_id INT UNSIGNED NOT NULL,
    slug VARCHAR(190) NOT NULL,
    titulo VARCHAR(180) NOT NULL,
    descripcion_publica TEXT NULL,
    estado ENUM('borrador','pendiente','publicado','pausado','rechazado','finalizado') NOT NULL DEFAULT 'borrador',
    destacado BOOLEAN NOT NULL DEFAULT FALSE,
    visitas INT UNSIGNED NOT NULL DEFAULT 0,
    fecha_publicacion DATETIME NULL,

    PRIMARY KEY (id),
    UNIQUE KEY uk_anuncios_slug (slug),
    KEY idx_anuncios_propiedad_id (propiedad_id),
    KEY idx_anuncios_estado (estado),
    KEY idx_anuncios_destacado (destacado),
    KEY idx_anuncios_fecha_publicacion (fecha_publicacion),
    KEY idx_anuncios_visitas (visitas),

    CONSTRAINT fk_anuncios_propiedad
        FOREIGN KEY (propiedad_id)
        REFERENCES propiedades(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE propiedad_imagenes (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    propiedad_id INT UNSIGNED NOT NULL,
    ruta_imagen VARCHAR(255) NOT NULL,
    alt_text VARCHAR(180) NULL,
    principal BOOLEAN NOT NULL DEFAULT FALSE,
    orden SMALLINT UNSIGNED NOT NULL DEFAULT 0,

    PRIMARY KEY (id),
    KEY idx_propiedad_imagenes_propiedad_id (propiedad_id),
    KEY idx_propiedad_imagenes_principal (principal),
    KEY idx_propiedad_imagenes_orden (orden),

    CONSTRAINT fk_propiedad_imagenes_propiedad
        FOREIGN KEY (propiedad_id)
        REFERENCES propiedades(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 5. Características de propiedades
-- ============================================================

CREATE TABLE caracteristicas (
    id SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
    codigo VARCHAR(50) NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    categoria VARCHAR(80) NULL,
    icono VARCHAR(100) NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,

    PRIMARY KEY (id),
    UNIQUE KEY uk_caracteristicas_codigo (codigo),
    KEY idx_caracteristicas_nombre (nombre),
    KEY idx_caracteristicas_categoria (categoria),
    KEY idx_caracteristicas_activo (activo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE propiedad_caracteristicas (
    propiedad_id INT UNSIGNED NOT NULL,
    caracteristica_id SMALLINT UNSIGNED NOT NULL,
    valor VARCHAR(255) NULL,

    PRIMARY KEY (propiedad_id, caracteristica_id),
    KEY idx_propiedad_caracteristicas_caracteristica_id (caracteristica_id),

    CONSTRAINT fk_propiedad_caracteristicas_propiedad
        FOREIGN KEY (propiedad_id)
        REFERENCES propiedades(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_propiedad_caracteristicas_caracteristica
        FOREIGN KEY (caracteristica_id)
        REFERENCES caracteristicas(id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- Fin de estructura.
-- No contiene INSERTS: todas las tablas quedan vacías.
-- ============================================================
