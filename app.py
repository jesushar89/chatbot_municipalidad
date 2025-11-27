from flask import Flask, render_template, request, jsonify, session, redirect, url_for
from config import DB_CONFIG, HF_API_KEY
import mysql.connector.pooling
import requests
import json
import os
from datetime import timedelta, datetime
import secrets
import bcrypt
from functools import wraps

app = Flask(__name__)

# Configuración de sesiones
app.secret_key = secrets.token_hex(16)  # Clave secreta para sesiones
app.permanent_session_lifetime = timedelta(minutes=30)  # Sesión dura 30 minutos

# Configuración Ollama (IA LOCAL)
OLLAMA_URL = "http://localhost:11434/api/generate"
OLLAMA_MODEL = "llama3:8b" 
OLLAMA_DISPONIBLE = None  

def verificar_ollama():
    """Verifica si Ollama está disponible y funcionando"""
    global OLLAMA_DISPONIBLE
    try:
        response = requests.get("http://localhost:11434/api/tags", timeout=2)
        if response.status_code == 200:
            modelos = response.json()
            # Verificar si llama3:8b está instalado
            modelos_instalados = [m['name'] for m in modelos.get('models', [])]
            if OLLAMA_MODEL in modelos_instalados or 'llama3:8b' in str(modelos_instalados):
                OLLAMA_DISPONIBLE = True
                print(f"✅ Ollama disponible con modelo {OLLAMA_MODEL}")
                return True
        OLLAMA_DISPONIBLE = False
        print("⚠️ Ollama no está corriendo o no tiene el modelo llama3:8b")
        return False
    except Exception as e:
        OLLAMA_DISPONIBLE = False
        print(f"⚠️ Ollama no disponible: {e}")
        return False


MODELOS = [
    "google/flan-t5-base",             # Principal: Bueno en español, 250M parámetros
    "google/flan-t5-small",            # Fallback 1: Más rápido, 80M parámetros
    "facebook/mbart-large-50-many-to-many-mmt",  #  Multilingüe
]
HEADERS = {"Authorization": f"Bearer {HF_API_KEY}"}

# conexiones MySQL
db_pool = mysql.connector.pooling.MySQLConnectionPool(
    pool_name="chatbot_pool",
    pool_size=15,              # Aumentado de 5 a 15 para evitar agotamiento
    pool_reset_session=True,   
    **DB_CONFIG
)


from contextlib import contextmanager

@contextmanager
def get_db_cursor():
    """Context manager para obtener cursor de BD con cierre automático"""
    conn = None
    cursor = None
    try:
        conn = db_pool.get_connection()
        cursor = conn.cursor(dictionary=True)
        yield cursor
        conn.commit()  # Commit automático si todo va bien
    except Exception as e:
        if conn:
            conn.rollback()  # Rollback en caso de error
        raise e  
    finally:
        if cursor:
            cursor.close()
        if conn:
            conn.close()

# Sistema RAG (Retrieval-Augmented Generation)
rag_system = None  

def get_rag_system():
    """Inicializa el sistema RAG de forma lazy (solo cuando se necesite)"""
    global rag_system
    if rag_system is None:
        try:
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

# Funciones de Base de Datos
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

def guardar_conversacion(pregunta, respuesta, fuente='IA', modelo_usado=None, tiempo_respuesta=None, sesion_id=None):
    """Guarda el historial en la tabla 'conversaciones' con metadatos.
    Retorna el ID de la conversación insertada."""
    conversacion_id = None
    try:
        conn = db_pool.get_connection()
        cursor = conn.cursor()
        sql = """INSERT INTO conversaciones
                 (pregunta, respuesta, fuente, modelo_usado, tiempo_respuesta, sesion_id)
                 VALUES (%s, %s, %s, %s, %s, %s)"""
        cursor.execute(sql, (pregunta, respuesta, fuente, modelo_usado, tiempo_respuesta, sesion_id))
        conn.commit()
        conversacion_id = cursor.lastrowid  
    except Exception as e:
        print(f"⚠️ Error al guardar en BD: {e}")
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()
    return conversacion_id

