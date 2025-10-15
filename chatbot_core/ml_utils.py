# chatbot_core/ml_utils.py
import os
import joblib
import numpy as np
from sklearn.metrics.pairwise import cosine_similarity
from django.conf import settings
from chatbot_core.ml.preprocess import preprocess_text

# === RUTAS DE MODELOS ===
MODEL_COMBINED = os.path.join(settings.BASE_DIR, 'chatbot_core', 'ml', 'chatbot_model_combined.joblib')
MODEL_PIPELINE = os.path.join(settings.BASE_DIR, 'chatbot_core', 'ml', 'chatbot_model_v2.joblib')
MODEL_RETRIEVAL = os.path.join(settings.BASE_DIR, 'chatbot_core', 'ml', 'chatbot_retrieval_model.joblib')
MODEL_OLD = os.path.join(settings.BASE_DIR, 'chatbot_core', 'ml', 'chatbot_model.pkl')

FALLBACK_TEXT = "Lo siento, aún estoy aprendiendo. ¿Podrías reformular tu pregunta?"

# Caché global
_model_bundle = None


def _load_model_bundle():
    """
    Carga el modelo más reciente disponible.
    Prioridad:
      1️⃣ Modelo combinado (pipeline + retrieval)
      2️⃣ Pipeline individual
      3️⃣ Retrieval individual
      4️⃣ Modelo clásico .pkl
    """
    global _model_bundle
    if _model_bundle is not None:
        return _model_bundle

    bundle = {}

    # --- 1️⃣ Modelo combinado ---
    if os.path.exists(MODEL_COMBINED):
        try:
            print("✅ Cargando modelo combinado (pipeline + retrieval)...")
            bundle = joblib.load(MODEL_COMBINED)
            return bundle
        except Exception as e:
            print(f"⚠️ Error al cargar modelo combinado: {e}")

    # --- 2️⃣ Modelo pipeline individual ---
    if os.path.exists(MODEL_PIPELINE):
        try:
            print("✅ Cargando modelo base (pipeline v2)...")
            pipeline_bundle = joblib.load(MODEL_PIPELINE)
            bundle["pipeline_bundle"] = pipeline_bundle
        except Exception as e:
            print(f"⚠️ Error al cargar pipeline v2: {e}")

    # --- 3️⃣ Modelo retrieval individual ---
    if os.path.exists(MODEL_RETRIEVAL):
        try:
            print("✅ Cargando modelo retrieval (independiente)...")
            retrieval_bundle = joblib.load(MODEL_RETRIEVAL)
            bundle["retrieval_model"] = retrieval_bundle
        except Exception as e:
            print(f"⚠️ Error al cargar retrieval: {e}")

    # --- 4️⃣ Modelo antiguo ---
    if os.path.exists(MODEL_OLD):
        try:
            print("⚠️ Cargando modelo clásico (.pkl) por compatibilidad...")
            bundle["legacy_model"] = joblib.load(MODEL_OLD)
        except Exception as e:
            print(f"⚠️ Error al cargar modelo clásico: {e}")

    if not bundle:
        print("❌ No se encontró ningún modelo entrenado disponible.")
        return None

    _model_bundle = bundle
    return _model_bundle


def get_bot_response(text: str) -> str:
    """
    Obtiene la mejor respuesta del chatbot según el modelo más reciente disponible.
    Flujo de decisión:
      1️⃣ Modelo combinado → usa pipeline y retrieval
      2️⃣ Pipeline solo → predicción + similitud
      3️⃣ Retrieval solo → similitud pura
      4️⃣ Modelo clásico → fallback
    """
    bundle = _load_model_bundle()
    if not bundle:
        return FALLBACK_TEXT

    user_input = preprocess_text(text, apply_spell=True)

    # --- 1️⃣ Si es modelo combinado ---
    if "pipeline_bundle" in bundle or "retrieval_model" in bundle:
        # Sub-bundles
        pipeline_data = bundle.get("pipeline_bundle")
        retrieval_data = bundle.get("retrieval_model")

        # === PIPELINE ===
        if pipeline_data and "pipeline" in pipeline_data:
            pipe = pipeline_data["pipeline"]
            questions = pipeline_data.get("questions", [])
            responses = pipeline_data.get("responses", [])

            try:
                if hasattr(pipe, "predict_proba"):
                    probs = pipe.predict_proba([user_input])[0]
                    best_idx = np.argmax(probs)
                    best_prob = probs[best_idx]
                    pred = pipe.classes_[best_idx]
                    if best_prob >= 0.6:
                        return pred
            except Exception as e:
                print(f"⚠️ Error predict_proba pipeline: {e}")

            # Fallback TF-IDF
            try:
                vectorizer = pipe.named_steps.get("tfidf")
                if vectorizer is not None and questions:
                    Xq = vectorizer.transform([user_input])
                    Xc = vectorizer.transform(questions)
                    sims = cosine_similarity(Xq, Xc)[0]
                    best = np.argmax(sims)
                    if sims[best] > 0.45:
                        return responses[best]
            except Exception as e:
                print(f"⚠️ Error similitud pipeline: {e}")

        # === RETRIEVAL ===
        if retrieval_data:
            try:
                vectorizer = retrieval_data.get("vectorizer")
                corpus = retrieval_data.get("corpus", [])
                answers = retrieval_data.get("answers", [])
                if vectorizer is not None and corpus and answers:
                    Xq = vectorizer.transform([user_input])
                    Xc = vectorizer.transform(corpus)
                    sims = cosine_similarity(Xq, Xc)[0]
                    best = np.argmax(sims)
                    if sims[best] > 0.4:
                        return answers[best]
            except Exception as e:
                print(f"⚠️ Error retrieval: {e}")

    # --- 2️⃣ Solo pipeline ---
    if "pipeline_bundle" in bundle and "pipeline" in bundle["pipeline_bundle"]:
        try:
            pipe = bundle["pipeline_bundle"]["pipeline"]
            pred = pipe.predict([user_input])[0]
            return pred
        except Exception as e:
            print(f"⚠️ Error pipeline simple: {e}")

    # --- 3️⃣ Solo retrieval ---
    if "retrieval_model" in bundle:
        try:
            retrieval = bundle["retrieval_model"]
            vectorizer = retrieval.get("vectorizer")
            corpus = retrieval.get("corpus", [])
            answers = retrieval.get("answers", [])
            if vectorizer is not None and corpus and answers:
                Xq = vectorizer.transform([user_input])
                Xc = vectorizer.transform(corpus)
                sims = cosine_similarity(Xq, Xc)[0]
                best = np.argmax(sims)
                if sims[best] > 0.4:
                    return answers[best]
        except Exception as e:
            print(f"⚠️ Error retrieval simple: {e}")

    # --- 4️⃣ Modelo clásico (pkl) ---
    if "legacy_model" in bundle:
        try:
            legacy = bundle["legacy_model"]
            pred = legacy.predict([user_input])[0]
            return pred
        except Exception as e:
            print(f"⚠️ Error modelo clásico: {e}")

    # --- Fallback final ---
    return FALLBACK_TEXT
