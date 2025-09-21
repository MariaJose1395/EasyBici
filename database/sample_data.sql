-- EasyBici Sample Data
-- Datos de ejemplo para el sistema de alquiler de bicicletas

USE easybici;

-- Insertar datos de ejemplo en usuarios
INSERT INTO usuarios (nombre, apellido, email, telefono, estado) VALUES
('Juan', 'Pérez', 'juan.perez@email.com', '+34666123456', 'activo'),
('María', 'González', 'maria.gonzalez@email.com', '+34666234567', 'activo'),
('Carlos', 'Rodríguez', 'carlos.rodriguez@email.com', '+34666345678', 'activo'),
('Ana', 'López', 'ana.lopez@email.com', '+34666456789', 'activo'),
('Luis', 'Martín', 'luis.martin@email.com', '+34666567890', 'inactivo');

-- Insertar datos de ejemplo en estaciones
INSERT INTO estaciones (nombre, direccion, latitud, longitud, capacidad_total, estado, fecha_instalacion) VALUES
('Plaza Mayor', 'Plaza Mayor, 1, Madrid', 40.4165000, -3.7025600, 20, 'activa', '2023-01-15'),
('Puerta del Sol', 'Puerta del Sol, Madrid', 40.4169473, -3.7035285, 25, 'activa', '2023-01-20'),
('Retiro', 'Parque del Retiro, Madrid', 40.4152775, -3.6844979, 30, 'activa', '2023-02-01'),
('Atocha', 'Estación de Atocha, Madrid', 40.4063435, -3.6892913, 15, 'mantenimiento', '2023-02-10'),
('Gran Vía', 'Gran Vía, 1, Madrid', 40.4200447, -3.7025642, 18, 'activa', '2023-02-15');

-- Insertar datos de ejemplo en bicicletas
INSERT INTO bicicletas (numero_serie, modelo, año_fabricacion, estado, id_estacion_actual, fecha_ultimo_mantenimiento, kilometraje_total) VALUES
('EB001', 'CityBike Pro', 2023, 'disponible', 1, '2023-11-01', 450.50),
('EB002', 'CityBike Pro', 2023, 'disponible', 1, '2023-10-28', 320.75),
('EB003', 'EcoBike Urban', 2023, 'en_uso', NULL, '2023-11-05', 180.25),
('EB004', 'CityBike Pro', 2022, 'disponible', 2, '2023-10-30', 890.00),
('EB005', 'EcoBike Urban', 2023, 'mantenimiento', NULL, '2023-10-25', 675.50),
('EB006', 'CityBike Pro', 2023, 'disponible', 2, '2023-11-02', 225.75),
('EB007', 'EcoBike Urban', 2022, 'disponible', 3, '2023-10-29', 1120.25),
('EB008', 'CityBike Pro', 2023, 'disponible', 3, '2023-11-01', 95.00),
('EB009', 'EcoBike Urban', 2023, 'dañada', NULL, '2023-10-20', 445.50),
('EB010', 'CityBike Pro', 2023, 'disponible', 5, '2023-11-03', 310.75);

-- Insertar datos de ejemplo en tarifas
INSERT INTO tarifas (nombre, descripcion, precio_por_minuto, precio_base, minutos_gratis, fecha_vigencia_inicio, fecha_vigencia_fin, estado) VALUES
('Tarifa Básica', 'Tarifa estándar para usuarios ocasionales', 0.15, 1.00, 5, '2023-01-01', NULL, 'activa'),
('Tarifa Estudiante', 'Tarifa reducida para estudiantes', 0.10, 0.50, 10, '2023-01-01', NULL, 'activa'),
('Tarifa Premium', 'Tarifa para suscriptores premium', 0.05, 0.00, 30, '2023-01-01', NULL, 'activa'),
('Tarifa Nocturna', 'Tarifa especial para uso nocturno', 0.08, 0.75, 15, '2023-01-01', '2023-12-31', 'inactiva');

-- Insertar datos de ejemplo en alquileres
INSERT INTO alquileres (id_usuario, id_bicicleta, id_estacion_inicio, id_estacion_fin, fecha_inicio, fecha_fin, duracion_minutos, costo_total, estado) VALUES
(1, 1, 1, 2, '2023-11-15 09:00:00', '2023-11-15 09:25:00', 25, 4.75, 'finalizado'),
(2, 2, 1, 3, '2023-11-15 10:30:00', '2023-11-15 11:15:00', 45, 7.75, 'finalizado'),
(3, 4, 2, 1, '2023-11-15 14:20:00', '2023-11-15 14:50:00', 30, 5.50, 'finalizado'),
(1, 6, 2, 5, '2023-11-16 08:15:00', '2023-11-16 08:45:00', 30, 5.50, 'finalizado'),
(4, 3, 1, NULL, '2023-11-16 16:30:00', NULL, NULL, NULL, 'activo');

-- Insertar datos de ejemplo en pagos
INSERT INTO pagos (id_alquiler, id_tarifa, monto, metodo_pago, fecha_pago, estado, referencia_transaccion) VALUES
(1, 1, 4.75, 'tarjeta_credito', '2023-11-15 09:25:30', 'completado', 'TXN001234567'),
(2, 1, 7.75, 'tarjeta_debito', '2023-11-15 11:15:45', 'completado', 'TXN001234568'),
(3, 2, 5.50, 'tarjeta_credito', '2023-11-15 14:50:20', 'completado', 'TXN001234569'),
(4, 1, 5.50, 'transferencia', '2023-11-16 08:45:10', 'completado', 'TXN001234570');

-- Insertar datos de ejemplo en mantenimiento
INSERT INTO mantenimiento (id_bicicleta, tipo_mantenimiento, descripcion, fecha_inicio, fecha_fin, costo, tecnico_responsable, estado) VALUES
(5, 'correctivo', 'Reparación de frenos delanteros', '2023-11-10 10:00:00', '2023-11-10 12:30:00', 25.50, 'José García', 'completado'),
(9, 'correctivo', 'Cambio de cadena y revisión general', '2023-11-12 09:00:00', NULL, NULL, 'María Fernández', 'en_proceso'),
(1, 'preventivo', 'Mantenimiento preventivo mensual', '2023-11-01 08:00:00', '2023-11-01 09:30:00', 15.00, 'José García', 'completado'),
(7, 'revision', 'Revisión completa del sistema de frenos', '2023-11-14 14:00:00', '2023-11-14 15:45:00', 20.00, 'Carlos Ruiz', 'completado');