def actualizar_calificacion(conversacion_id, calificacion):
    """Actualiza el campo satisfaccion en la tabla conversaciones"""
    try:
        conn = db_pool.get_connection()
        cursor = conn.cursor()
        sql = "UPDATE conversaciones SET satisfaccion = %s WHERE id = %s"
        cursor.execute(sql, (calificacion, conversacion_id))
        conn.commit()
        print(f"✅ Calificación {calificacion} estrellas guardada para conversación #{conversacion_id}")
        return True
    except Exception as e:
        print(f"❌ Error al actualizar calificación: {e}")
        return False
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()

# SISTEMA DE AUTENTICACIÓN ADMIN
def verificar_usuario_admin(username, password):
    """Verifica las credenciales de un usuario administrador"""
    try:
        conn = db_pool.get_connection()
        cursor = conn.cursor(dictionary=True)
        sql = "SELECT id, username, password_hash, nombre_completo, activo FROM usuarios_admin WHERE username = %s"
        cursor.execute(sql, (username,))
        usuario = cursor.fetchone()

        print(f"🔍 DEBUG - Buscando usuario: {username}")

        if not usuario:
            print(f"❌ Usuario '{username}' no encontrado en la base de datos")
            return None

        print(f"✅ Usuario encontrado: {usuario['username']}, activo: {usuario['activo']}")

        if not usuario['activo']:
            print(f"⚠️ Usuario '{username}' está inactivo")
            return None

        # Verificar password con bcrypt
        print(f"🔐 Verificando contraseña con bcrypt...")
        password_hash_bytes = usuario['password_hash'].encode('utf-8')
        password_bytes = password.encode('utf-8')

        if bcrypt.checkpw(password_bytes, password_hash_bytes):
            print(f"✅ Contraseña correcta para {username}")
            # Actualizar último acceso
            cursor.execute("UPDATE usuarios_admin SET ultimo_acceso = %s WHERE id = %s",
                          (datetime.now(), usuario['id']))
            conn.commit()
            return usuario
        else:
            print(f"❌ Contraseña incorrecta para {username}")

        return None
    except Exception as e:
        print(f"❌ Error al verificar usuario admin: {e}")
        import traceback
        traceback.print_exc()
        return None
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()

def login_required(f):
    """Decorador para proteger rutas que requieren autenticación"""
    @wraps(f)
    def decorated_function(*args, **kwargs):
        if 'admin_logged_in' not in session or not session['admin_logged_in']:
            if request.is_json or request.path.startswith('/admin/api/'):
                return jsonify({"error": "No autorizado", "redirect": "/admin/login"}), 401
            return redirect(url_for('admin_login'))
        return f(*args, **kwargs)
    return decorated_function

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

# SISTEMA DE MEMORIA CONVERSACIONAL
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

    if len(session['conversacion']) > 5:
        session['conversacion'] = session['conversacion'][-5:]

    session.modified = True

def contexto_es_relevante(pregunta_actual: str, ultima_pregunta: str) -> bool:
    """
    Determina si el contexto anterior es relevante para la pregunta actual
    Returns:
        True si comparten al menos 2 palabras significativas
    """
    palabras_clave_actual = set(pregunta_actual.lower().split())
    palabras_clave_anterior = set(ultima_pregunta.lower().split())

    # Stop words en español
    stop_words = {'el', 'la', 'de', 'en', 'y', 'a', 'que', 'es', 'por', 'un', 'una',
                  'como', 'con', 'para', 'los', 'las', 'del', 'al', 'qué', 'cuál', 'hay',
                  'cual', 'donde', 'dónde', 'mi', 'mis', 'tu', 'tus', 'su', 'sus'}

    palabras_clave_actual -= stop_words
    palabras_clave_anterior -= stop_words

    interseccion = palabras_clave_actual & palabras_clave_anterior
    return len(interseccion) >= 2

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

