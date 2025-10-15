"""
chatbot_core/ml/train_pipeline.py

Entrena un pipeline TF-IDF + LogisticRegression y guarda:
- pipeline (scikit-learn Pipeline)
- preguntas de entrenamiento (lista) -> para retrieval fallback
- respuestas asociadas (lista)
Guardado como un único joblib (diccionario).
Se ejecuta como módulo desde la raíz del proyecto:
python -m chatbot_core.ml.train_pipeline
"""

import os
import argparse
import joblib
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import Pipeline
from sklearn.model_selection import train_test_split
from sklearn.metrics import classification_report
from chatbot_core.ml.preprocess import preprocess_text
import random

DEFAULT_MODEL_PATH = os.path.join(os.path.dirname(__file__), "chatbot_model_v2.joblib")


def default_dataset():
    """
    Dataset base balanceado y ampliado por temas.
    Cada categoría tiene ejemplos variados y con errores comunes.
    """

    preguntas = [
        # --- SALUDOS ---
        "hola", "buenos días", "buenas tardes", "buenas noches",
        "holaaa", "ola", "que tal", "como estas", "como andas", "buen dia",
        "buenas", "holi", "saludos", "hey", "hola buen dia",

        # --- PREGUNTAS GENERALES ---
        "que tramites puedo hacer", "que servicios ofrece la municipalidad",
        "como puedo hacer un tramite", "donde puedo hacer mis gestiones",
        "necesito informacion sobre un tramite", "que tipos de tramite hay",
        "puedo hacer pagos en linea", "como accedo al portal ciudadano",

        # --- PAGOS Y TRIBUTOS ---
        "como pago mis arbitrios", "donde pago mis arbitrios", "quiero saber cuanto debo pagar de arbitrios",
        "como saber mi deuda de arbitrios", "donde puedo pagar mi impuesto predial",
        "como pago mi impuesto predial", "quiero pagar mis tributos",
        "como pagar mis impuestos municipales", "como saber si ya pague mis arbitrios",
        "como descargar mi recibo de pago", "donde encuentro mi codigo de contribuyente",
        "mi pago no se refleja", "pague y no aparece mi recibo",

        # --- DEUDAS ---
        "como saber mi deuda", "quiero ver cuanto debo", "donde consulto mi deuda",
        "como consultar mi deuda predial", "mi deuda de arbitrios esta pendiente",
        "cuanto debo por predial", "consultar deuda de tributos",
        "como verificar si estoy al dia con mis pagos",

        # --- IMPUESTO PREDIAL ---
        "necesito ayuda con mi impuesto predial", "donde hago el tramite del predial",
        "cuando vence el pago del impuesto predial", "como actualizar mis datos prediales",
        "como hacer la declaracion jurada de predios", "como registro una propiedad",
        "donde encuentro mi codigo catastral", "mi predial tiene observaciones",

        # --- HORARIOS Y ATENCIÓN ---
        "cual es el horario de atencion", "que horario tienen", "a que hora atienden",
        "atienden sabado", "atienden domingos", "estan abiertos hoy",
        "como puedo comunicarme con ustedes", "tienen atencion virtual",
        "hay numero de telefono", "tienen correo de contacto",

        # --- AGRADECIMIENTOS Y DESPEDIDAS ---
        "gracias", "muchas gracias", "gracias por la ayuda", "te agradezco",
        "adios", "hasta luego", "nos vemos", "chau", "bye", "cuidate", "gracias bot",

        # --- PREGUNTAS DE ERROR / AYUDA ---
        "no entiendo como funciona", "el sistema no carga", "tengo un error",
        "no me deja pagar", "me sale error al ingresar", "no encuentro mi tramite",
        "necesito ayuda urgente", "me puedes ayudar", "no funciona la pagina"
    ]

    respuestas = [
        # --- SALUDOS ---
        "¡Hola! 😊 ¿En qué puedo ayudarte hoy?",
        "¡Buenos días! ¿Qué trámite deseas realizar?",
        "¡Buenas tardes! ¿Cómo puedo asistirte?",
        "¡Buenas noches! Espero que estés bien, ¿en qué te ayudo?",
        "¡Hola! 👋 Bienvenido al portal municipal.",
        "¡Hola! ¿Qué consulta deseas hacer?",

        # --- PREGUNTAS GENERALES ---
        "Puedes realizar trámites de pagos, licencias, arbitrios y más en el portal municipal.",
        "Ofrecemos servicios de rentas, licencias, obras, limpieza pública y más.",
        "Puedes hacer tus gestiones presenciales o en línea desde el portal ciudadano.",
        "En el portal municipal encontrarás todas las opciones de trámites disponibles.",
        "Para iniciar un trámite, selecciona la opción correspondiente en el menú principal.",

        # --- PAGOS Y TRIBUTOS ---
        "Puedes pagar tus arbitrios en la sección 'Pagos' del portal municipal o en caja.",
        "Consulta y paga tus arbitrios desde el portal municipal con tu DNI o código de contribuyente.",
        "Para pagar el impuesto predial, accede a la opción 'Predial' en la web o acércate a Rentas.",
        "Puedes pagar tus tributos en línea o en las oficinas municipales.",
        "Si tu pago no aparece, espera unas horas o acércate a la Oficina de Rentas para verificar.",
        "Tu recibo puede descargarse desde el portal de pagos en línea.",
        "Verifica tu deuda o pagos en la sección 'Consultas de contribuyente'.",

        # --- DEUDAS ---
        "Puedes consultar tu deuda en la Oficina de Rentas o en la web municipal.",
        "Ingresa tu DNI o código de contribuyente para ver tu deuda actual.",
        "Tu deuda de predial o arbitrios puede verificarse desde el portal ciudadano.",
        "Puedes pedir una constancia de no adeudo en Rentas o por correo electrónico.",
        "Si tienes una deuda pendiente, puedes pagarla directamente desde la web.",

        # --- IMPUESTO PREDIAL ---
        "El impuesto predial vence en marzo, junio, septiembre y diciembre de cada año.",
        "Puedes hacer la declaración jurada de predios en la Oficina de Catastro.",
        "Para registrar una nueva propiedad, presenta tu título y copia de DNI en Catastro.",
        "Si tienes observaciones en tu predial, comunícate con la Oficina de Rentas.",
        "Puedes actualizar tus datos prediales presentando tu DNI y recibo de predial.",
        "Tu código catastral aparece en la parte superior de tu recibo predial.",

        # --- HORARIOS Y ATENCIÓN ---
        "Atendemos de lunes a viernes de 8:00 a 17:00 horas.",
        "Los sábados atendemos medio día, hasta la 1:00 p.m.",
        "No atendemos domingos ni feriados, pero puedes usar el portal en línea.",
        "También contamos con atención virtual y telefónica.",
        "Puedes comunicarte con nosotros al número 01-2345678 o al correo municipal@muni.gob.pe.",
        "Visítanos en la municipalidad o accede al chat en línea para consultas.",

        # --- AGRADECIMIENTOS Y DESPEDIDAS ---
        "¡De nada! 😊 Estoy aquí para ayudarte.",
        "Gracias a ti por usar el asistente municipal.",
        "¡Hasta luego! Que tengas un excelente día.",
        "Fue un placer ayudarte. ¡Nos vemos pronto!",
        "Cuídate y recuerda que puedes volver al chat cuando lo necesites.",

        # --- PREGUNTAS DE ERROR / AYUDA ---
        "Lamento el inconveniente 😔, intenta actualizar la página o verificar tu conexión.",
        "Si el problema persiste, comunícate con soporte técnico al correo soporte@muni.gob.pe.",
        "¿Podrías indicarme qué error te aparece exactamente?",
        "Puedes intentar acceder nuevamente en unos minutos o desde otro navegador.",
        "Verifica que tus datos sean correctos o intenta limpiar la caché del navegador."
    ]

    return preguntas, respuestas

