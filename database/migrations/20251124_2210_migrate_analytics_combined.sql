

USE chatbot;

-- Verificar si el índice ya existe antes de crearlo
SET @exist := (SELECT COUNT(*)
               FROM information_schema.statistics
               WHERE table_schema = DATABASE()
               AND table_name = 'conversaciones'
               AND index_name = 'idx_satisfaccion');

SET @sqlstmt := IF(@exist > 0, 'SELECT ''Índice idx_satisfaccion ya existe'' AS mensaje',
                  'CREATE INDEX idx_satisfaccion ON conversaciones(satisfaccion)');
PREPARE stmt FROM @sqlstmt;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @exist := (SELECT COUNT(*)
               FROM information_schema.statistics
               WHERE table_schema = DATABASE()
               AND table_name = 'conversaciones'
               AND index_name = 'idx_sesion_id');

SET @sqlstmt := IF(@exist > 0, 'SELECT ''Índice idx_sesion_id ya existe'' AS mensaje',
                  'CREATE INDEX idx_sesion_id ON conversaciones(sesion_id)');
PREPARE stmt FROM @sqlstmt;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @exist := (SELECT COUNT(*)
               FROM information_schema.statistics
               WHERE table_schema = DATABASE()
               AND table_name = 'conversaciones'
               AND index_name = 'idx_fuente');

SET @sqlstmt := IF(@exist > 0, 'SELECT ''Índice idx_fuente ya existe'' AS mensaje',
                  'CREATE INDEX idx_fuente ON conversaciones(fuente)');
PREPARE stmt FROM @sqlstmt;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SELECT '✅ Índices agregados/verificados en tabla conversaciones' as estado;



CREATE TABLE IF NOT EXISTS usuarios_admin (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    nombre_completo VARCHAR(100),
    email VARCHAR(100),
    activo BOOLEAN DEFAULT TRUE,
    ultimo_acceso TIMESTAMP NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_username (username),
    INDEX idx_activo (activo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


INSERT INTO usuarios_admin (username, password_hash, nombre_completo, email)
VALUES (
    'admin',
    '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5zt2jGh/P.TqG',
    'Administrador Principal',
    'admin@munieltambo.gob.pe'
)
ON DUPLICATE KEY UPDATE
    password_hash = VALUES(password_hash),
    nombre_completo = VALUES(nombre_completo),
    email = VALUES(email);

SELECT '✅ Tabla usuarios_admin creada' as estado;


-- Vista: Top 20 preguntas frecuentes del último mes
DROP VIEW IF EXISTS v_top_preguntas_mes;
CREATE VIEW v_top_preguntas_mes AS
SELECT
    pregunta,
    COUNT(*) as veces_preguntada,
    ROUND(AVG(satisfaccion), 2) as satisfaccion_promedio,
    fuente,
    DATE(MAX(fecha)) as ultima_vez_preguntada
FROM conversaciones
WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
GROUP BY pregunta, fuente
ORDER BY veces_preguntada DESC
LIMIT 20;

-- Vista: Distribución por categoría (basada en palabras clave)
DROP VIEW IF EXISTS v_categorias_populares;
CREATE VIEW v_categorias_populares AS
SELECT
    CASE
        WHEN LOWER(pregunta) REGEXP 'trámite|licencia|registro|certificado|acta|partida' THEN 'Trámites'
        WHEN LOWER(pregunta) REGEXP 'pago|tributo|impuesto|arbitrio|multa|deuda' THEN 'Pagos'
        WHEN LOWER(pregunta) REGEXP 'horario|atención|dirección|teléfono|contacto' THEN 'Horarios'
        WHEN LOWER(pregunta) REGEXP 'servicio|basura|salud|deporte|agua|limpieza' THEN 'Servicios'
        WHEN LOWER(pregunta) REGEXP 'expediente|seguimiento|estado|trámite|plazo' THEN 'Expedientes'
        WHEN LOWER(pregunta) REGEXP 'transparencia|presupuesto|queja|reclamo' THEN 'Transparencia'
        ELSE 'General'
    END as categoria,
    COUNT(*) as total_consultas,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM conversaciones WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)), 2) as porcentaje,
    ROUND(AVG(satisfaccion), 2) as satisfaccion_promedio
FROM conversaciones
WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
GROUP BY categoria
ORDER BY total_consultas DESC;

-- Vista: Preguntas con baja satisfacción (necesitan mejora)
DROP VIEW IF EXISTS v_preguntas_mejorar;
CREATE VIEW v_preguntas_mejorar AS
SELECT
    pregunta,
    COUNT(*) as veces_preguntada,
    ROUND(AVG(satisfaccion), 2) as satisfaccion_promedio,
    fuente,
    modelo_usado,
    DATE(MAX(fecha)) as ultima_vez_preguntada
FROM conversaciones
WHERE satisfaccion IS NOT NULL
  AND fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
GROUP BY pregunta, fuente, modelo_usado
HAVING satisfaccion_promedio < 3.0 AND veces_preguntada >= 2
ORDER BY veces_preguntada DESC, satisfaccion_promedio ASC
LIMIT 50;