def son_respuestas_similares(respuesta1: str, respuesta2: str) -> bool:
    """
    Compara dos respuestas usando similitud semántica
    Returns:
        True si son >85% similares
    """
    if not respuesta1 or not respuesta2:
        return False

    # Normalizar texto
    r1 = respuesta1.lower().strip()
    r2 = respuesta2.lower().strip()

    # Igualdad exacta
    if r1 == r2:
        return True

    from difflib import SequenceMatcher
    ratio = SequenceMatcher(None, r1, r2).ratio()

    return ratio > 0.85  # 85% similar

# SISTEMA DE DETECCIÓN DE INTENCIONES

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

# IA LOCAL CON OLLAMA (LLAMA3:8B)
def obtener_respuesta_ollama(pregunta, contexto_conversacion=None):
    """
    Consulta al modelo Llama3:8b a través de Ollama

    Args:
        pregunta: Pregunta del usuario
        contexto_conversacion: Historial de conversación (opcional)

    Returns:
        Tupla (respuesta, modelo_usado) o (None, None) si falla
    """
    global OLLAMA_DISPONIBLE

    if not OLLAMA_DISPONIBLE:
        print("⚠️ Ollama no está disponible")
        return (None, None)

    try:
        if contexto_conversacion and contexto_conversacion.strip():
            prompt = f"""Eres un asistente virtual de la Municipalidad Distrital de El Tambo en Perú.
Tu función es ayudar a los ciudadanos con trámites, pagos, consultas y servicios municipales.

{contexto_conversacion}

Pregunta actual del usuario: {pregunta}

Responde de manera clara, concisa y profesional. Si no tienes información específica, indica que el usuario debe acercarse a la municipalidad o llamar al (064) 481-120."""
        else:
            prompt = f"""Eres un asistente virtual de la Municipalidad Distrital de El Tambo en Perú.
Tu función es ayudar a los ciudadanos con trámites, pagos, consultas y servicios municipales.

Pregunta: {pregunta}

Responde de manera clara, concisa y profesional en máximo 3 párrafos. Si no tienes información específica, indica que el usuario debe acercarse a la municipalidad o llamar al (064) 481-120."""

        payload = {
            "model": OLLAMA_MODEL,
            "prompt": prompt,
            "stream": False,
            "options": {
                "temperature": 0.7,
                "top_p": 0.9,
                "top_k": 40,
                "num_predict": 300,  # Máximo de tokens a generar
            }
        }

        print(f"🤖 Consultando Ollama (Llama3:8b)...")

        response = requests.post(OLLAMA_URL, json=payload, timeout=30)
        response.raise_for_status()

        data = response.json()
        respuesta = data.get('response', '').strip()

        if respuesta:
            print(f"✅ Respuesta obtenida de Ollama ({len(respuesta)} caracteres)")
            return (respuesta, "ollama:llama3:8b")
        else:
            print("⚠️ Ollama no generó respuesta")
            return (None, None)

    except requests.exceptions.Timeout:
        print("⏱️ Timeout al consultar Ollama (el modelo puede estar ocupado)")
        return (None, None)
    except requests.exceptions.ConnectionError:
        print("❌ No se pudo conectar a Ollama. ¿Está corriendo? Ejecuta: ollama serve")
        OLLAMA_DISPONIBLE = False
        return (None, None)
    except Exception as e:
        print(f"❌ Error al consultar Ollama: {e}")
        return (None, None)

# IA Hugging Face - DEPRECADO (Fallback si Ollama falla)
def obtener_respuesta_ia(pregunta):
    for modelo in MODELOS:
        try:
            HF_URL = f"https://api-inference.huggingface.co/models/{modelo}"
            print(f"🔍 Probando modelo: {modelo}")

            # Formato según el modelo
            if "flan-t5" in modelo:
                prompt = f"Responde en español como asistente de la Municipalidad de El Tambo: {pregunta}"
            elif "mbart" in modelo:
                prompt = f"Pregunta: {pregunta}\nRespuesta municipal:"
            elif "zephyr" in modelo or "mistral" in modelo:
                prompt = f"<s>[INST] Eres un asistente municipal útil. Responde brevemente y de manera profesional. Pregunta: {pregunta} [/INST]"
            else:
                # Formato genérico
                prompt = f"Como asistente municipal, responde: {pregunta}"

            if "flan-t5" in modelo:
                parametros = {
                    "max_new_tokens": 150,
                    "temperature": 0.7,
                    "top_p": 0.9,
                    "do_sample": True,
                }
            elif "mbart" in modelo:
                parametros = {
                    "max_length": 200,
                    "num_beams": 4,
                }
            else:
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
    
    respuesta_fallback, _ = generar_respuesta_fallback(pregunta)
    return respuesta_fallback, None

