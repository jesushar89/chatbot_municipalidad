from django.db.models.signals import post_save
from django.dispatch import receiver
from django.core.management import call_command
from chatbot_core.models import Message
import threading

# Umbral de mensajes para entrenar automáticamente
TRAIN_THRESHOLD = 20  # puedes ajustar a 10, 50, etc.

@receiver(post_save, sender=Message)
def auto_train_retrieval(sender, instance, created, **kwargs):
    if not created or instance.sender != Message.SENDER_USER:
        return  # Solo cuenta mensajes nuevos de usuario

    total_messages = Message.objects.filter(sender=Message.SENDER_USER).count()

    if total_messages % TRAIN_THRESHOLD == 0:
        # Entrenamiento en segundo plano para no bloquear el hilo principal
        threading.Thread(target=call_command, args=('train_retrieval',)).start()
        print(f"⚙️ Entrenamiento automático iniciado tras {total_messages} mensajes de usuario.")
