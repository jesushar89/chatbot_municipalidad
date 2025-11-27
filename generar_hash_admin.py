import bcrypt
import mysql.connector
from config import DB_CONFIG

# Generar hash para "admin123"
password = "admin123"
salt = bcrypt.gensalt()
password_hash = bcrypt.hashpw(password.encode('utf-8'), salt)
password_hash_str = password_hash.decode('utf-8')

print("="*60)
print("GENERADOR DE HASH PARA CONTRASEÑA ADMIN")
print("="*60)
print(f"\nContraseña: {password}")
print(f"Hash generado: {password_hash_str}")

if bcrypt.checkpw(password.encode('utf-8'), password_hash):
    print("✅ Hash verificado correctamente")
else:
    print("Error: el hash no es válido")
    exit(1)

try:
    conn = mysql.connector.connect(**DB_CONFIG)
    cursor = conn.cursor()

    sql = "UPDATE usuarios_admin SET password_hash = %s WHERE username = 'admin'"
    cursor.execute(sql, (password_hash_str,))
    conn.commit()

    print(f"\nContraseña actualizada en la base de datos")
    print(f"   Usuario: admin")
    print(f"   Contraseña: {password}")
    print(f"   Filas actualizadas: {cursor.rowcount}")

except Exception as e:
    print(f"\nError al actualizar la base de datos: {e}")
finally:
    if 'conn' in locals() and conn.is_connected():
        cursor.close()
        conn.close()

print("\n" + "="*60)
print("Ahora puedes hacer login con:")
print("  Usuario: admin")
print("  Contraseña: admin123")
print("="*60)
