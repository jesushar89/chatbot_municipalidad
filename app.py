from flask import Flask, render_template, request, jsonify, session
from config import DB_CONFIG, HF_API_KEY
import mysql.connector.pooling
import requests
import json
import os
from datetime import timedelta
import secrets

app = Flask(__name__)

# Configuración de sesiones
app.secret_key = secrets.token_hex(16)  # Clave secreta para sesiones
app.permanent_session_lifetime = timedelta(minutes=30)  # Sesión dura 30 minutos

# ========================
# Configuración API Hugging Face -  Aun probando.
# ========================
# Opciones de modelos (prueba en este orden), NOTA: Los modelos BLOOM fueron deprecados en 2025, usando alternativas
MODELOS = [
    "google/flan-t5-base",             # Principal: Bueno en español, 250M parámetros
    "google/flan-t5-small",            # Fallback 1: Más rápido, 80M parámetros
    "facebook/mbart-large-50-many-to-many-mmt",  # Fallback 2: Multilingüe
]
HEADERS = {"Authorization": f"Bearer {HF_API_KEY}"}

# ========================
# Pool de conexiones MySQL
# ========================
db_pool = mysql.connector.pooling.MySQLConnectionPool(
    pool_name="chatbot_pool",
    pool_size=5,
    **DB_CONFIG
)

# ========================
# Sistema RAG (Retrieval-Augmented Generation)
# ========================
rag_system = None  # Se inicializará de forma lazy (cuando sea necesario)

def get_rag_system():
    """Inicializa el sistema RAG de forma lazy (solo cuando se necesite)"""
    global rag_system
    if rag_system is None:
        try:
            # Solo importar si es necesario (evita errores si no están las dependencias)
            from rag_system import RAGSystem
            print("🔧 Inicializando sistema RAG...")
            rag_system = RAGSystem(db_pool=db_pool)
            print(f"✅ Sistema RAG listo: {rag_system.index.ntotal} documentos indexados")
        except ImportError as e:
            print(f"⚠️ Sistema RAG no disponible (falta instalar dependencias): {e}")
            print("   Ejecuta: pip install sentence-transformers faiss-cpu numpy")
            rag_system = None
        except Exception as e:
            print(f"⚠️ Error al inicializar RAG: {e}")
            print("   Ejecuta: python build_index.py")
            rag_system = None
    return rag_system

# ========================
# Funciones de Base de Datos
# ========================
def buscar_respuesta_bd(pregunta):
    """Busca una respuesta exacta en la tabla 'respuestas'."""
    try:
        conn = db_pool.get_connection()
        cursor = conn.cursor()
        sql = "SELECT respuesta FROM respuestas WHERE pregunta = %s"
        cursor.execute(sql, (pregunta.lower(),))
        fila = cursor.fetchone()
        return fila[0] if fila else None
    except Exception as e:
        print(f"⚠️ Error al buscar en BD: {e}")
        return None
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()

def guardar_conversacion(pregunta, respuesta, fuente='IA', modelo_usado=None, tiempo_respuesta=None):
    """Guarda el historial en la tabla 'conversaciones' con metadatos."""
    try:
        conn = db_pool.get_connection()
        cursor = conn.cursor()
        sql = """INSERT INTO conversaciones
                 (pregunta, respuesta, fuente, modelo_usado, tiempo_respuesta)
                 VALUES (%s, %s, %s, %s, %s)"""
        cursor.execute(sql, (pregunta, respuesta, fuente, modelo_usado, tiempo_respuesta))
        conn.commit()
    except Exception as e:
        print(f"⚠️ Error al guardar en BD: {e}")
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()

def obtener_historial_chat():
    """Recupera todas las conversaciones anteriores."""
    try:
        conn = db_pool.get_connection()
        cursor = conn.cursor(dictionary=True)
        sql = "SELECT pregunta, respuesta, fecha FROM conversaciones ORDER BY fecha ASC"
        cursor.execute(sql)
        return cursor.fetchall()
    except Exception as e:
        print(f"⚠️ Error al obtener historial: {e}")
        return []
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()

# ========================
# SISTEMA DE MEMORIA CONVERSACIONAL
# ========================