def generar_respuesta_fallback(pregunta):
    """Genera respuestas predefinidas cuando la IA falla.
    Retorna tupla: (respuesta, None) para consistencia con obtener_respuesta_ia"""
    pregunta_lower = pregunta.lower()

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

            if "flan-t5" in modelo:
                prompt = f"Usando esta información: {contexto}\n\nResponde en español como asistente municipal: {pregunta}"
            elif "mbart" in modelo:
                prompt = f"Información: {contexto}\n\nPregunta: {pregunta}\nRespuesta:"
            elif "zephyr" in modelo or "mistral" in modelo:
                prompt = f"<s>[INST] Contexto: {contexto}\n\nPregunta: {pregunta} [/INST]"
            else:
                prompt = f"Contexto: {contexto}\n\nComo asistente municipal, responde: {pregunta}"

            if "flan-t5" in modelo:
                parametros = {
                    "max_new_tokens": 200,
                    "temperature": 0.6,  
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

    print("⚠️ Todos los modelos con contexto fallaron, intentando sin contexto...")
    return obtener_respuesta_ia(pregunta)

# Rutas Flask 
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
    return render_template("libro_reclamaciones.html")

@app.route("/chat", methods=["POST"])
def chat():
    try:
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

        intencion, respuesta_intencion = detectar_intencion(pregunta)

        if intencion:
            print(f"🎯 Intención detectada: {intencion}")
            respuesta = respuesta_intencion
            fuente = f"INTENCION_{intencion.upper()}"
        else:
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

                        # Construir pregunta enriquecida con contexto INTELIGENTE
                        pregunta_con_contexto = pregunta
                        if tiene_historial and len(session['conversacion']) > 0:
                            ultimo_tema = session['conversacion'][-1]['pregunta']

                            # Solo agregar contexto si es RELEVANTE
                            if contexto_es_relevante(pregunta, ultimo_tema):
                                pregunta_con_contexto = f"{pregunta} (contexto: {ultimo_tema})"
                                print(f"💡 Contexto relevante agregado: {pregunta_con_contexto[:80]}...")
                            else:
                                print(f"🚫 Contexto no relevante, búsqueda sin enriquecimiento")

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
                            # Similitud baja, intentar con IA
                            print(f"🔍 Similitud baja en RAG, intentando con IA...")

                            # PRIORIDAD 1: Intentar con Ollama (Llama3:8b)
                            if tiene_historial:
                                respuesta, modelo_usado = obtener_respuesta_ollama(pregunta, contexto_conversacion)
                            else:
                                respuesta, modelo_usado = obtener_respuesta_ollama(pregunta)

                            if respuesta and modelo_usado:
                                # Ollama respondió exitosamente
                                fuente = "OLLAMA+CONTEXTO" if tiene_historial else "OLLAMA"
                                print(f"✅ Respuesta obtenida de Ollama")
                            else:
                                # PRIORIDAD 2: Ollama falló, saltar directamente a FALLBACK
                                # HuggingFace deprecado (modelos error 410)
                                print(f"⚠️ Ollama no disponible, usando respuesta FALLBACK")
                                respuesta = respuestas_fallback.get("default",
                                    "Lo siento, no tengo información específica sobre eso. ¿Puedo ayudarte con otra consulta municipal?")
                                fuente = "FALLBACK"
                                modelo_usado = None
                    else:
                        # 5. Si RAG no está disponible, usar IA directamente
                        print(f"🔍 RAG no disponible, consultando IA para: {pregunta}")

                        # Intentar primero con Ollama
                        if tiene_historial:
                            respuesta, modelo_usado = obtener_respuesta_ollama(pregunta, contexto_conversacion)
                        else:
                            respuesta, modelo_usado = obtener_respuesta_ollama(pregunta)

                        if respuesta and modelo_usado:
                            fuente = "OLLAMA+CONTEXTO" if tiene_historial else "OLLAMA"
                        else:
                            # Si Ollama falla, intentar HuggingFace
                            respuesta, modelo_usado = obtener_respuesta_ia(pregunta)
                            fuente = "FALLBACK" if modelo_usado is None else "IA"

        # Calcular tiempo de respuesta
        tiempo_respuesta = round(time.time() - inicio_tiempo, 3)

        # EVITAR REPETICIONES: Verificar si la respuesta es similar a la anterior
        ultima_respuesta = obtener_ultima_respuesta()
        if ultima_respuesta and son_respuestas_similares(respuesta, ultima_respuesta):
            # La respuesta es muy similar a la anterior (>85%)
            print(f"⚠️ Detectada repetición de respuesta (similitud alta). Usando variación...")

            # Si no fue una intención detectada, usar una respuesta alternativa contextual
            if not intencion:
                import random
                # Variaciones más contextuales según la fuente
                if fuente in ("RAG", "BD", "RAG+CONTEXTO"):
                    respuestas_variacion = [
                        f"Como mencioné antes, {respuesta[:100]}...\n\n¿Necesitas que profundice en algún aspecto específico?",
                        f"Ya te comenté sobre esto. ¿Hay algo particular que no te haya quedado claro?",
                        f"Esa información ya te la proporcioné. ¿Deseas saber algo diferente al respecto?"
                    ]
                else:
                    respuestas_variacion = [
                        "¿Podrías reformular tu pregunta? Quiero asegurarme de entenderte bien.",
                        "Parece que ya hablamos de esto. ¿Quieres que te explique otra cosa relacionada?",
                        "¿Hay algo específico sobre ese tema que no te haya quedado claro?"
                    ]
                respuesta = random.choice(respuestas_variacion)
                fuente = "ANTI_REPETICION"

        # 4. Guardar historial con metadatos y obtener ID de conversación
        conversacion_id = guardar_conversacion(
            pregunta,
            respuesta,
            fuente=fuente,
            modelo_usado=modelo_usado,
            tiempo_respuesta=tiempo_respuesta,
            sesion_id=session.get('sesion_id')
        )

        # 5. Agregar a memoria conversacional (sesión)
        agregar_a_conversacion(pregunta, respuesta)
        print(f"💾 Conversación guardada en memoria (total: {len(session['conversacion'])} intercambios)")

        # Retornar respuesta y ID de conversación para calificación
        return jsonify({
            "respuesta": respuesta,
            "conversacion_id": conversacion_id,
            "fuente": fuente,
            "modelo_usado": modelo_usado
        })
        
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

@app.route("/calificar", methods=["POST"])
def calificar_respuesta():
    """Guarda la calificación (1-5 estrellas) de una respuesta del chatbot"""
    try:
        data = request.get_json()
        conversacion_id = data.get("conversacion_id")
        calificacion = data.get("calificacion")

        # Validar parámetros
        if not conversacion_id:
            return jsonify({"error": "ID de conversación requerido", "status": "error"}), 400

        if not calificacion or calificacion not in [1, 2, 3, 4, 5]:
            return jsonify({"error": "Calificación debe ser entre 1 y 5 estrellas", "status": "error"}), 400

        # Actualizar la tabla conversaciones
        exito = actualizar_calificacion(conversacion_id, calificacion)

        if exito:
            return jsonify({
                "mensaje": "¡Gracias por tu calificación!",
                "status": "success"
            })
        else:
            return jsonify({
                "mensaje": "Error al guardar la calificación",
                "status": "error"
            }), 500

    except Exception as e:
        print(f"❌ Error en endpoint /calificar: {e}")
        return jsonify({"error": str(e), "status": "error"}), 500

@app.route("/api/estadisticas-pregunta", methods=["POST"])
def api_estadisticas_pregunta():
    """Retorna estadísticas de una pregunta específica"""
    try:
        data = request.get_json()
        pregunta = data.get("pregunta")

        if not pregunta:
            return jsonify({"error": "Pregunta requerida"}), 400

        with get_db_cursor() as cursor:
            # 1. Contar total de veces que se ha preguntado esto (similar)
            sql_similares = """
                SELECT COUNT(*) as total_veces,
                       AVG(satisfaccion) as satisfaccion_promedio
                FROM conversaciones
                WHERE LOWER(pregunta) LIKE CONCAT('%', LOWER(%s), '%')
                   OR LOWER(%s) LIKE CONCAT('%', LOWER(pregunta), '%')
            """
            cursor.execute(sql_similares, (pregunta, pregunta))
            stats_similares = cursor.fetchone()

            # 2. Calcular porcentaje de popularidad (ranking respecto al total)
            sql_total = "SELECT COUNT(DISTINCT pregunta) as total_preguntas FROM conversaciones"
            cursor.execute(sql_total)
            total_preguntas = cursor.fetchone()['total_preguntas']

            # Obtener ranking de esta pregunta
            sql_ranking = """
                SELECT COUNT(DISTINCT pregunta) as ranking
                FROM conversaciones
                GROUP BY pregunta
                HAVING COUNT(*) > (
                    SELECT COUNT(*)
                    FROM conversaciones
                    WHERE LOWER(pregunta) LIKE CONCAT('%', LOWER(%s), '%')
                    GROUP BY pregunta
                    LIMIT 1
                )
            """
            cursor.execute(sql_ranking, (pregunta,))
            ranking_result = cursor.fetchone()
            ranking = ranking_result['ranking'] if ranking_result else 1

            # Calcular porcentaje (100% = más popular, 0% = menos popular)
            porcentaje_popularidad = round((1 - (ranking / total_preguntas)) * 100, 1) if total_preguntas > 0 else 0

        return jsonify({
            "total_veces": stats_similares['total_veces'] or 0,
            "satisfaccion_promedio": round(stats_similares['satisfaccion_promedio'], 1) if stats_similares['satisfaccion_promedio'] else None,
            "porcentaje_popularidad": porcentaje_popularidad,
            "es_popular": porcentaje_popularidad >= 70  # Top 30%
        })

    except Exception as e:
        print(f"Error en estadísticas-pregunta: {e}")
        return jsonify({"error": "Error interno"}), 500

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

# ================================================
# ENDPOINTS DE AUTENTICACIÓN ADMINISTRATIVA
# ================================================

@app.route("/admin/login", methods=["GET", "POST"])
def admin_login():
    """Página y endpoint de login para administradores"""
    if request.method == "GET":
        # Si ya está logueado, redirigir al dashboard
        if 'admin_logged_in' in session and session['admin_logged_in']:
            return redirect(url_for('admin_dashboard'))
        return render_template("admin_login.html")

    # POST - Procesar login
    try:
        data = request.get_json()
        username = data.get("username")
        password = data.get("password")

        if not username or not password:
            return jsonify({"error": "Usuario y contraseña requeridos", "status": "error"}), 400

        usuario = verificar_usuario_admin(username, password)

        if usuario:
            # Guardar en sesión
            session['admin_logged_in'] = True
            session['admin_user_id'] = usuario['id']
            session['admin_username'] = usuario['username']
            session['admin_nombre'] = usuario['nombre_completo']
            session.permanent = True

            print(f"✅ Login exitoso: {usuario['username']} ({usuario['nombre_completo']})")

            return jsonify({
                "mensaje": "Login exitoso",
                "status": "success",
                "redirect": "/admin/dashboard"
            })
        else:
            print(f"⚠️ Login fallido para usuario: {username}")
            return jsonify({
                "error": "Usuario o contraseña incorrectos",
                "status": "error"
            }), 401

    except Exception as e:
        print(f"❌ Error en login: {e}")
        return jsonify({"error": str(e), "status": "error"}), 500

@app.route("/admin/logout", methods=["POST"])
def admin_logout():
    """Cerrar sesión de administrador"""
    username = session.get('admin_username', 'Usuario desconocido')

    # Limpiar datos de sesión de admin
    session.pop('admin_logged_in', None)
    session.pop('admin_user_id', None)
    session.pop('admin_username', None)
    session.pop('admin_nombre', None)

    print(f"👋 Logout: {username}")

    return jsonify({
        "mensaje": "Sesión cerrada exitosamente",
        "status": "success",
        "redirect": "/admin/login"
    })

@app.route("/admin/dashboard")
@login_required
def admin_dashboard():
    """Dashboard principal de administración"""
    return render_template("admin_dashboard.html",
                         admin_nombre=session.get('admin_nombre', 'Administrador'))

# ================================================
# ENDPOINTS API DEL DASHBOARD
# ================================================

@app.route("/admin/api/metricas-generales")
@login_required
def api_metricas_generales():
    """Retorna métricas generales del chatbot (KPIs principales)"""
    try:
        conn = db_pool.get_connection()
        cursor = conn.cursor(dictionary=True)

        # Total de conversaciones (últimos 30 días)
        cursor.execute("""
            SELECT COUNT(*) as total
            FROM conversaciones
            WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
        """)
        total_conversaciones = cursor.fetchone()['total']

        # Usuarios únicos (últimos 30 días)
        cursor.execute("""
            SELECT COUNT(DISTINCT sesion_id) as total
            FROM conversaciones
            WHERE fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
        """)
        usuarios_unicos = cursor.fetchone()['total']

        # Satisfacción promedio
        cursor.execute("""
            SELECT ROUND(AVG(satisfaccion), 2) as promedio
            FROM conversaciones
            WHERE satisfaccion IS NOT NULL
              AND fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
        """)
        satisfaccion = cursor.fetchone()['promedio'] or 0

        # Tiempo de respuesta promedio
        cursor.execute("""
            SELECT ROUND(AVG(tiempo_respuesta), 3) as promedio
            FROM conversaciones
            WHERE tiempo_respuesta IS NOT NULL
              AND fecha >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
        """)
        tiempo_promedio = cursor.fetchone()['promedio'] or 0

        # Consultas hoy
        cursor.execute("""
            SELECT COUNT(*) as total
            FROM conversaciones
            WHERE DATE(fecha) = CURDATE()
        """)
        consultas_hoy = cursor.fetchone()['total']

        return jsonify({
            "status": "success",
            "data": {
                "total_conversaciones": total_conversaciones,
                "usuarios_unicos": usuarios_unicos,
                "satisfaccion_promedio": satisfaccion,
                "tiempo_respuesta_promedio": tiempo_promedio,
                "consultas_hoy": consultas_hoy
            }
        })

    except Exception as e:
        print(f"❌ Error en /admin/api/metricas-generales: {e}")
        return jsonify({"error": str(e), "status": "error"}), 500
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()

@app.route("/admin/api/top-preguntas")
@login_required
def api_top_preguntas():
    """Retorna las preguntas más frecuentes del último mes"""
    try:
        conn = db_pool.get_connection()
        cursor = conn.cursor(dictionary=True)

        cursor.execute("SELECT * FROM v_top_preguntas_mes LIMIT 20")
        preguntas = cursor.fetchall()

        # Convertir fechas a string
        for pregunta in preguntas:
            if pregunta.get('ultima_vez_preguntada'):
                pregunta['ultima_vez_preguntada'] = str(pregunta['ultima_vez_preguntada'])

        return jsonify({
            "status": "success",
            "data": preguntas
        })

    except Exception as e:
        print(f"❌ Error en /admin/api/top-preguntas: {e}")
        return jsonify({"error": str(e), "status": "error"}), 500
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()

@app.route("/admin/api/categorias")
@login_required
def api_categorias():
    """Retorna distribución de consultas por categoría"""
    try:
        conn = db_pool.get_connection()
        cursor = conn.cursor(dictionary=True)

        cursor.execute("SELECT * FROM v_categorias_populares")
        categorias = cursor.fetchall()

        return jsonify({
            "status": "success",
            "data": categorias
        })

    except Exception as e:
        print(f"❌ Error en /admin/api/categorias: {e}")
        return jsonify({"error": str(e), "status": "error"}), 500
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()

@app.route("/admin/api/preguntas-mejorar")
@login_required
def api_preguntas_mejorar():
    """Retorna preguntas con baja satisfacción que necesitan mejora"""
    try:
        conn = db_pool.get_connection()
        cursor = conn.cursor(dictionary=True)

        cursor.execute("SELECT * FROM v_preguntas_mejorar LIMIT 50")
        preguntas = cursor.fetchall()

        # Convertir fechas a string
        for pregunta in preguntas:
            if pregunta.get('ultima_vez_preguntada'):
                pregunta['ultima_vez_preguntada'] = str(pregunta['ultima_vez_preguntada'])

        return jsonify({
            "status": "success",
            "data": preguntas
        })

    except Exception as e:
        print(f"❌ Error en /admin/api/preguntas-mejorar: {e}")
        return jsonify({"error": str(e), "status": "error"}), 500
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()

@app.route("/admin/api/tendencias")
@login_required
def api_tendencias():
    """Retorna tendencias diarias de los últimos 30 días"""
    try:
        conn = db_pool.get_connection()
        cursor = conn.cursor(dictionary=True)

        cursor.execute("SELECT * FROM v_tendencias_30dias ORDER BY fecha ASC")
        tendencias = cursor.fetchall()

        # Convertir fechas a string
        for dia in tendencias:
            if dia.get('fecha'):
                dia['fecha'] = str(dia['fecha'])

        return jsonify({
            "status": "success",
            "data": tendencias
        })

    except Exception as e:
        print(f"❌ Error en /admin/api/tendencias: {e}")
        return jsonify({"error": str(e), "status": "error"}), 500
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()

@app.route("/admin/api/distribucion-fuentes")
@login_required
def api_distribucion_fuentes():
    """Retorna distribución de fuentes de respuesta"""
    try:
        conn = db_pool.get_connection()
        cursor = conn.cursor(dictionary=True)

        cursor.execute("SELECT * FROM v_distribucion_fuentes")
        fuentes = cursor.fetchall()

        return jsonify({
            "status": "success",
            "data": fuentes
        })

    except Exception as e:
        print(f"❌ Error en /admin/api/distribucion-fuentes: {e}")
        return jsonify({"error": str(e), "status": "error"}), 500
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()

@app.route("/admin/api/satisfaccion-por-hora")
@login_required
def api_satisfaccion_por_hora():
    """Retorna satisfacción promedio por hora del día"""
    try:
        conn = db_pool.get_connection()
        cursor = conn.cursor(dictionary=True)

        cursor.execute("SELECT * FROM v_satisfaccion_por_hora ORDER BY hora ASC")
        horas = cursor.fetchall()

        return jsonify({
            "status": "success",
            "data": horas
        })

    except Exception as e:
        print(f"❌ Error en /admin/api/satisfaccion-por-hora: {e}")
        return jsonify({"error": str(e), "status": "error"}), 500
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()

if __name__ == "__main__":
    print("\n" + "="*60)
    print("🚀 Iniciando Chatbot Municipal de El Tambo")
    print("="*60)

    # Verificar disponibilidad de Ollama
    print("\n🔍 Verificando servicios de IA...")
    verificar_ollama()

    if OLLAMA_DISPONIBLE:
        print("✅ Sistema de IA: Ollama (Llama3:8b) - LOCAL")
    else:
        print("⚠️ Ollama no disponible. Para usar IA local:")
        print("   1. Asegúrate de tener Ollama instalado")
        print("   2. Ejecuta: ollama serve")
        print("   3. Ejecuta: ollama pull llama3:8b")
        print("   Mientras tanto, el chatbot usará RAG + Fallback\n")

    print("\n🌐 Iniciando servidor Flask...")
    print("="*60 + "\n")

    app.run(debug=True, host='0.0.0.0', port=5000)