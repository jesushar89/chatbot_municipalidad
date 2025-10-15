import os
import subprocess

# Datos de conexión MySQL
DB_NAME = 'chatbot_municipalidad'
DB_USER = 'root'
DB_PASS = ''
DB_HOST = '127.0.0.1'
SQL_FILE = os.path.join(os.path.dirname(__file__), 'db/chatbot_municipalidad.sql')

# Crear la base de datos
subprocess.run(['mysql', f'-u{DB_USER}', f'-p{DB_PASS}', '-e', f'CREATE DATABASE IF NOT EXISTS {DB_NAME} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;'])

# Importar el archivo SQL
subprocess.run(['mysql', f'-u{DB_USER}', f'-p{DB_PASS}', DB_NAME, '-e', f'source {SQL_FILE}'])
