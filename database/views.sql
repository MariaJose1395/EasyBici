-- EasyBici Database Views
-- Vistas útiles para consultas frecuentes

USE easybici;

-- Vista de disponibilidad de bicicletas por estación
CREATE VIEW vista_disponibilidad_estaciones AS
SELECT 
    e.id_estacion,
    e.nombre AS nombre_estacion,
    e.direccion,
    e.capacidad_total,
    COUNT(b.id_bicicleta) AS bicicletas_disponibles,
    (e.capacidad_total - COUNT(b.id_bicicleta)) AS espacios_libres,
    ROUND((COUNT(b.id_bicicleta) / e.capacidad_total) * 100, 2) AS porcentaje_ocupacion
FROM estaciones e
LEFT JOIN bicicletas b ON e.id_estacion = b.id_estacion_actual 
    AND b.estado = 'disponible'
WHERE e.estado = 'activa'
GROUP BY e.id_estacion, e.nombre, e.direccion, e.capacidad_total;

-- Vista de historial de alquileres con detalles
CREATE VIEW vista_historial_alquileres AS
SELECT 
    a.id_alquiler,
    CONCAT(u.nombre, ' ', u.apellido) AS usuario,
    u.email,
    b.numero_serie AS bicicleta,
    b.modelo,
    ei.nombre AS estacion_inicio,
    ef.nombre AS estacion_fin,
    a.fecha_inicio,
    a.fecha_fin,
    a.duracion_minutos,
    a.costo_total,
    a.estado AS estado_alquiler,
    p.metodo_pago,
    p.estado AS estado_pago
FROM alquileres a
JOIN usuarios u ON a.id_usuario = u.id_usuario
JOIN bicicletas b ON a.id_bicicleta = b.id_bicicleta
JOIN estaciones ei ON a.id_estacion_inicio = ei.id_estacion
LEFT JOIN estaciones ef ON a.id_estacion_fin = ef.id_estacion
LEFT JOIN pagos p ON a.id_alquiler = p.id_alquiler;

-- Vista de estadísticas de uso por usuario
CREATE VIEW vista_estadisticas_usuario AS
SELECT 
    u.id_usuario,
    CONCAT(u.nombre, ' ', u.apellido) AS usuario,
    u.email,
    COUNT(a.id_alquiler) AS total_alquileres,
    SUM(a.duracion_minutos) AS minutos_totales,
    AVG(a.duracion_minutos) AS duracion_promedio,
    SUM(a.costo_total) AS gasto_total,
    MAX(a.fecha_inicio) AS ultimo_alquiler,
    u.estado AS estado_usuario
FROM usuarios u
LEFT JOIN alquileres a ON u.id_usuario = a.id_usuario AND a.estado = 'finalizado'
GROUP BY u.id_usuario, u.nombre, u.apellido, u.email, u.estado;

-- Vista de estado de bicicletas
CREATE VIEW vista_estado_bicicletas AS
SELECT 
    b.id_bicicleta,
    b.numero_serie,
    b.modelo,
    b.año_fabricacion,
    b.estado,
    e.nombre AS estacion_actual,
    b.kilometraje_total,
    b.fecha_ultimo_mantenimiento,
    DATEDIFF(CURDATE(), b.fecha_ultimo_mantenimiento) AS dias_sin_mantenimiento,
    COUNT(m.id_mantenimiento) AS mantenimientos_realizados
FROM bicicletas b
LEFT JOIN estaciones e ON b.id_estacion_actual = e.id_estacion
LEFT JOIN mantenimiento m ON b.id_bicicleta = m.id_bicicleta AND m.estado = 'completado'
GROUP BY b.id_bicicleta, b.numero_serie, b.modelo, b.año_fabricacion, b.estado, 
         e.nombre, b.kilometraje_total, b.fecha_ultimo_mantenimiento;

-- Vista de ingresos diarios
CREATE VIEW vista_ingresos_diarios AS
SELECT 
    DATE(p.fecha_pago) AS fecha,
    COUNT(p.id_pago) AS numero_pagos,
    SUM(p.monto) AS ingresos_total,
    AVG(p.monto) AS ingreso_promedio,
    COUNT(DISTINCT a.id_usuario) AS usuarios_unicos
FROM pagos p
JOIN alquileres a ON p.id_alquiler = a.id_alquiler
WHERE p.estado = 'completado'
GROUP BY DATE(p.fecha_pago)
ORDER BY fecha DESC;

-- Vista de alquileres activos
CREATE VIEW vista_alquileres_activos AS
SELECT 
    a.id_alquiler,
    CONCAT(u.nombre, ' ', u.apellido) AS usuario,
    u.telefono,
    b.numero_serie AS bicicleta,
    ei.nombre AS estacion_inicio,
    a.fecha_inicio,
    TIMESTAMPDIFF(MINUTE, a.fecha_inicio, NOW()) AS minutos_transcurridos,
    t.precio_por_minuto,
    (t.precio_base + GREATEST(0, TIMESTAMPDIFF(MINUTE, a.fecha_inicio, NOW()) - t.minutos_gratis) * t.precio_por_minuto) AS costo_estimado
FROM alquileres a
JOIN usuarios u ON a.id_usuario = u.id_usuario
JOIN bicicletas b ON a.id_bicicleta = b.id_bicicleta
JOIN estaciones ei ON a.id_estacion_inicio = ei.id_estacion
JOIN tarifas t ON t.estado = 'activa' AND t.nombre = 'Tarifa Básica'
WHERE a.estado = 'activo';