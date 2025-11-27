"""
Sistema RAG (Retrieval-Augmented Generation) para el Chatbot Municipal
======================================================================
"""

import numpy as np
import pickle
import os
from typing import List, Tuple, Dict, Optional
from sentence_transformers import SentenceTransformer
import faiss
import mysql.connector.pooling
from config import DB_CONFIG

# ========================
# CONFIGURACIÓN
# ========================

# Modelo de embeddings optimizado para español
# OPCIÓN 1: Modelo completo (471 MB) - Mejor calidad
# EMBEDDING_MODEL_NAME = "sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2"

# OPCIÓN 2: Modelo pequeño (90 MB) - Para pruebas rápidas
EMBEDDING_MODEL_NAME = "sentence-transformers/all-MiniLM-L6-v2"

# Rutas de archivos
FAISS_INDEX_PATH = "data/faiss_index.bin"
METADATA_PATH = "data/metadata.pkl"
DATA_DIR = "data"

# Parámetros de búsqueda
TOP_K_RESULTS = 3  # Número de resultados más similares a retornar
SIMILARITY_THRESHOLD = 0.65  # Umbral mínimo de similitud (aumentado de 0.5 a 0.65 para mayor precisión)

# ========================
# CLASE PRINCIPAL RAG
# ========================

class RAGSystem:
    """Sistema de Recuperación Aumentada para el chatbot"""

    def __init__(self, db_pool=None):
        """
        Inicializa el sistema RAG

        Args:
            db_pool: Pool de conexiones MySQL (opcional)
        """
        self.db_pool = db_pool
        self.model = None
        self.index = None
        self.metadata = []
        self.dimension = 384  # Dimensión del modelo MiniLM

        # Crear directorio de datos si no existe
        os.makedirs(DATA_DIR, exist_ok=True)

        print("🔧 Inicializando sistema RAG...")
        self._load_model()
        self._load_index()

    def _load_model(self):
        """Carga el modelo de embeddings"""
        try:
            print(f"📥 Cargando modelo de embeddings: {EMBEDDING_MODEL_NAME}")
            print("   (Primera descarga: ~471 MB, puede tardar 2-5 minutos...)")

            # Configurar timeout más largo para descarga
            import os
            os.environ['HF_HUB_DOWNLOAD_TIMEOUT'] = '600'  # 10 minutos

            self.model = SentenceTransformer(EMBEDDING_MODEL_NAME)
            self.dimension = self.model.get_sentence_embedding_dimension()
            print(f"✅ Modelo cargado. Dimensión: {self.dimension}")
        except Exception as e:
            print(f"❌ Error al cargar modelo: {e}")
            print("\n💡 Soluciones:")
            print("   1. Verifica tu conexión a internet")
            print("   2. Reintenta ejecutar el script (a veces funciona)")
            print("   3. Usa el modelo más pequeño (edita EMBEDDING_MODEL_NAME)")
            raise

    def _load_index(self):
        """Carga el índice FAISS desde disco"""
        try:
            if os.path.exists(FAISS_INDEX_PATH) and os.path.exists(METADATA_PATH):
                print("📥 Cargando índice FAISS existente...")
                self.index = faiss.read_index(FAISS_INDEX_PATH)

                with open(METADATA_PATH, 'rb') as f:
                    self.metadata = pickle.load(f)

                print(f"✅ Índice cargado. {len(self.metadata)} documentos indexados.")
            else:
                print("⚠️ No se encontró índice existente. Creando nuevo índice...")
                self.index = faiss.IndexFlatL2(self.dimension)
                print("✅ Nuevo índice creado.")
        except Exception as e:
            print(f"❌ Error al cargar índice: {e}")
            self.index = faiss.IndexFlatL2(self.dimension)

    def _save_index(self):
        """Guarda el índice FAISS en disco"""
        try:
            print("💾 Guardando índice FAISS...")
            faiss.write_index(self.index, FAISS_INDEX_PATH)

            with open(METADATA_PATH, 'wb') as f:
                pickle.dump(self.metadata, f)

            print("✅ Índice guardado correctamente.")
        except Exception as e:
            print(f"❌ Error al guardar índice: {e}")

    def generate_embedding(self, text: str) -> np.ndarray:
        """
        Genera el embedding de un texto

        Args:
            text: Texto a convertir en embedding

        Returns:
            Array numpy con el embedding
        """
        return self.model.encode([text], convert_to_numpy=True)[0]

    def build_index_from_database(self):
        """
        Construye el índice FAISS desde la base de datos
        Carga todas las preguntas y respuestas de la tabla 'respuestas'
        """
        if not self.db_pool:
            print("❌ No hay pool de conexiones disponible")
            return False

        try:
            print("🔄 Construyendo índice desde base de datos...")

            # Obtener datos de la BD
            conn = self.db_pool.get_connection()
            cursor = conn.cursor(dictionary=True)

            sql = """
                SELECT id, pregunta, respuesta, categoria, palabras_clave
                FROM respuestas
                WHERE activo = TRUE
                ORDER BY prioridad DESC, id ASC
            """
            cursor.execute(sql)
            rows = cursor.fetchall()

            if not rows:
                print("⚠️ No se encontraron datos en la base de datos")
                cursor.close()
                conn.close()
                return False

            print(f"📊 Procesando {len(rows)} documentos...")

            # Limpiar índice anterior
            self.index = faiss.IndexFlatL2(self.dimension)
            self.metadata = []

            # Generar embeddings
            from tqdm import tqdm
            embeddings = []

            for row in tqdm(rows, desc="Generando embeddings"):
                # Combinar pregunta y palabras clave para mejor búsqueda
                texto_embedding = row['pregunta']
                if row['palabras_clave']:
                    texto_embedding += " " + row['palabras_clave']

                # Generar embedding
                embedding = self.generate_embedding(texto_embedding)
                embeddings.append(embedding)

                # Guardar metadata
                self.metadata.append({
                    'id': row['id'],
                    'pregunta': row['pregunta'],
                    'respuesta': row['respuesta'],
                    'categoria': row['categoria'],
                    'palabras_clave': row['palabras_clave']
                })

            # Agregar embeddings al índice
            embeddings_array = np.array(embeddings).astype('float32')
            self.index.add(embeddings_array)

            # Guardar índice
            self._save_index()

            cursor.close()
            conn.close()

            print(f"✅ Índice construido: {len(self.metadata)} documentos indexados")
            return True

        except Exception as e:
            print(f"❌ Error al construir índice: {e}")
            return False

    def search_similar(self, query: str, top_k: int = TOP_K_RESULTS) -> List[Dict]:
        """
        Busca los documentos más similares a una consulta

        Args:
            query: Pregunta del usuario
            top_k: Número de resultados a retornar

        Returns:
            Lista de diccionarios con los resultados más similares
        """
        if self.index.ntotal == 0:
            print("⚠️ El índice está vacío. Ejecuta build_index_from_database() primero.")
            return []

        try:
            # Generar embedding de la consulta
            query_embedding = self.generate_embedding(query)
            query_vector = np.array([query_embedding]).astype('float32')

            # Buscar en el índice
            # FAISS retorna distancias (menor = más similar)
            distances, indices = self.index.search(query_vector, top_k)

            # Convertir distancias a similitudes (0-1)
            # Usando distancia L2: similitud = 1 / (1 + distancia)
            similarities = 1 / (1 + distances[0])

            # Construir resultados
            results = []
            for i, idx in enumerate(indices[0]):
                if idx < len(self.metadata):
                    similarity = float(similarities[i])

                    # Filtrar por umbral de similitud
                    if similarity >= SIMILARITY_THRESHOLD:
                        result = self.metadata[idx].copy()
                        result['similarity'] = similarity
                        result['score'] = round(similarity * 100, 2)
                        results.append(result)

            return results

        except Exception as e:
            print(f"❌ Error en búsqueda semántica: {e}")
            return []

    def get_best_answer(self, query: str) -> Optional[str]:
        """
        Obtiene la mejor respuesta combinando múltiples resultados similares
        Útil cuando la IA no está disponible

        Args:
            query: Pregunta del usuario

        Returns:
            Mejor respuesta encontrada o None
        """
        results = self.search_similar(query, top_k=3)

        if not results:
            print("⚠️ No se encontraron resultados similares")
            return None

        # Debug: Mostrar mejores coincidencias
        print(f"📊 Mejores coincidencias:")
        for i, r in enumerate(results[:2], 1):
            print(f"   {i}. {r['score']}% - {r['pregunta'][:50]}...")

        # NUEVOS UMBRALES MÁS ESTRICTOS
        # Si el primer resultado tiene similitud alta (>80%), usar solo ese
        if results[0]['similarity'] > 0.80:
            print(f"✅ Respuesta RAG de alta confianza ({results[0]['score']}%)")
            return results[0]['respuesta']

        # Si hay similitud media-alta (>70%), usar con sugerencias
        if results[0]['similarity'] > 0.70:
            print(f"✅ Respuesta RAG ({results[0]['score']}% similitud)")
            respuesta = results[0]['respuesta']

            # Si hay más resultados relevantes, mencionarlo
            if len(results) > 1 and results[1]['similarity'] > 0.65:
                respuesta += f"\n\n📌 También puedes consultar sobre: {results[1]['pregunta']}"

            return respuesta

        # Si hay similitud media (>60%), respuesta con confirmación
        if results[0]['similarity'] > 0.60:
            print(f"🤔 Respuesta RAG con confianza media ({results[0]['score']}%)")
            return f"🤔 Posible respuesta:\n{results[0]['respuesta']}\n\n¿Es esto lo que buscabas?"

        # Similitud baja (<60%)
        print(f"⚠️ Similitud baja ({results[0]['score']}%), no usar RAG")
        return None

    def get_context_for_prompt(self, query: str, top_k: int = TOP_K_RESULTS) -> str:
        """
        Obtiene contexto relevante para inyectar en el prompt del LLM

        Args:
            query: Pregunta del usuario
            top_k: Número de documentos similares a usar

        Returns:
            String con el contexto formateado
        """
        results = self.search_similar(query, top_k)

        if not results:
            return ""

        # Formatear contexto
        context_parts = [
            "Información relevante de la base de conocimiento municipal:\n"
        ]

        for i, result in enumerate(results, 1):
            context_parts.append(
                f"{i}. {result['pregunta']}\n"
                f"   Respuesta: {result['respuesta'][:200]}...\n"
                f"   Categoría: {result['categoria']} | Similitud: {result['score']}%\n"
            )

        return "\n".join(context_parts)

    def search_and_respond(self, query: str) -> Optional[str]:
        """
        Busca respuesta directa si la similitud es alta (>0.65)

        Args:
            query: Pregunta del usuario

        Returns:
            Respuesta directa si existe, None si no hay coincidencia suficiente
        """
        results = self.search_similar(query, top_k=1)

        # Reducir umbral de 0.85 a 0.65 para aprovechar mejor el RAG
        if results and results[0]['similarity'] > 0.65:
            print(f"✅ Respuesta RAG directa (similitud: {results[0]['score']}%)")
            return results[0]['respuesta']

        return None

    def get_stats(self) -> Dict:
        """
        Obtiene estadísticas del sistema RAG

        Returns:
            Diccionario con estadísticas
        """
        return {
            'total_documents': len(self.metadata),
            'index_dimension': self.dimension,
            'model_name': EMBEDDING_MODEL_NAME,
            'top_k': TOP_K_RESULTS,
            'similarity_threshold': SIMILARITY_THRESHOLD,
            'index_exists': os.path.exists(FAISS_INDEX_PATH)
        }