def inicializar_sesion():
    """Inicializa la sesión del usuario si no existe"""
    if 'conversacion' not in session:
        session['conversacion'] = []
        session.permanent = True

    if 'sesion_id' not in session:
        session['sesion_id'] = secrets.token_hex(8)

def agregar_a_conversacion(pregunta, respuesta):
    """
    Agrega un intercambio a la memoria de conversación
    Mantiene solo los últimos 5 intercambios
    """
    inicializar_sesion()

    intercambio = {
        'pregunta': pregunta,
        'respuesta': respuesta
    }

    session['conversacion'].append(intercambio)

    # Mantener solo los últimos 5 intercambios (10 mensajes)
    if len(session['conversacion']) > 5:
        session['conversacion'] = session['conversacion'][-5:]

    session.modified = True

def obtener_contexto_conversacion():
    """
    Obtiene el contexto de la conversación actual
    Retorna un string formateado con los últimos intercambios
    """
    inicializar_sesion()

    if not session['conversacion']:
        return ""

    contexto_partes = ["Historial de la conversación actual:\n"]

    for i, intercambio in enumerate(session['conversacion'], 1):
        contexto_partes.append(f"Usuario: {intercambio['pregunta']}")
        contexto_partes.append(f"Asistente: {intercambio['respuesta'][:100]}...")
        contexto_partes.append("")

    return "\n".join(contexto_partes)

def limpiar_conversacion():
    """Limpia la memoria de conversación de la sesión"""
    session['conversacion'] = []
    session.modified = True

def tiene_contexto():
    """Verifica si hay contexto conversacional disponible"""
    inicializar_sesion()
    return len(session['conversacion']) > 0

def obtener_ultima_respuesta():
    """Obtiene la última respuesta del bot para evitar repeticiones"""
    inicializar_sesion()
    if session['conversacion'] and len(session['conversacion']) > 0:
        return session['conversacion'][-1]['respuesta']
    return None

# ========================
# SISTEMA DE DETECCIÓN DE INTENCIONES
# ========================

def detectar_intencion(mensaje):
    """
    Detecta la intención del usuario basándose en patrones comunes.
    Retorna: tupla (intencion, respuesta) o (None, None) si no se detecta intención especial

    Intenciones detectables:
    - agradecimiento: "gracias", "muchas gracias", etc.
    - despedida: "adiós", "chao", "hasta luego", etc.
    - saludo: "hola", "buenos días", "buenas tardes", etc.
    - confirmacion: "ok", "vale", "entendido", etc.
    """
    mensaje_lower = mensaje.lower().strip()

    agradecimientos = [
        'gracias', 'muchas gracias', 'mil gracias', 'thank you', 'thanks',
        'te agradezco', 'muy agradecido', 'agradecido', 'perfecto gracias',
        'ok gracias', 'vale gracias', 'genial gracias', 'excelente gracias'
    ]

    despedidas = [
        'adiós', 'adios', 'chao', 'chau', 'hasta luego', 'hasta pronto',
        'nos vemos', 'me voy', 'hasta la próxima', 'bye', 'goodbye',
        'que tengas buen día', 'buen día', 'buenas noches'
    ]

    saludos = [
        'hola', 'buenos días', 'buenas tardes', 'buenas noches',
        'buen día', 'buena tarde', 'buena noche', 'holi', 'hello', 'hi',
        'saludos', 'que tal', 'qué tal'
    ]

    confirmaciones = [
        'ok', 'vale', 'entendido', 'comprendo', 'claro', 'si', 'sí',
        'perfecto', 'excelente', 'genial', 'bien', 'de acuerdo'
    ]

    if any(patron in mensaje_lower for patron in agradecimientos):
        respuestas_agradecimiento = [
            "¡De nada! 😊 ¿Hay algo más en lo que pueda ayudarte?",
            "¡Con gusto! Si tienes otra consulta, aquí estoy para ayudarte. 😊",
            "¡Para eso estamos! ¿Necesitas algo más?",
            "¡Encantado de ayudar! ¿Alguna otra duda?"
        ]
        import random
        return ("agradecimiento", random.choice(respuestas_agradecimiento))

    if any(patron in mensaje_lower for patron in despedidas):
        respuestas_despedida = [
            "¡Hasta pronto! Fue un gusto asistirte. 👋",
            "¡Que tengas un excelente día! Estamos para servirte. 👋",
            "¡Hasta luego! Vuelve cuando necesites. 😊",
            "¡Adiós! La Municipalidad de El Tambo está para servirte. 👋"
        ]
        import random
        return ("despedida", random.choice(respuestas_despedida))

    if len(mensaje_lower.split()) <= 3 and any(patron in mensaje_lower for patron in saludos):
        respuestas_saludo = [
            "¡Hola! 👋 Soy el asistente virtual de la Municipalidad de El Tambo. ¿En qué puedo ayudarte hoy?",
            "¡Buenos días! 😊 ¿En qué puedo asistirte?",
            "¡Hola! Estoy aquí para ayudarte con trámites, pagos y consultas. ¿Qué necesitas?"
        ]
        import random
        return ("saludo", random.choice(respuestas_saludo))

    if len(mensaje_lower.split()) <= 2 and mensaje_lower in confirmaciones:
        respuestas_confirmacion = [
            "Perfecto. ¿Hay algo más en lo que pueda ayudarte? 😊",
            "¡Bien! Si necesitas algo más, aquí estoy.",
            "Genial. ¿Alguna otra consulta?"
        ]
        import random
        return ("confirmacion", random.choice(respuestas_confirmacion))

    # No se detectó ninguna intención especial
    return (None, None)

