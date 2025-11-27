

USE chatbot;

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

-- ================================================
-- VERIFICACIÓN
-- ================================================
SELECT 'Tabla usuarios_admin creada exitosamente' as mensaje;
SELECT username, nombre_completo, email, activo, fecha_creacion
FROM usuarios_admin;