# ========================
# FUNCIONES DE UTILIDAD
# ========================

def initialize_rag_system(db_pool=None) -> RAGSystem:
    """
    Inicializa el sistema RAG

    Args:
        db_pool: Pool de conexiones MySQL

    Returns:
        Instancia de RAGSystem
    """
    return RAGSystem(db_pool=db_pool)


def rebuild_index(db_pool) -> bool:
    """
    Reconstruye el índice FAISS desde cero

    Args:
        db_pool: Pool de conexiones MySQL

    Returns:
        True si se construyó correctamente, False en caso contrario
    """
    rag = RAGSystem(db_pool=db_pool)
    return rag.build_index_from_database()


# ========================
# SCRIPT DE PRUEBA
# ========================

if __name__ == "__main__":
    """Script de prueba del sistema RAG"""

    print("=" * 60)
    print("PRUEBA DEL SISTEMA RAG")
    print("=" * 60)

    # Crear pool de conexiones
    try:
        db_pool = mysql.connector.pooling.MySQLConnectionPool(
            pool_name="rag_test_pool",
            pool_size=2,
            **DB_CONFIG
        )
        print("✅ Conexión a base de datos establecida\n")
    except Exception as e:
        print(f"❌ Error de conexión: {e}")
        exit(1)

    # Inicializar RAG
    rag = initialize_rag_system(db_pool)

    # Verificar si existe índice
    if rag.index.ntotal == 0:
        print("\n📦 Construyendo índice por primera vez...")
        rag.build_index_from_database()

    # Mostrar estadísticas
    print("\n📊 ESTADÍSTICAS DEL SISTEMA:")
    stats = rag.get_stats()
    for key, value in stats.items():
        print(f"   - {key}: {value}")

    # Pruebas de búsqueda
    print("\n" + "=" * 60)
    print("PRUEBAS DE BÚSQUEDA SEMÁNTICA")
    print("=" * 60)

    test_queries = [
        "¿dónde hago un pago?",
        "necesito sacar un permiso para mi negocio",
        "¿cuándo abren?",
        "quiero casarme civilmente"
    ]

    for query in test_queries:
        print(f"\n🔍 Consulta: '{query}'")
        print("-" * 60)

        results = rag.search_similar(query, top_k=2)

        if results:
            for i, result in enumerate(results, 1):
                print(f"\n{i}. Similitud: {result['score']}%")
                print(f"   Pregunta: {result['pregunta']}")
                print(f"   Respuesta: {result['respuesta'][:150]}...")
                print(f"   Categoría: {result['categoria']}")
        else:
            print("   ❌ No se encontraron resultados relevantes")

    print("\n" + "=" * 60)
    print("✅ Pruebas completadas")
    print("=" * 60)