# ========================
# IA Hugging Face - MEJORADO CON MANEJO DE ERRORES
# ========================
def obtener_respuesta_ia(pregunta):
    # Primero, probar con diferentes modelos
    for modelo in MODELOS:
        try:
            HF_URL = f"https://api-inference.huggingface.co/models/{modelo}"
            print(f"🔍 Probando modelo: {modelo}")

            # Formato según el modelo
            if "flan-t5" in modelo:
                # Prompt optimizado para FLAN-T5 (funciona bien en español)
                prompt = f"Responde en español como asistente de la Municipalidad de El Tambo: {pregunta}"
            elif "mbart" in modelo:
                # MBART es modelo de traducción, usar prompt simple
                prompt = f"Pregunta: {pregunta}\nRespuesta municipal:"
            elif "zephyr" in modelo or "mistral" in modelo:
                prompt = f"<s>[INST] Eres un asistente municipal útil. Responde brevemente y de manera profesional. Pregunta: {pregunta} [/INST]"
            else:
                # Formato genérico
                prompt = f"Como asistente municipal, responde: {pregunta}"

            # Parámetros optimizados según el modelo
            if "flan-t5" in modelo:
                # Parámetros óptimos para FLAN-T5
                parametros = {
                    "max_new_tokens": 150,
                    "temperature": 0.7,
                    "top_p": 0.9,
                    "do_sample": True,
                }
            elif "mbart" in modelo:
                # Parámetros para MBART
                parametros = {
                    "max_length": 200,
                    "num_beams": 4,
                }
            else:
                # Parámetros por defecto
                parametros = {
                    "max_new_tokens": 150,
                    "temperature": 0.7,
                    "top_p": 0.9,
                    "do_sample": True,
                }

            payload = {
                "inputs": prompt,
                "parameters": parametros
            }
            
            response = requests.post(HF_URL, headers=HEADERS, json=payload, timeout=30)
            
            if response.status_code == 404:
                print(f"❌ Modelo {modelo} no disponible, probando siguiente...")
                continue
                
            response.raise_for_status()
            data = response.json()
            
            print(f"✅ Modelo {modelo} funcionó. Respuesta: {data}")
            
            # Procesar respuesta
            if isinstance(data, list) and len(data) > 0:
                if "generated_text" in data[0]:
                    respuesta = data[0]["generated_text"].strip()
                    # Limpiar respuesta
                    if "[/INST]" in respuesta:
                        respuesta = respuesta.split("[/INST]")[-1].strip()
                    return respuesta, modelo  # Retornar respuesta y nombre del modelo

            return "Recibí tu mensaje. Como asistente municipal, puedo ayudarte con trámites, pagos y consultas.", modelo
            
        except requests.exceptions.HTTPError as e:
            if response.status_code == 404:
                print(f"❌ Modelo {modelo} no encontrado, continuando...")
                continue
            else:
                print(f"❌ Error HTTP con modelo {modelo}: {e}")
                continue
        except Exception as e:
            print(f"❌ Error con modelo {modelo}: {e}")
            continue
    
    # Si todos los modelos fallan, usar respuestas predefinidas
    respuesta_fallback, _ = generar_respuesta_fallback(pregunta)
    return respuesta_fallback, None

