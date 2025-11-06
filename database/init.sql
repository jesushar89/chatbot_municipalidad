-- =====================================================
-- SCRIPT DE INICIALIZACIÓN DE BASE DE DATOS
-- Chatbot Municipal - Municipalidad Distrital de El Tambo
-- =====================================================
-- Fecha: 2025-11-05
-- Versión: 1.0
-- Descripción: Crea las tablas necesarias para el chatbot
-- =====================================================

-- Crear la base de datos si no existe
CREATE DATABASE IF NOT EXISTS chatbot
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

-- Usar la base de datos
USE chatbot;

-- =====================================================
-- TABLA: respuestas
-- Descripción: Almacena preguntas frecuentes y sus respuestas predefinidas
-- Uso: Base de conocimiento del chatbot para respuestas rápidas
-- =====================================================

DROP TABLE IF EXISTS respuestas;

CREATE TABLE respuestas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    pregunta VARCHAR(500) NOT NULL COMMENT 'Pregunta del usuario (en minúsculas para búsqueda)',
    respuesta TEXT NOT NULL COMMENT 'Respuesta predefinida del chatbot',
    categoria VARCHAR(100) DEFAULT 'General' COMMENT 'Categoría del tema (Trámites, Pagos, Servicios, etc.)',
    palabras_clave VARCHAR(255) DEFAULT NULL COMMENT 'Palabras clave separadas por comas para búsqueda',
    activo BOOLEAN DEFAULT TRUE COMMENT 'Si la respuesta está activa o deshabilitada',
    prioridad INT DEFAULT 0 COMMENT 'Prioridad de la respuesta (mayor número = mayor prioridad)',
    veces_usada INT DEFAULT 0 COMMENT 'Contador de veces que se ha usado esta respuesta',
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de creación del registro',
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Última actualización',

    -- Índices para optimizar búsquedas
    INDEX idx_pregunta (pregunta(255)),
    INDEX idx_categoria (categoria),
    INDEX idx_activo (activo),
    INDEX idx_prioridad (prioridad),

    -- Índice de texto completo para búsqueda avanzada
    FULLTEXT INDEX idx_fulltext_pregunta (pregunta),
    FULLTEXT INDEX idx_fulltext_respuesta (respuesta)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Almacena preguntas frecuentes y respuestas predefinidas del chatbot';

-- =====================================================
-- TABLA: conversaciones
-- Descripción: Registra el historial completo de conversaciones
-- Uso: Análisis, estadísticas y mejora continua del chatbot
-- =====================================================

DROP TABLE IF EXISTS conversaciones;

