-- EasyBici Consultas Útiles
-- Consultas de ejemplo para operaciones comunes

USE easybici;

-- 1. Consultar disponibilidad actual de todas las estaciones
SELECT * FROM vista_disponibilidad_estaciones
ORDER BY bicicletas_disponibles DESC;

-- 2. Ver todos los alquileres activos
SELECT * FROM vista_alquileres_activos;

-- 3. Estadísticas de uso por usuario
SELECT * FROM vista_estadisticas_usuario
WHERE total_alquileres > 0
ORDER BY gasto_total DESC;

-- 4. Bicicletas que necesitan mantenimiento (más de 30 días sin mantenimiento)
SELECT * FROM vista_estado_bicicletas
WHERE dias_sin_mantenimiento > 30
   OR kilometraje_total > 1000;

-- 5. Ingresos de los últimos 7 días
SELECT * FROM vista_ingresos_diarios
WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
ORDER BY fecha DESC;

-- 6. Estaciones más populares (por número de alquileres iniciados)
SELECT 
    e.nombre AS estacion,
    COUNT(a.id_alquiler) AS alquileres_iniciados,
    AVG(a.duracion_minutos) AS duracion_promedio
FROM estaciones e
JOIN alquileres a ON e.id_estacion = a.id_estacion_inicio
WHERE a.estado = 'finalizado'
GROUP BY e.id_estacion, e.nombre
ORDER BY alquileres_iniciados DESC;

-- 7. Usuarios más activos del mes actual
SELECT 
    CONCAT(u.nombre, ' ', u.apellido) AS usuario,
    COUNT(a.id_alquiler) AS alquileres_mes,
    SUM(a.costo_total) AS gasto_mes,
    AVG(a.duracion_minutos) AS duracion_promedio
FROM usuarios u
JOIN alquileres a ON u.id_usuario = a.id_usuario
WHERE MONTH(a.fecha_inicio) = MONTH(CURDATE())
  AND YEAR(a.fecha_inicio) = YEAR(CURDATE())
  AND a.estado = 'finalizado'
GROUP BY u.id_usuario, u.nombre, u.apellido
ORDER BY alquileres_mes DESC
LIMIT 10;

-- 8. Análisis de tiempo de uso por hora del día
SELECT 
    HOUR(fecha_inicio) AS hora_del_dia,
    COUNT(*) AS numero_alquileres,
    AVG(duracion_minutos) AS duracion_promedio,
    SUM(costo_total) AS ingresos_totales
FROM alquileres
WHERE estado = 'finalizado'
  AND fecha_inicio >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
GROUP BY HOUR(fecha_inicio)
ORDER BY hora_del_dia;

-- 9. Bicicletas con mayor kilometraje
SELECT 
    numero_serie,
    modelo,
    kilometraje_total,
    fecha_ultimo_mantenimiento,
    DATEDIFF(CURDATE(), fecha_ultimo_mantenimiento) AS dias_sin_mantenimiento
FROM bicicletas
ORDER BY kilometraje_total DESC
LIMIT 10;

-- 10. Resumen de mantenimientos por técnico
SELECT 
    tecnico_responsable,
    COUNT(*) AS total_mantenimientos,
    AVG(costo) AS costo_promedio,
    SUM(costo) AS costo_total,
    AVG(TIMESTAMPDIFF(HOUR, fecha_inicio, fecha_fin)) AS horas_promedio
FROM mantenimiento
WHERE estado = 'completado'
  AND fecha_fin IS NOT NULL
GROUP BY tecnico_responsable
ORDER BY total_mantenimientos DESC;