def augment_text(sentence, p_typo=0.15):
    """Generador sencillo de tipos de errores (drop, swap, repeat)."""
    def make_typos(word):
        if len(word) < 2:
            return [word]
        variants = []
        # drop
        i = random.randrange(len(word))
        variants.append(word[:i] + word[i+1:])
        # swap
        if len(word) > 2:
            i = random.randrange(len(word)-1)
            variants.append(word[:i] + word[i+1] + word[i] + word[i+2:])
        # repeat
        i = random.randrange(len(word))
        variants.append(word[:i] + word[i]*2 + word[i+1:])
        return variants

    tokens = sentence.split()
    out = []
    for t in tokens:
        if random.random() < p_typo:
            out.append(random.choice(make_typos(t)))
        else:
            out.append(t)
    return " ".join(out)


def build_training_data(preguntas, respuestas, augment=False, augment_per_example=2):
    X, y = [], []
    for q, r in zip(preguntas, respuestas):
        q_clean = preprocess_text(q, apply_spell=True)
        X.append(q_clean)
        y.append(r)
        if augment:
            for _ in range(augment_per_example):
                X.append(preprocess_text(augment_text(q), apply_spell=True))
                y.append(r)
    return X, y


def train_pipeline(X_texts, y_labels, tfidf_args=None, clf_args=None):
    tfidf_args = tfidf_args or {"ngram_range": (1, 2), "max_df": 0.9, "min_df": 1}
    clf_args = clf_args or {"max_iter": 500, "random_state": 42, "class_weight": "balanced"}

    pipe = Pipeline([
        ("tfidf", TfidfVectorizer(**tfidf_args)),
        ("clf", LogisticRegression(**clf_args))
    ])

    try:
        X_train, X_test, y_train, y_test = train_test_split(
            X_texts, y_labels, test_size=0.15, random_state=42, stratify=y_labels
        )
    except ValueError:
        print("⚠️ Dataset demasiado pequeño o sin clases repetidas. Dividiendo sin estratificación.")
        X_train, X_test, y_train, y_test = train_test_split(
            X_texts, y_labels, test_size=0.15, random_state=42
        )

    pipe.fit(X_train, y_train)
    preds = pipe.predict(X_test)
    print("=== Classification report (validación rápida) ===")
    print(classification_report(y_test, preds, zero_division=0))
    return pipe


