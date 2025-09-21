-- EasyBici Stored Procedures
-- Procedimientos almacenados para operaciones comunes

USE easybici;

DELIMITER //

-- Procedimiento para iniciar un alquiler
CREATE PROCEDURE iniciar_alquiler(
    IN p_id_usuario INT,
    IN p_id_bicicleta INT,
    IN p_id_estacion_inicio INT
)
BEGIN
    DECLARE v_estado_usuario VARCHAR(20);
    DECLARE v_estado_bicicleta VARCHAR(20);
    DECLARE v_alquiler_activo INT DEFAULT 0;
    
    -- Verificar estado del usuario
    SELECT estado INTO v_estado_usuario 
    FROM usuarios 
    WHERE id_usuario = p_id_usuario;
    
    -- Verificar estado de la bicicleta
    SELECT estado INTO v_estado_bicicleta 
    FROM bicicletas 
    WHERE id_bicicleta = p_id_bicicleta;
    
    -- Verificar si el usuario ya tiene un alquiler activo
    SELECT COUNT(*) INTO v_alquiler_activo
    FROM alquileres 
    WHERE id_usuario = p_id_usuario AND estado = 'activo';
    
    -- Validaciones
    IF v_estado_usuario != 'activo' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Usuario no está activo';
    ELSEIF v_estado_bicicleta != 'disponible' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bicicleta no está disponible';
    ELSEIF v_alquiler_activo > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Usuario ya tiene un alquiler activo';
    ELSE
        -- Iniciar transacción
        START TRANSACTION;
        
        -- Insertar alquiler
        INSERT INTO alquileres (id_usuario, id_bicicleta, id_estacion_inicio, estado)
        VALUES (p_id_usuario, p_id_bicicleta, p_id_estacion_inicio, 'activo');
        
        -- Actualizar estado de la bicicleta
        UPDATE bicicletas 
        SET estado = 'en_uso', id_estacion_actual = NULL
        WHERE id_bicicleta = p_id_bicicleta;
        
        COMMIT;
        
        SELECT 'Alquiler iniciado exitosamente' AS mensaje, LAST_INSERT_ID() AS id_alquiler;
    END IF;
END //

-- Procedimiento para finalizar un alquiler
CREATE PROCEDURE finalizar_alquiler(
    IN p_id_alquiler INT,
    IN p_id_estacion_fin INT
)
BEGIN
    DECLARE v_id_bicicleta INT;
    DECLARE v_fecha_inicio TIMESTAMP;
    DECLARE v_duracion_minutos INT;
    DECLARE v_costo_total DECIMAL(10, 2);
    DECLARE v_precio_por_minuto DECIMAL(5, 2) DEFAULT 0.15;
    DECLARE v_precio_base DECIMAL(10, 2) DEFAULT 1.00;
    DECLARE v_minutos_gratis INT DEFAULT 5;
    
    -- Obtener datos del alquiler
    SELECT id_bicicleta, fecha_inicio 
    INTO v_id_bicicleta, v_fecha_inicio
    FROM alquileres 
    WHERE id_alquiler = p_id_alquiler AND estado = 'activo';
    
    IF v_id_bicicleta IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Alquiler no encontrado o ya finalizado';
    ELSE
        -- Calcular duración y costo
        SET v_duracion_minutos = TIMESTAMPDIFF(MINUTE, v_fecha_inicio, NOW());
        SET v_costo_total = v_precio_base + GREATEST(0, v_duracion_minutos - v_minutos_gratis) * v_precio_por_minuto;
        
        -- Iniciar transacción
        START TRANSACTION;
        
        -- Actualizar alquiler
        UPDATE alquileres 
        SET fecha_fin = NOW(), 
            id_estacion_fin = p_id_estacion_fin,
            duracion_minutos = v_duracion_minutos,
            costo_total = v_costo_total,
            estado = 'finalizado'
        WHERE id_alquiler = p_id_alquiler;
        
        -- Actualizar estado y ubicación de la bicicleta
        UPDATE bicicletas 
        SET estado = 'disponible', 
            id_estacion_actual = p_id_estacion_fin,
            kilometraje_total = kilometraje_total + (v_duracion_minutos * 0.25) -- Estimación: 15 km/h promedio
        WHERE id_bicicleta = v_id_bicicleta;
        
        COMMIT;
        
        SELECT 'Alquiler finalizado exitosamente' AS mensaje, 
               v_duracion_minutos AS duracion_minutos,
               v_costo_total AS costo_total;
    END IF;
