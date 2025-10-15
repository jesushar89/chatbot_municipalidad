# chatbot_core/ml/preprocess.py
import re
from unidecode import unidecode
from symspellpy import SymSpell, Verbosity
import os

# Inicializamos SymSpell una sola vez
_max_edit_distance = 2
_prefix_length = 7
sym_spell = SymSpell(_max_edit_distance, _prefix_length)

# Buscar el archivo de diccionario
# Puedes crear "frequency_dictionary.txt" más adelante
dict_path = os.path.join(os.path.dirname(__file__), "frequency_dictionary.txt")
if os.path.exists(dict_path):
    sym_spell.load_dictionary(dict_path, term_index=0, count_index=1)
else:
    print("⚠️ No se encontró frequency_dictionary.txt — la corrección ortográfica no se aplicará.")

def normalize_text(text: str) -> str:
    """Limpieza y normalización del texto."""
    if not text:
        return ""
    text = text.strip().lower()
    text = re.sub(r"https?:\/\/\S+|www\.\S+", " ", text)  # quitar URLs
    text = re.sub(r"\S+@\S+", " ", text)  # quitar correos
    text = re.sub(r"[^\w\s¿¡]", " ", text)  # quitar signos innecesarios
    text = unidecode(text)  # quitar acentos
    text = re.sub(r"\s+", " ", text).strip()
    return text

def correct_spelling(text: str) -> str:
    """Corrige palabras usando SymSpell si el diccionario está cargado."""
    if not text or not sym_spell.word_count:
        return text
    tokens = text.split()
    corrected = []
    for token in tokens:
        suggestions = sym_spell.lookup(token, Verbosity.CLOSEST, max_edit_distance=_max_edit_distance)
        if suggestions:
            corrected.append(suggestions[0].term)
        else:
            corrected.append(token)
    return " ".join(corrected)

def preprocess_text(text: str, apply_spell: bool = True) -> str:
    """Normaliza y corrige el texto."""
    clean = normalize_text(text)
    if apply_spell:
        clean = correct_spelling(clean)
    return clean
