import os
from dotenv import load_dotenv

load_dotenv()

DB_CONFIG = {
    "host": os.getenv("DB_HOST"),
    "user": os.getenv("DB_USER"),
    "password": os.getenv("DB_PASSWORD"),
    "database": os.getenv("DB_NAME"),
    "connection_timeout": 10,      # Timeout de conexión en segundos
    "autocommit": False             # Control manual de commits
}

# API Hugging Face
HF_API_KEY = os.getenv("HF_API_KEY")

# Modelo
HF_URL = "https://api-inference.huggingface.co/models/HuggingFaceH4/zephyr-7b-beta"