def save_model_bundle(pipe, preguntas, respuestas, filepath=DEFAULT_MODEL_PATH):
    os.makedirs(os.path.dirname(filepath), exist_ok=True)
    bundle = {
        "pipeline": pipe,
        "questions": preguntas,
        "responses": respuestas,
    }
    joblib.dump(bundle, filepath)
    print(f"✅ Modelo y bundle guardados en: {filepath}")


# 🔹 Nueva función principal reutilizable por train_combined.py
def train_chatbot_pipeline(output_path=DEFAULT_MODEL_PATH, augment=False, augment_per_example=2):
    """
    Entrena el pipeline del chatbot (TF-IDF + Logistic Regression)
    y guarda el modelo en la ruta indicada.
    """
    print("⚙️ Iniciando entrenamiento del modelo base (train_pipeline.py)...")
    preguntas, respuestas = default_dataset()
    X, y = build_training_data(preguntas, respuestas, augment=augment, augment_per_example=augment_per_example)
    print(f"Información: {len(X)} muestras de entrenamiento (augment={augment})")
    pipe = train_pipeline(X, y)
    save_model_bundle(pipe, X, y, filepath=output_path)
    print("✅ Entrenamiento del modelo base completado.")
    return output_path


# 🔹 Mantiene compatibilidad con ejecución directa
def main(args):
    train_chatbot_pipeline(output_path=args.output, augment=args.augment, augment_per_example=args.augment_per_example)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Entrena y guarda pipeline TF-IDF + LogisticRegression para el chatbot.")
    parser.add_argument("--output", "-o", default=DEFAULT_MODEL_PATH, help="Ruta de salida del joblib (default: chatbot_core/ml/chatbot_model_v2.joblib)")
    parser.add_argument("--augment", action="store_true", help="Habilitar augmentación de datos (typos).")
    parser.add_argument("--augment-per-example", type=int, default=2, help="Cuántas muestras augmentar por ejemplo (si --augment).")
    args = parser.parse_args()
    main(args)
