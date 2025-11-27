USE chatbot;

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


SOURCE E:/MUnicipalidad_chatbot/database/migrations/20251125_2209_admin_users.sql;

SELECT '✅ Tabla usuarios_admin creada' as estado;


SOURCE E:/MUnicipalidad_chatbot/database/migrations/20251125_2208_analytics_views.sql;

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
