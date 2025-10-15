from django.apps import AppConfig


class ChatbotCoreConfig(AppConfig):
    default_auto_field = 'django.db.models.BigAutoField'
    name = 'chatbot_core'

    def ready(self):
        import chatbot_core.signals
