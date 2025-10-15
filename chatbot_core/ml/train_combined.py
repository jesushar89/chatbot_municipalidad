"""
chatbot_core/ml/train_combined.py

Este script ejecuta ambos entrenamientos:
1️⃣ Modelo base (TF-IDF + LogisticRegression) desde train_pipeline.py
2️⃣ Modelo de recuperación (retrieval) desde management/commands/train_retrieval.py

Luego combina sus resultados y guarda un modelo conjunto.

Ejecutar con:
    python -m chatbot_core.ml.train_combined
"""

import os
import joblib
import shutil
from django.core.management import call_command
from chatbot_core.ml.train_pipeline import train_chatbot_pipeline
from django.conf import settings

# 📂 Rutas base seguras
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
MODEL_DIR = os.path.join(BASE_DIR)
PIPELINE_MODEL_PATH = os.path.join(MODEL_DIR, "chatbot_model_v2.joblib")
RETRIEVAL_MODEL_PATH = os.path.join(MODEL_DIR, "chatbot_retrieval_model.joblib")
COMBINED_MODEL_PATH = os.path.join(MODEL_DIR, "chatbot_model_combined.joblib")

# 📢 Umbrales y configuración general
MIN_FILES_REQUIRED = 2  # Pipeline + Retrieval deben existir


def clean_old_models():
    """Elimina solo los modelos principales antes de reentrenar."""
    for path in [PIPELINE_MODEL_PATH, COMBINED_MODEL_PATH]:
        if os.path.exists(path):
            try:
                os.remove(path)
                print(f"🧹 Archivo anterior eliminado: {path}")
            except Exception as e:
                print(f"⚠️ No se pudo eliminar {path}: {e}")


def verify_model_exists(path, name):
    """Verifica si el modelo fue creado correctamente."""
    if not os.path.exists(path):
        print(f"❌ Error: el modelo {name} no fue generado correctamente.")
        return False
    print(f"✅ {name} encontrado en: {path}")
    return True


def train_combined():
    """
    Ejecuta los dos entrenamientos y combina ambos modelos.
    """
    print("\n🚀 Iniciando entrenamiento combinado del chatbot...\n")

    # --- LIMPIAR MODELOS ANTERIORES ---
    clean_old_models()

    # --- 1️⃣ Entrenar modelo base ---
    print("🔹 Paso 1: Entrenando modelo base (TF-IDF + LogisticRegression)...")
    try:
        train_chatbot_pipeline(output_path=PIPELINE_MODEL_PATH, augment=True)
        verify_model_exists(PIPELINE_MODEL_PATH, "Modelo base")
    except Exception as e:
        print(f"❌ Error al entrenar modelo base: {e}")

    # --- 2️⃣ Entrenar modelo retrieval ---
# --- 2️⃣ Entrenar modelo retrieval ---
    print("\n🔹 Paso 2: Entrenando modelo de recuperación (retrieval)...")
    try:
        # Ejecutar el comando de Django
        call_command("train_retrieval")

        # 🔄 Esperar a que se escriba el archivo antes de continuar
        import time
        time.sleep(2)

        # Verificar manualmente que el modelo existe
        if verify_model_exists(RETRIEVAL_MODEL_PATH, "Modelo retrieval"):
            print("✅ Modelo de recuperación entrenado correctamente.")
        else:
            print("⚠️ El modelo de recuperación no fue encontrado tras entrenar.")
    except Exception as e:
        print(f"⚠️ Error al ejecutar train_retrieval: {e}")
    # --- 3️⃣ Combinar ambos resultados ---
    print("\n🔹 Paso 3: Combinando modelos...")

    combined_bundle = {}
    if os.path.exists(PIPELINE_MODEL_PATH):
        combined_bundle["pipeline_bundle"] = joblib.load(PIPELINE_MODEL_PATH)
    if os.path.exists(RETRIEVAL_MODEL_PATH):
        combined_bundle["retrieval_model"] = joblib.load(RETRIEVAL_MODEL_PATH)

    if len(combined_bundle) >= MIN_FILES_REQUIRED:
        joblib.dump(combined_bundle, COMBINED_MODEL_PATH)
        print(f"\n✅ Modelo combinado guardado en: {COMBINED_MODEL_PATH}")
    else:
        print("❌ No se pudieron combinar los modelos. Faltan componentes.")

    print("\n🎯 Entrenamiento combinado finalizado correctamente.")
    print("----------------------------------------------------------")
    print(f"📦 Modelos generados en: {MODEL_DIR}")
    print("----------------------------------------------------------")


if __name__ == "__main__":
    train_combined()
