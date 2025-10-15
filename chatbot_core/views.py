# chatbot_core/views.py
from django.shortcuts import render, redirect
from django.urls import reverse
from .models import Conversation, Message
from .forms import MessageForm
from .ml_utils import get_bot_response

def panel(request):
    """
    Vista principal del chatbot municipal.
    Crea una conversación por sesión y gestiona los mensajes usuario ↔ bot.
    """

    # Buscar conversación asociada a la sesión del usuario
    conv_id = request.session.get('chat_conv_id')

    if conv_id:
        try:
            conv = Conversation.objects.get(pk=conv_id, is_active=True)
        except Conversation.DoesNotExist:
            conv = Conversation.objects.create()
            request.session['chat_conv_id'] = conv.id
    else:
        conv = Conversation.objects.create()
        request.session['chat_conv_id'] = conv.id

    # Si se envía un mensaje desde el formulario
    if request.method == 'POST':
        form = MessageForm(request.POST)
        if form.is_valid():
            user_text = form.cleaned_data['text'].strip()

            if user_text:
                # Guardar mensaje del usuario
                Message.objects.create(
                    conversation=conv,
                    sender=Message.SENDER_USER,
                    text=user_text
                )

                # Obtener respuesta del bot (modelo ML)
                bot_text = get_bot_response(user_text)

                # Guardar respuesta del bot
                Message.objects.create(
                    conversation=conv,
                    sender=Message.SENDER_BOT,
                    text=bot_text
                )

            # Redirigir para evitar reenvío de formulario
            return redirect(reverse('chatbot:panel'))
    else:
        form = MessageForm()

    # Obtener historial de conversación
    messages = conv.messages.all()

    return render(request, 'chatbot/panel.html', {
        'conversation': conv,
        'messages': messages,
        'form': form,
    })
