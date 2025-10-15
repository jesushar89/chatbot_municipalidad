from django.db import models

class Conversation(models.Model):
    title = models.CharField(max_length=255, blank=True)
    session_key = models.CharField(max_length=64, blank=True, null=True)
    created_at = models.DateTimeField(auto_now_add=True)
    is_active = models.BooleanField(default=True)

    def __str__(self):
        return f"Conv #{self.id} - {self.title or 'sin título'}"

class Message(models.Model):
    SENDER_USER = 'user'
    SENDER_BOT = 'bot'
    SENDER_CHOICES = [
        (SENDER_USER, 'Usuario'),
        (SENDER_BOT, 'Bot'),
    ]

    conversation = models.ForeignKey(Conversation, related_name='messages', on_delete=models.CASCADE)
    sender = models.CharField(max_length=10, choices=SENDER_CHOICES)
    text = models.TextField()
    cleaned_text = models.TextField(blank=True, null=True)
    intent_detected = models.CharField(max_length=100, blank=True, null=True)
    confidence = models.FloatField(default=0.0)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['created_at']

    def __str__(self):
        return f"{self.get_sender_display()}: {self.text[:50]}"