END //

-- Procedimiento para obtener disponibilidad por estación
CREATE PROCEDURE obtener_disponibilidad_estacion(
    IN p_id_estacion INT
)
BEGIN
    SELECT 
        e.nombre AS estacion,
        e.direccion,
        e.capacidad_total,
        COUNT(b.id_bicicleta) AS bicicletas_disponibles,
        (e.capacidad_total - COUNT(b.id_bicicleta)) AS espacios_libres
    FROM estaciones e
    LEFT JOIN bicicletas b ON e.id_estacion = b.id_estacion_actual 
        AND b.estado = 'disponible'
    WHERE e.id_estacion = p_id_estacion AND e.estado = 'activa'
    GROUP BY e.id_estacion, e.nombre, e.direccion, e.capacidad_total;
END //

-- Procedimiento para programar mantenimiento
CREATE PROCEDURE programar_mantenimiento(
    IN p_id_bicicleta INT,
    IN p_tipo_mantenimiento ENUM('preventivo', 'correctivo', 'revision'),
    IN p_descripcion TEXT,
    IN p_tecnico_responsable VARCHAR(100)
)
BEGIN
    DECLARE v_estado_bicicleta VARCHAR(20);
    
    -- Verificar estado de la bicicleta
    SELECT estado INTO v_estado_bicicleta 
    FROM bicicletas 
    WHERE id_bicicleta = p_id_bicicleta;
    
    IF v_estado_bicicleta = 'en_uso' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No se puede programar mantenimiento: bicicleta en uso';
    ELSE
        START TRANSACTION;
        
        -- Insertar registro de mantenimiento
        INSERT INTO mantenimiento (id_bicicleta, tipo_mantenimiento, descripcion, tecnico_responsable, estado)
        VALUES (p_id_bicicleta, p_tipo_mantenimiento, p_descripcion, p_tecnico_responsable, 'programado');
        
        -- Actualizar estado de la bicicleta
        UPDATE bicicletas 
        SET estado = 'mantenimiento', id_estacion_actual = NULL
        WHERE id_bicicleta = p_id_bicicleta;
        
        COMMIT;
        
        SELECT 'Mantenimiento programado exitosamente' AS mensaje, LAST_INSERT_ID() AS id_mantenimiento;
    END IF;
END //

-- Procedimiento para completar mantenimiento
CREATE PROCEDURE completar_mantenimiento(
    IN p_id_mantenimiento INT,
    IN p_costo DECIMAL(10, 2),
    IN p_id_estacion_destino INT
)
BEGIN
    DECLARE v_id_bicicleta INT;
    
    -- Obtener ID de bicicleta
    SELECT id_bicicleta INTO v_id_bicicleta
    FROM mantenimiento 
    WHERE id_mantenimiento = p_id_mantenimiento AND estado IN ('programado', 'en_proceso');
    
    IF v_id_bicicleta IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Mantenimiento no encontrado o ya completado';
    ELSE
        START TRANSACTION;
        
        -- Actualizar registro de mantenimiento
        UPDATE mantenimiento 
        SET fecha_fin = NOW(), 
            costo = p_costo,
            estado = 'completado'
        WHERE id_mantenimiento = p_id_mantenimiento;
        
        -- Actualizar estado de la bicicleta
        UPDATE bicicletas 
        SET estado = 'disponible', 
            id_estacion_actual = p_id_estacion_destino,
            fecha_ultimo_mantenimiento = CURDATE()
        WHERE id_bicicleta = v_id_bicicleta;
        
        COMMIT;
        
        SELECT 'Mantenimiento completado exitosamente' AS mensaje;
    END IF;
END //

DELIMITER ;