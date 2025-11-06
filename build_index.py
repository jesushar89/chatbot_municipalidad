import mysql.connector.pooling
from config import DB_CONFIG
from rag_system import RAGSystem
import sys

def main():
    """Función principal para construir el índice"""

    print("=" * 70)
    print(" CONSTRUCCIÓN DEL ÍNDICE FAISS PARA SISTEMA RAG")
    print("=" * 70)
    print()

    # Paso 1: Conectar a la base de datos
    print("📡 PASO 1: Conectando a la base de datos...")
    try:
        db_pool = mysql.connector.pooling.MySQLConnectionPool(
            pool_name="build_index_pool",
            pool_size=2,
            **DB_CONFIG
        )
        print("✅ Conexión establecida correctamente")
    except Exception as e:
        print(f"❌ Error al conectar a la base de datos: {e}")
        print("\n💡 Solución:")
        print("   1. Verifica que MySQL esté ejecutándose")
        print("   2. Verifica las credenciales en .env")
        print("   3. Verifica que la base de datos 'chatbot' exista")
        sys.exit(1)

    print()

    # Paso 2: Verificar datos en la BD
    print("📊 PASO 2: Verificando datos en la base de datos...")
    try:
        conn = db_pool.get_connection()
        cursor = conn.cursor()
        cursor.execute("SELECT COUNT(*) FROM respuestas WHERE activo = TRUE")
        total = cursor.fetchone()[0]
        cursor.close()
        conn.close()

        if total == 0:
            print("⚠️ No hay datos en la tabla 'respuestas'")
            print("\n💡 Solución:")
            print("   Ejecuta primero: mysql -u root -p chatbot < database/seeds.sql")
            sys.exit(1)

        print(f"✅ Encontrados {total} documentos en la base de datos")
    except Exception as e:
        print(f"❌ Error al verificar datos: {e}")
        sys.exit(1)

    print()

    # Paso 3: Inicializar sistema RAG
    print("🤖 PASO 3: Inicializando sistema RAG...")
    try:
        rag = RAGSystem(db_pool=db_pool)
        print("✅ Sistema RAG inicializado")
    except Exception as e:
        print(f"❌ Error al inicializar RAG: {e}")
        print("\n💡 Solución:")
        print("   1. Instala las dependencias: pip install -r requirements.txt")
        print("   2. Verifica la conexión a internet (para descargar el modelo)")
        sys.exit(1)

    print()

    # Paso 4: Construir índice
    print("🏗️ PASO 4: Construyendo índice FAISS...")
    print("   (Este proceso puede tardar 1-3 minutos dependiendo del tamaño de la BD)")
    print()

    try:
        success = rag.build_index_from_database()

        if success:
            print()
            print("✅ Índice construido exitosamente")
        else:
            print()
            print("❌ Error al construir el índice")
            sys.exit(1)

    except Exception as e:
        print(f"❌ Error durante la construcción: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)

    print()

    # Paso 5: Verificar índice
    print("🔍 PASO 5: Verificando índice creado...")
    stats = rag.get_stats()

    print("\n📊 ESTADÍSTICAS DEL ÍNDICE:")
    print(f"   - Documentos indexados: {stats['total_documents']}")
    print(f"   - Dimensión de embeddings: {stats['index_dimension']}")
    print(f"   - Modelo usado: {stats['model_name']}")
    print(f"   - Top-K resultados: {stats['top_k']}")
    print(f"   - Umbral de similitud: {stats['similarity_threshold']}")
    print(f"   - Archivo de índice: {'✅ Existe' if stats['index_exists'] else '❌ No existe'}")

    print()

    # Paso 6: Prueba rápida
    print("🧪 PASO 6: Realizando prueba de búsqueda...")
    test_query = "¿cómo pago mis impuestos?"
    print(f"   Consulta de prueba: '{test_query}'")
    print()

    results = rag.search_similar(test_query, top_k=2)

    if results:
        print("   ✅ Resultados encontrados:")
        for i, result in enumerate(results, 1):
            print(f"\n   {i}. Similitud: {result['score']}%")
            print(f"      Pregunta: {result['pregunta'][:60]}...")
            print(f"      Categoría: {result['categoria']}")
    else:
        print("   ⚠️ No se encontraron resultados (esto puede ser normal)")

    print()
    print("=" * 70)
    print("✅ PROCESO COMPLETADO EXITOSAMENTE")
    print("=" * 70)
    print()
    print("💡 Próximos pasos:")
    print("   1. El índice ha sido guardado en: data/faiss_index.bin")
    print("   2. Los metadatos en: data/metadata.pkl")
    print("   3. Ya puedes ejecutar la aplicación: python app.py")
    print()


if __name__ == "__main__":
    main()