CREATE TABLE conversaciones (
    id INT AUTO_INCREMENT PRIMARY KEY,
    pregunta TEXT NOT NULL COMMENT 'Pregunta realizada por el usuario',
    respuesta TEXT NOT NULL COMMENT 'Respuesta generada por el chatbot',
    fuente VARCHAR(50) DEFAULT 'IA' COMMENT 'Fuente de la respuesta: BD, IA, FALLBACK, RAG',
    modelo_usado VARCHAR(100) DEFAULT NULL COMMENT 'Nombre del modelo de IA usado (si aplica)',
    tiempo_respuesta DECIMAL(6,3) DEFAULT NULL COMMENT 'Tiempo en segundos para generar la respuesta',
    ip_usuario VARCHAR(45) DEFAULT NULL COMMENT 'IP del usuario (IPv4 o IPv6)',
    user_agent TEXT DEFAULT NULL COMMENT 'User agent del navegador',
    sesion_id VARCHAR(100) DEFAULT NULL COMMENT 'ID de sesión del usuario',
    satisfaccion TINYINT DEFAULT NULL COMMENT 'Calificación del usuario (1-5)',
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha y hora de la conversación',

    -- Índices para optimizar consultas
    INDEX idx_fecha (fecha),
    INDEX idx_fuente (fuente),
    INDEX idx_sesion (sesion_id),
    INDEX idx_fecha_fuente (fecha, fuente),

    -- Índice de texto completo para búsqueda en historial
    FULLTEXT INDEX idx_fulltext_pregunta (pregunta),
    FULLTEXT INDEX idx_fulltext_respuesta (respuesta)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Historial completo de conversaciones del chatbot';

-- =====================================================
-- TABLA: categorias (Opcional - para organización)
-- Descripción: Categorías de preguntas frecuentes
-- =====================================================

DROP TABLE IF EXISTS categorias;

CREATE TABLE categorias (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE COMMENT 'Nombre de la categoría',
    descripcion TEXT DEFAULT NULL COMMENT 'Descripción de la categoría',
    icono VARCHAR(50) DEFAULT NULL COMMENT 'Clase del icono (FontAwesome, etc.)',
    color VARCHAR(7) DEFAULT '#008d3a' COMMENT 'Color en formato hexadecimal',
    orden INT DEFAULT 0 COMMENT 'Orden de visualización',
    activo BOOLEAN DEFAULT TRUE COMMENT 'Si la categoría está activa',
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_activo (activo),
    INDEX idx_orden (orden)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Categorías para organizar las preguntas frecuentes';

-- =====================================================
-- TABLA: estadisticas_diarias
-- Descripción: Resumen estadístico diario del chatbot
-- =====================================================

DROP TABLE IF EXISTS estadisticas_diarias;

CREATE TABLE estadisticas_diarias (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fecha DATE NOT NULL UNIQUE COMMENT 'Fecha del resumen',
    total_consultas INT DEFAULT 0 COMMENT 'Total de consultas del día',
    consultas_bd INT DEFAULT 0 COMMENT 'Respuestas desde base de datos',
    consultas_ia INT DEFAULT 0 COMMENT 'Respuestas generadas por IA',
    consultas_fallback INT DEFAULT 0 COMMENT 'Respuestas de fallback',
    tiempo_promedio DECIMAL(6,3) DEFAULT 0 COMMENT 'Tiempo promedio de respuesta',
    satisfaccion_promedio DECIMAL(3,2) DEFAULT NULL COMMENT 'Satisfacción promedio (1-5)',
    usuarios_unicos INT DEFAULT 0 COMMENT 'Usuarios únicos del día',
    errores INT DEFAULT 0 COMMENT 'Cantidad de errores registrados',
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_fecha (fecha)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='Estadísticas diarias del uso del chatbot';

-- =====================================================
-- INSERTAR CATEGORÍAS PREDEFINIDAS
-- =====================================================

INSERT INTO categorias (nombre, descripcion, icono, color, orden) VALUES
('Trámites', 'Consultas sobre trámites municipales', 'fa-file-alt', '#008d3a', 1),
('Pagos', 'Información sobre pagos y tributos', 'fa-money-bill-wave', '#ffce00', 2),
('Servicios', 'Servicios que ofrece la municipalidad', 'fa-concierge-bell', '#0055a4', 3),
('Horarios', 'Horarios de atención y contacto', 'fa-clock', '#00662a', 4),
('Transparencia', 'Información sobre transparencia municipal', 'fa-eye', '#008d3a', 5),
('Expedientes', 'Consultas sobre expedientes', 'fa-folder-open', '#ffce00', 6),
('General', 'Consultas generales', 'fa-question-circle', '#0055a4', 7);

-- =====================================================
-- VISTAS ÚTILES
-- =====================================================

-- Vista: Consultas más frecuentes del mes
DROP VIEW IF EXISTS v_consultas_frecuentes_mes;
CREATE VIEW v_consultas_frecuentes_mes AS
SELECT
    pregunta,
    COUNT(*) as veces,
    DATE_FORMAT(fecha, '%Y-%m') as mes
FROM conversaciones
WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 1 MONTH)
GROUP BY pregunta, DATE_FORMAT(fecha, '%Y-%m')
ORDER BY veces DESC
LIMIT 50;

-- Vista: Estadísticas por fuente
DROP VIEW IF EXISTS v_estadisticas_fuente;
CREATE VIEW v_estadisticas_fuente AS
SELECT
    fuente,
    COUNT(*) as total_consultas,
    AVG(tiempo_respuesta) as tiempo_promedio,
    DATE(fecha) as fecha
FROM conversaciones
WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
GROUP BY fuente, DATE(fecha)
ORDER BY fecha DESC, total_consultas DESC;

-- Vista: Rendimiento del chatbot (últimos 7 días)
DROP VIEW IF EXISTS v_rendimiento_semanal;
CREATE VIEW v_rendimiento_semanal AS
SELECT
    DATE(fecha) as fecha,
    COUNT(*) as total_consultas,
    SUM(CASE WHEN fuente = 'BD' THEN 1 ELSE 0 END) as desde_bd,
    SUM(CASE WHEN fuente = 'IA' THEN 1 ELSE 0 END) as desde_ia,
    SUM(CASE WHEN fuente = 'FALLBACK' THEN 1 ELSE 0 END) as fallback,
    ROUND(AVG(tiempo_respuesta), 3) as tiempo_promedio,
    COUNT(DISTINCT sesion_id) as usuarios_unicos
FROM conversaciones
WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
GROUP BY DATE(fecha)
ORDER BY fecha DESC;

-- =====================================================
-- PROCEDIMIENTOS ALMACENADOS
-- =====================================================

-- Procedimiento: Actualizar contador de uso de respuesta
DELIMITER //

DROP PROCEDURE IF EXISTS sp_incrementar_uso_respuesta //

CREATE PROCEDURE sp_incrementar_uso_respuesta(
    IN p_pregunta VARCHAR(500)
)
BEGIN
    UPDATE respuestas
    SET veces_usada = veces_usada + 1
    WHERE pregunta = p_pregunta
    AND activo = TRUE;
END //

DELIMITER ;

-- Procedimiento: Obtener estadísticas del día
DELIMITER //

DROP PROCEDURE IF EXISTS sp_estadisticas_hoy //

CREATE PROCEDURE sp_estadisticas_hoy()
BEGIN
    SELECT
        COUNT(*) as total_consultas,
        SUM(CASE WHEN fuente = 'BD' THEN 1 ELSE 0 END) as desde_bd,
        SUM(CASE WHEN fuente = 'IA' THEN 1 ELSE 0 END) as desde_ia,
        SUM(CASE WHEN fuente = 'FALLBACK' THEN 1 ELSE 0 END) as fallback,
        ROUND(AVG(tiempo_respuesta), 3) as tiempo_promedio,
        COUNT(DISTINCT sesion_id) as usuarios_unicos
    FROM conversaciones
    WHERE DATE(fecha) = CURDATE();
END //

DELIMITER ;

-- =====================================================
-- TRIGGERS
-- =====================================================

-- Trigger: Actualizar estadísticas diarias después de cada conversación
DELIMITER //

DROP TRIGGER IF EXISTS tr_actualizar_estadisticas //

CREATE TRIGGER tr_actualizar_estadisticas
AFTER INSERT ON conversaciones
FOR EACH ROW
BEGIN
    INSERT INTO estadisticas_diarias (
        fecha,
        total_consultas,
        consultas_bd,
        consultas_ia,
        consultas_fallback,
        tiempo_promedio
    ) VALUES (
        DATE(NEW.fecha),
        1,
        IF(NEW.fuente = 'BD', 1, 0),
        IF(NEW.fuente = 'IA', 1, 0),
        IF(NEW.fuente = 'FALLBACK', 1, 0),
        COALESCE(NEW.tiempo_respuesta, 0)
    )
    ON DUPLICATE KEY UPDATE
        total_consultas = total_consultas + 1,
        consultas_bd = consultas_bd + IF(NEW.fuente = 'BD', 1, 0),
        consultas_ia = consultas_ia + IF(NEW.fuente = 'IA', 1, 0),
        consultas_fallback = consultas_fallback + IF(NEW.fuente = 'FALLBACK', 1, 0),
        tiempo_promedio = (
            (tiempo_promedio * (total_consultas - 1) + COALESCE(NEW.tiempo_respuesta, 0))
            / total_consultas
        );
END //

DELIMITER ;

-- =====================================================
-- FINALIZACIÓN
-- =====================================================

-- Mostrar resumen de tablas creadas
SELECT 'Base de datos inicializada correctamente' as Estado;

SHOW TABLES;

SELECT
    TABLE_NAME as Tabla,
    TABLE_ROWS as Registros,
    ROUND(((DATA_LENGTH + INDEX_LENGTH) / 1024 / 1024), 2) as 'Tamaño (MB)',
    TABLE_COMMENT as Descripción
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'chatbot'
ORDER BY TABLE_NAME;
