-- EasyBici Database Schema
-- Sistema de alquiler de bicicletas

-- Crear base de datos
CREATE DATABASE IF NOT EXISTS easybici;
USE easybici;

-- Tabla de usuarios
CREATE TABLE usuarios (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    telefono VARCHAR(20),
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estado ENUM('activo', 'inactivo', 'suspendido') DEFAULT 'activo',
    INDEX idx_email (email),
    INDEX idx_estado (estado)
);

-- Tabla de estaciones
CREATE TABLE estaciones (
    id_estacion INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    direccion VARCHAR(255) NOT NULL,
    latitud DECIMAL(10, 8) NOT NULL,
    longitud DECIMAL(11, 8) NOT NULL,
    capacidad_total INT NOT NULL,
    estado ENUM('activa', 'mantenimiento', 'fuera_de_servicio') DEFAULT 'activa',
    fecha_instalacion DATE,
    INDEX idx_ubicacion (latitud, longitud),
    INDEX idx_estado (estado)
);

-- Tabla de bicicletas
CREATE TABLE bicicletas (
    id_bicicleta INT AUTO_INCREMENT PRIMARY KEY,
    numero_serie VARCHAR(50) UNIQUE NOT NULL,
    modelo VARCHAR(100),
    año_fabricacion YEAR,
    estado ENUM('disponible', 'en_uso', 'mantenimiento', 'dañada') DEFAULT 'disponible',
    id_estacion_actual INT,
    fecha_ultimo_mantenimiento DATE,
    kilometraje_total DECIMAL(10, 2) DEFAULT 0.00,
    FOREIGN KEY (id_estacion_actual) REFERENCES estaciones(id_estacion),
    INDEX idx_estado (estado),
    INDEX idx_estacion (id_estacion_actual),
    INDEX idx_numero_serie (numero_serie)
);

-- Tabla de alquileres
CREATE TABLE alquileres (
    id_alquiler INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT NOT NULL,
    id_bicicleta INT NOT NULL,
    id_estacion_inicio INT NOT NULL,
    id_estacion_fin INT,
    fecha_inicio TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_fin TIMESTAMP NULL,
    duracion_minutos INT,
    costo_total DECIMAL(10, 2),
    estado ENUM('activo', 'finalizado', 'cancelado') DEFAULT 'activo',
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario),
    FOREIGN KEY (id_bicicleta) REFERENCES bicicletas(id_bicicleta),
    FOREIGN KEY (id_estacion_inicio) REFERENCES estaciones(id_estacion),
    FOREIGN KEY (id_estacion_fin) REFERENCES estaciones(id_estacion),
    INDEX idx_usuario (id_usuario),
    INDEX idx_bicicleta (id_bicicleta),
    INDEX idx_fecha_inicio (fecha_inicio),
    INDEX idx_estado (estado)
);

-- Tabla de tarifas
CREATE TABLE tarifas (
    id_tarifa INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    precio_por_minuto DECIMAL(5, 2) NOT NULL,
    precio_base DECIMAL(10, 2) DEFAULT 0.00,
    minutos_gratis INT DEFAULT 0,
    fecha_vigencia_inicio DATE NOT NULL,
    fecha_vigencia_fin DATE,
    estado ENUM('activa', 'inactiva') DEFAULT 'activa',
    INDEX idx_vigencia (fecha_vigencia_inicio, fecha_vigencia_fin),
    INDEX idx_estado (estado)
);

-- Tabla de pagos
CREATE TABLE pagos (
    id_pago INT AUTO_INCREMENT PRIMARY KEY,
    id_alquiler INT NOT NULL,
    id_tarifa INT NOT NULL,
    monto DECIMAL(10, 2) NOT NULL,
    metodo_pago ENUM('tarjeta_credito', 'tarjeta_debito', 'efectivo', 'transferencia') NOT NULL,
    fecha_pago TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estado ENUM('pendiente', 'completado', 'fallido', 'reembolsado') DEFAULT 'pendiente',
    referencia_transaccion VARCHAR(100),
    FOREIGN KEY (id_alquiler) REFERENCES alquileres(id_alquiler),
    FOREIGN KEY (id_tarifa) REFERENCES tarifas(id_tarifa),
    INDEX idx_alquiler (id_alquiler),
    INDEX idx_fecha_pago (fecha_pago),
    INDEX idx_estado (estado)
);

-- Tabla de mantenimiento
CREATE TABLE mantenimiento (
    id_mantenimiento INT AUTO_INCREMENT PRIMARY KEY,
    id_bicicleta INT NOT NULL,
    tipo_mantenimiento ENUM('preventivo', 'correctivo', 'revision') NOT NULL,
    descripcion TEXT,
    fecha_inicio TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_fin TIMESTAMP NULL,
    costo DECIMAL(10, 2),
    tecnico_responsable VARCHAR(100),
    estado ENUM('programado', 'en_proceso', 'completado', 'cancelado') DEFAULT 'programado',
    FOREIGN KEY (id_bicicleta) REFERENCES bicicletas(id_bicicleta),
    INDEX idx_bicicleta (id_bicicleta),
    INDEX idx_fecha_inicio (fecha_inicio),
    INDEX idx_estado (estado)
);