def generar_respuesta_fallback(pregunta):
    """Genera respuestas predefinidas cuando la IA falla.
    Retorna tupla: (respuesta, None) para consistencia con obtener_respuesta_ia"""
    pregunta_lower = pregunta.lower()

    # Palabras clave para respuestas específicas
    if any(word in pregunta_lower for word in ['hola', 'hi', 'hello', 'buenas']):
        return "¡Hola! Soy tu asistente virtual municipal. ¿En qué puedo ayudarte hoy? Puedo asistirte con: trámites, pagos, licencias o consultas de expedientes.", None

    elif any(word in pregunta_lower for word in ['cómo estás', 'como estas', 'estás']):
        return "¡Estoy aquí para ayudarte! Como asistente municipal, mi función es orientarte en trámites, pagos y servicios de la municipalidad.", None

    elif any(word in pregunta_lower for word in ['trámite', 'tramite', 'licencia', 'permiso']):
        return "Para trámites y licencias, necesito saber específicamente qué necesitas: ¿licencia de funcionamiento, construcción, o otro trámite?", None

    elif any(word in pregunta_lower for word in ['pago', 'pagar', 'tributo', 'impuesto']):
        return "Para pagos y tributos, puedes acercarte a la caja municipal o usar nuestro sistema de pagos en línea. ¿Qué tipo de pago necesitas realizar?", None

    elif any(word in pregunta_lower for word in ['expediente', 'consulta', 'seguimiento']):
        return "Para consultar tu expediente, necesito el número de expediente. También puedes acercarte a ventanilla para mayor información.", None

    else:
        return "Entendido. Como asistente municipal, puedo ayudarte con: trámites y licencias, pagos y tributos, o consultas de expedientes. ¿En qué área necesitas ayuda?", None


def obtener_respuesta_ia_con_contexto(pregunta, contexto):
    """
    Obtiene respuesta de la IA usando contexto del RAG

    Args:
        pregunta: Pregunta del usuario
        contexto: Contexto relevante obtenido del RAG

    Returns:
        Tupla (respuesta, modelo_usado)
    """
    # Primero, probar con diferentes modelos
    for modelo in MODELOS:
        try:
            HF_URL = f"https://api-inference.huggingface.co/models/{modelo}"
            print(f"🔍 Probando modelo con contexto: {modelo}")

            # Prompt con contexto del RAG
            if "flan-t5" in modelo:
                # FLAN-T5 funciona mejor con instrucciones claras
                prompt = f"Usando esta información: {contexto}\n\nResponde en español como asistente municipal: {pregunta}"
            elif "mbart" in modelo:
                prompt = f"Información: {contexto}\n\nPregunta: {pregunta}\nRespuesta:"
            elif "zephyr" in modelo or "mistral" in modelo:
                prompt = f"<s>[INST] Contexto: {contexto}\n\nPregunta: {pregunta} [/INST]"
            else:
                prompt = f"Contexto: {contexto}\n\nComo asistente municipal, responde: {pregunta}"

            # Parámetros optimizados
            if "flan-t5" in modelo:
                parametros = {
                    "max_new_tokens": 200,
                    "temperature": 0.6,  # Más conservador con contexto
                    "top_p": 0.9,
                    "do_sample": True,
                }
            elif "mbart" in modelo:
                parametros = {
                    "max_length": 250,
                    "num_beams": 4,
                }
            else:
                parametros = {
                    "max_new_tokens": 200,
                    "temperature": 0.6,
                    "top_p": 0.9,
                    "do_sample": True,
                }

            payload = {
                "inputs": prompt,
                "parameters": parametros
            }

            response = requests.post(HF_URL, headers=HEADERS, json=payload, timeout=30)

            if response.status_code == 404:
                print(f"❌ Modelo {modelo} no disponible, probando siguiente...")
                continue

            response.raise_for_status()
            data = response.json()

            print(f"✅ Modelo {modelo} funcionó con contexto")

            # Procesar respuesta
            if isinstance(data, list) and len(data) > 0:
                if "generated_text" in data[0]:
                    respuesta = data[0]["generated_text"].strip()
                    if "[/INST]" in respuesta:
                        respuesta = respuesta.split("[/INST]")[-1].strip()
                    return respuesta, modelo

            return "Basándome en la información disponible, puedo ayudarte mejor si reformulas tu pregunta.", modelo

        except requests.exceptions.HTTPError as e:
            if response.status_code == 404:
                continue
            else:
                print(f"❌ Error HTTP con modelo {modelo}: {e}")
                continue
        except Exception as e:
            print(f"❌ Error con modelo {modelo}: {e}")
            continue

    # Si todos fallan, usar respuesta sin contexto
    print("⚠️ Todos los modelos con contexto fallaron, intentando sin contexto...")
    return obtener_respuesta_ia(pregunta)