-- Vista: Tendencias diarias (últimos 30 días)
DROP VIEW IF EXISTS v_tendencias_30dias;
CREATE VIEW v_tendencias_30dias AS
SELECT
    DATE(fecha) as fecha,
    COUNT(*) as total_consultas,
    COUNT(DISTINCT sesion_id) as usuarios_unicos,
    ROUND(AVG(satisfaccion), 2) as satisfaccion_promedio,
    ROUND(AVG(tiempo_respuesta), 3) as tiempo_promedio,
    SUM(CASE WHEN fuente = 'RAG' THEN 1 ELSE 0 END) as consultas_rag,
    SUM(CASE WHEN fuente LIKE 'RAG%' THEN 1 ELSE 0 END) as consultas_rag_total,
    SUM(CASE WHEN fuente LIKE 'OLLAMA%' THEN 1 ELSE 0 END) as consultas_ollama,
    SUM(CASE WHEN fuente = 'BD' THEN 1 ELSE 0 END) as consultas_bd,
    SUM(CASE WHEN fuente LIKE 'INTENCION%' THEN 1 ELSE 0 END) as consultas_intencion,
    SUM(CASE WHEN fuente = 'FALLBACK' THEN 1 ELSE 0 END) as consultas_fallback
FROM conversaciones
WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
GROUP BY DATE(fecha)
ORDER BY fecha DESC;

-- Vista: Distribución de fuentes de respuesta
DROP VIEW IF EXISTS v_distribucion_fuentes;
CREATE VIEW v_distribucion_fuentes AS
SELECT
    CASE
        WHEN fuente LIKE 'RAG%' THEN 'RAG (Búsqueda Semántica)'
        WHEN fuente LIKE 'OLLAMA%' THEN 'Ollama (IA Local)'
        WHEN fuente = 'BD' THEN 'Base de Datos'
        WHEN fuente LIKE 'INTENCION%' THEN 'Detección de Intenciones'
        WHEN fuente = 'MENU' THEN 'Menú Predefinido'
        WHEN fuente = 'FALLBACK' THEN 'Respuesta Genérica'
        WHEN fuente LIKE 'IA%' THEN 'IA Externa (HuggingFace)'
        ELSE 'Otros'
    END as fuente_categorizada,
    COUNT(*) as total_consultas,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM conversaciones WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)), 2) as porcentaje,
    ROUND(AVG(satisfaccion), 2) as satisfaccion_promedio,
    ROUND(AVG(tiempo_respuesta), 3) as tiempo_promedio
FROM conversaciones
WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
GROUP BY fuente_categorizada
ORDER BY total_consultas DESC;

-- Vista: Satisfacción por hora del día
DROP VIEW IF EXISTS v_satisfaccion_por_hora;
CREATE VIEW v_satisfaccion_por_hora AS
SELECT
    HOUR(fecha) as hora,
    COUNT(*) as total_consultas,
    ROUND(AVG(satisfaccion), 2) as satisfaccion_promedio,
    ROUND(AVG(tiempo_respuesta), 3) as tiempo_promedio
FROM conversaciones
WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
  AND satisfaccion IS NOT NULL
GROUP BY HOUR(fecha)
ORDER BY hora;

SELECT '✅ Vistas de análisis creadas' as estado;


SELECT '================================================' as separador;
SELECT 'VERIFICACIÓN FINAL DE LA MIGRACIÓN' as titulo;
SELECT '================================================' as separador;

-- Verificar tabla conversaciones
SELECT 'Tabla conversaciones:' as verificacion,
       COUNT(*) as total_registros,
       COUNT(DISTINCT sesion_id) as sesiones_unicas,
       COUNT(satisfaccion) as registros_con_calificacion
FROM conversaciones;

-- Verificar índices
SELECT 'Índices en conversaciones:' as verificacion;
SELECT DISTINCT INDEX_NAME, COLUMN_NAME
FROM information_schema.statistics
WHERE table_schema = DATABASE()
  AND table_name = 'conversaciones'
ORDER BY INDEX_NAME;

-- Verificar tabla usuarios_admin
SELECT 'Usuarios admin creados:' as verificacion,
       COUNT(*) as total_usuarios,
       SUM(activo) as usuarios_activos
FROM usuarios_admin;

-- Verificar vistas
SELECT 'Vistas de análisis creadas:' as verificacion;
SHOW FULL TABLES WHERE Table_type = 'VIEW';

SELECT '================================================' as separador;
SELECT '✅ MIGRACIÓN COMPLETADA EXITOSAMENTE' as estado;
SELECT '================================================' as separador;

-- Mostrar datos de ejemplo de las vistas (si existen datos)
SELECT 'Ejemplo - Top 5 preguntas:' as ejemplo;
SELECT pregunta, veces_preguntada, satisfaccion_promedio
FROM v_top_preguntas_mes
LIMIT 5;

SELECT 'Ejemplo - Distribución por categorías:' as ejemplo;
SELECT categoria, total_consultas, porcentaje
FROM v_categorias_populares;

SELECT 'Ejemplo - Distribución de fuentes:' as ejemplo;
SELECT fuente_categorizada, total_consultas, porcentaje
FROM v_distribucion_fuentes;
