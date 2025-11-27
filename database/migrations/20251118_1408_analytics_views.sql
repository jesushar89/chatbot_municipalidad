USE chatbot;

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


SELECT 'Vistas creadas exitosamente:' as mensaje;
SHOW FULL TABLES WHERE Table_type = 'VIEW';