# ========================
# Rutas Flask 
# ========================
@app.route("/")
def home():
    historial = obtener_historial_chat()
    return render_template("index.html", historial=historial)

@app.route("/servicios")
def servicios():
    return render_template("servicios.html")

@app.route("/tramites")
def tramites():
    return render_template("tramites.html")

@app.route("/noticias")
def noticias():
    return render_template("noticias.html")

@app.route("/transparencia")
def transparencia():
    return render_template("transparencia.html")

@app.route("/contacto")
def contacto():
    return render_template("contacto.html")

@app.route("/libro-reclamaciones")
def libro_reclamaciones():
    # Aquí puedes añadir la lógica para esta página
    return "Página del Libro de Reclamaciones en construcción."

@app.route("/chat", methods=["POST"])
def chat():
    try:
        # Inicializar sesión para memoria conversacional
        inicializar_sesion()

        data = request.get_json()
        if not data or "mensaje" not in data:
            return jsonify({"respuesta": "No se recibió ningún mensaje."})

        pregunta = data.get("mensaje", "").strip()

        if not pregunta:
            return jsonify({"respuesta": "Por favor, escribe una pregunta."})

        pregunta_normalizada = pregunta.lower()

        import time
        inicio_tiempo = time.time()
        fuente = None
        modelo_usado = None

        # Obtener contexto conversacional
        contexto_conversacion = obtener_contexto_conversacion()
        tiene_historial = tiene_contexto()

        if tiene_historial:
            print(f"💬 Usando contexto de {len(session['conversacion'])} mensajes previos")

        # 1. DETECTOR DE INTENCIONES (agradecimientos, despedidas, saludos, etc.)
        intencion, respuesta_intencion = detectar_intencion(pregunta)

        if intencion:
            # Se detectó una intención especial (agradecimiento, despedida, etc.)
            print(f"🎯 Intención detectada: {intencion}")
            respuesta = respuesta_intencion
            fuente = f"INTENCION_{intencion.upper()}"
        else:
            # 2. Opciones predefinidas del menú principal
            opciones_menu = {
                "pagos y tributos": "💰 Has elegido Pagos y Tributos. ¿Deseas ver tus deudas pendientes o realizar un pago?",
                "pago y tributos": "💰 Has elegido Pago y Tributos. ¿Deseas ver tus deudas pendientes o realizar un pago?",
                "trámites y licencias": "📄 Has elegido Trámites y Licencias. ¿Qué trámite deseas iniciar?",
                "consultas de expediente": "📂 Has elegido Consultar Expediente. Por favor, ingresa tu número de expediente."
            }

            if pregunta_normalizada in opciones_menu:
                respuesta = opciones_menu[pregunta_normalizada]
                fuente = "MENU"
            else:
                # 3. Buscar en la BD primero (coincidencia exacta)
                respuesta = buscar_respuesta_bd(pregunta_normalizada)

                if respuesta:
                    fuente = "BD"
                else:
                    # 4. Buscar con RAG (búsqueda semántica)
                    rag = get_rag_system()

                    if rag and rag.index.ntotal > 0:
                        print(f"🔍 Buscando con RAG: {pregunta}")

                        # Construir pregunta enriquecida con contexto
                        pregunta_con_contexto = pregunta
                        if tiene_historial and len(session['conversacion']) > 0:
                            # Agregar contexto del último mensaje para mejorar búsqueda
                            ultimo_tema = session['conversacion'][-1]['pregunta']
                            pregunta_con_contexto = f"{ultimo_tema} {pregunta}"
                            print(f"💡 Pregunta enriquecida con contexto: {pregunta_con_contexto[:80]}...")

                        # Intentar obtener la mejor respuesta del RAG
                        respuesta_rag = rag.get_best_answer(pregunta_con_contexto)

                        if respuesta_rag:
                            # RAG encontró una respuesta con buena similitud (>55%)
                            respuesta = respuesta_rag
                            fuente = "RAG"
                            if tiene_historial:
                                fuente = "RAG+CONTEXTO"
                            print(f"✅ Usando respuesta del RAG")
                        else:
                            # Similitud baja, intentar con IA si está disponible
                            print(f"🔍 Similitud baja en RAG, intentando con IA...")

                            # Si hay contexto, enviarlo a la IA
                            if tiene_historial:
                                # Construir prompt con contexto conversacional
                                pregunta_con_historial = f"{contexto_conversacion}\n\nPregunta actual: {pregunta}"
                                respuesta, modelo_usado = obtener_respuesta_ia(pregunta_con_historial)
                                fuente = "IA+CONTEXTO" if modelo_usado else "FALLBACK"
                            else:
                                respuesta, modelo_usado = obtener_respuesta_ia(pregunta)
                                fuente = "IA" if modelo_usado else "FALLBACK"
                    else:
                        # 5. Si RAG no está disponible, usar solo IA
                        print(f"🔍 RAG no disponible, consultando IA para: {pregunta}")
                        respuesta, modelo_usado = obtener_respuesta_ia(pregunta)
                        fuente = "FALLBACK" if modelo_usado is None else "IA"

        # Calcular tiempo de respuesta
        tiempo_respuesta = round(time.time() - inicio_tiempo, 3)

        # EVITAR REPETICIONES: Verificar si la respuesta es idéntica a la anterior
        ultima_respuesta = obtener_ultima_respuesta()
        if ultima_respuesta and respuesta == ultima_respuesta:
            # La respuesta es idéntica a la anterior
            print(f"⚠️ Detectada repetición de respuesta. Usando variación...")

            # Si no fue una intención detectada, usar una respuesta alternativa
            if not intencion:
                respuestas_variacion = [
                    f"Como mencioné anteriormente: {respuesta[:150]}... ¿Hay algo específico que no quedó claro?",
                    f"Ya te comenté sobre esto. ¿Necesitas que te explique alguna parte en particular?",
                    f"Esa información ya te la proporcioné. ¿Deseas saber algo más específico al respecto?",
                ]
                import random
                respuesta = random.choice(respuestas_variacion)
                fuente = "ANTI_REPETICION"

        # 4. Guardar historial con metadatos
        guardar_conversacion(pregunta, respuesta, fuente=fuente,
                           modelo_usado=modelo_usado, tiempo_respuesta=tiempo_respuesta)

        # 5. Agregar a memoria conversacional (sesión)
        agregar_a_conversacion(pregunta, respuesta)
        print(f"💾 Conversación guardada en memoria (total: {len(session['conversacion'])} intercambios)")

        return jsonify({"respuesta": respuesta})
        
    except Exception as e:
        print(f"❌ Error general en /chat: {e}")
        return jsonify({"respuesta": "Ocurrió un error interno. Por favor, intenta nuevamente."})

@app.route("/limpiar-conversacion", methods=["POST"])
def limpiar_chat():
    """Limpia la memoria conversacional de la sesión"""
    try:
        limpiar_conversacion()
        print("🔄 Conversación limpiada")
        return jsonify({"mensaje": "Conversación reiniciada correctamente", "status": "success"})
    except Exception as e:
        print(f"❌ Error al limpiar conversación: {e}")
        return jsonify({"mensaje": "Error al limpiar conversación", "status": "error"})

# Ruta para probar la conexión con Hugging Face
@app.route("/test-ia")
def test_ia():
    """Ruta para probar la conexión con la IA"""
    try:
        respuesta, modelo = obtener_respuesta_ia("Hola, ¿puedes oírme?")
        return jsonify({
            "status": "success",
            "respuesta": respuesta,
            "modelo_usado": modelo,
            "modelos_disponibles": MODELOS
        })
    except Exception as e:
        return jsonify({"status": "error", "mensaje": str(e)})

if __name__ == "__main__":
    app.run(debug=True)