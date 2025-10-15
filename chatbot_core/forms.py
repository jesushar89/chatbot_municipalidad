from django import forms

class MessageForm(forms.Form):
    text = forms.CharField(
        label='',
        widget=forms.Textarea(attrs={
            'rows': 2,
            'placeholder': 'Escribe tu mensaje...'
        })
    )
