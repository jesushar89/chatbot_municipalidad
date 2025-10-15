from django.core.management.base import BaseCommand
from chatbot_core.models import Conversation, Message
from sklearn.feature_extraction.text import TfidfVectorizer
import joblib, os
from django.conf import settings

MODEL_DIR = os.path.join(settings.BASE_DIR, 'chatbot_core', 'ml')
MODEL_PATH = os.path.join(MODEL_DIR, 'chatbot_retrieval_model.joblib')

class Command(BaseCommand):
    help = 'Entrena o actualiza el modelo ML con las conversaciones almacenadas en BD'

    def handle(self, *args, **options):
        conversations = Conversation.objects.count()
        messages = Message.objects.count()
        self.stdout.write(f"🔍 Analizando {conversations} conversaciones y {messages} mensajes...")

        pairs = []
        for conv in Conversation.objects.all():
            msgs = list(conv.messages.order_by('created_at'))
            for i, m in enumerate(msgs):
                if m.sender == Message.SENDER_USER:
                    bot_text = None
                    for j in range(i+1, len(msgs)):
                        if msgs[j].sender == Message.SENDER_BOT:
                            bot_text = msgs[j].text
                            break
                    if bot_text:
                        pairs.append((m.text.strip(), bot_text.strip()))

        if not pairs:
            self.stdout.write(self.style.WARNING('⚠️ No hay pares usuario->bot para entrenar.'))
            return

        user_texts = [p[0] for p in pairs]
        responses = [p[1] for p in pairs]

        vectorizer = TfidfVectorizer(
            ngram_range=(1,2),
            max_features=20000,
        )
        X = vectorizer.fit_transform(user_texts)

        os.makedirs(MODEL_DIR, exist_ok=True)
        model = {'vectorizer': vectorizer, 'X': X, 'responses': responses}
        joblib.dump(model, MODEL_PATH)

        self.stdout.write(self.style.SUCCESS(
            f"✅ Modelo actualizado correctamente con {len(pairs)} pares de conversación.\n"
            f"📦 Guardado en: {MODEL_PATH}"
        ))
