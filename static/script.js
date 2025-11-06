// ==============================
// script.js unificado con funcionalidad de ventana flotante
// ==============================
document.addEventListener("DOMContentLoaded", () => {
    const chatButton = document.getElementById("chat-button");
    const chatWindow = document.getElementById("chat-window");
    const closeChat = document.getElementById("close-chat");
    const menuOptions = document.getElementById("menu-options");
    const chatContainer = document.getElementById("chat-container");
    const input = document.getElementById("user-input");
    const sendBtn = document.getElementById("send-btn");
    const chatBox = document.getElementById("chat-box");
    const menuButtons = document.querySelectorAll(".menu-btn");

    // ==============================
    // Control de ventana flotante
    // ==============================
    chatButton.addEventListener("click", () => {
        chatWindow.classList.toggle("hidden");
    });
    
    closeChat.addEventListener("click", () => {
        chatWindow.classList.add("hidden");
    });

    // ==============================
    // Variable para controlar si el bot está escribiendo
    // ==============================
    let botEscribiendo = false;

    // ==============================
    // Función para añadir mensajes al chat
    // ==============================
    function addMessage(text, sender) {
        const messageDiv = document.createElement("div");
        messageDiv.classList.add("message", sender);

        const icon = document.createElement("span");
        icon.textContent = sender === "user" ? "👤 " : "🤖 ";

        const messageText = document.createElement("span");
        messageText.textContent = text;

        messageDiv.appendChild(icon);
        messageDiv.appendChild(messageText);

        chatBox.appendChild(messageDiv);
        chatBox.scrollTop = chatBox.scrollHeight; // siempre abajo
    }

    // ==============================
    // Efecto de escritura progresiva (typing effect)
    // ==============================
    function typeWriterEffect(elemento, texto, velocidad = 30) {
        return new Promise((resolve) => {
            botEscribiendo = true;
            sendBtn.disabled = true;
            input.disabled = true;

            let index = 0;
            const iconElement = elemento.querySelector("span:first-child") || elemento.childNodes[0];
            const textElement = document.createElement("span");

            // Limpiar el contenido y mantener solo el icono
            elemento.innerHTML = "";
            if (iconElement && iconElement.textContent === "🤖 ") {
                elemento.appendChild(iconElement);
            } else {
                const newIcon = document.createElement("span");
                newIcon.textContent = "🤖 ";
                elemento.appendChild(newIcon);
            }
            elemento.appendChild(textElement);

            // Agregar clase para mostrar cursor parpadeante
            elemento.classList.add("typing");

            function escribirCaracter() {
                if (index < texto.length) {
                    textElement.textContent += texto.charAt(index);
                    index++;
                    chatBox.scrollTop = chatBox.scrollHeight;
                    setTimeout(escribirCaracter, velocidad);
                } else {
                    // Quitar cursor parpadeante al terminar
                    elemento.classList.remove("typing");
                    botEscribiendo = false;
                    sendBtn.disabled = false;
                    input.disabled = false;
                    resolve();
                }
            }

            escribirCaracter();
        });
    }

    // ==============================
    // Función para manejar el envío al backend
    // ==============================
    async function enviarMensaje(mensaje) {
        if (!mensaje || botEscribiendo) return;

        // Mostrar mensaje del usuario
        addMessage(mensaje, "user");

        // Indicador de carga del bot
        const loadingDiv = document.createElement("div");
        loadingDiv.classList.add("message", "bot", "loading");
        loadingDiv.innerHTML = "🤖 <span>.</span><span>.</span><span>.</span>";
        chatBox.appendChild(loadingDiv);
        chatBox.scrollTop = chatBox.scrollHeight;

        // Desactivar input mientras carga
        sendBtn.disabled = true;
        input.disabled = true;

        try {
            // Llamada al backend Flask
            const response = await fetch("/chat", {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ mensaje })
            });

            const data = await response.json();

            // Quitar el indicador de carga
            loadingDiv.classList.remove("loading");

            // Usar efecto de escritura progresiva
            await typeWriterEffect(loadingDiv, data.respuesta, 30);

        } catch (error) {
            loadingDiv.classList.remove("loading");
            loadingDiv.textContent = "🤖 Ups, el servidor no respondió. Intenta otra vez.";
            sendBtn.disabled = false;
            input.disabled = false;
            console.error("Error en fetch:", error);
        } finally {
            chatBox.scrollTop = chatBox.scrollHeight;
        }
    }

    // ==============================
    // Eventos
    // ==============================

    // Botón enviar
    sendBtn.addEventListener("click", () => {
        if (botEscribiendo) return;
        const mensaje = input.value.trim();
        if (mensaje) {
            enviarMensaje(mensaje);
            input.value = "";
        }
    });

    // Tecla Enter
    input.addEventListener("keypress", (e) => {
        if (e.key === "Enter") {
            if (botEscribiendo) return;
            const mensaje = input.value.trim();
            if (mensaje) {
                enviarMensaje(mensaje);
                input.value = "";
            }
        }
    });

    // Botones del menú inicial
    menuButtons.forEach(btn => {
        btn.addEventListener("click", () => {
            const opcion = btn.getAttribute("data-option");
            enviarMensaje(opcion);

            // Oculta menú y muestra chat (solo para ventana flotante)
            if (menuOptions && chatContainer) {
                menuOptions.classList.add("hidden");
                chatContainer.classList.remove("hidden");
            }
        });
    });

    // ==============================
    // Función para limpiar conversación
    // ==============================
    async function limpiarConversacion() {
        try {
            const response = await fetch("/limpiar-conversacion", {
                method: "POST",
                headers: { "Content-Type": "application/json" }
            });

            const data = await response.json();

            if (data.status === "success") {
                // Limpiar chat visualmente
                chatBox.innerHTML = "";

                // Mostrar mensaje de confirmación
                addMessage("Conversación reiniciada. ¡Empecemos de nuevo! 🔄", "bot");

                // Volver a mostrar el menú inicial
                if (menuOptions && chatContainer) {
                    chatContainer.classList.add("hidden");
                    menuOptions.classList.remove("hidden");
                }
            }
        } catch (error) {
            console.error("Error al limpiar conversación:", error);
            addMessage("Error al reiniciar la conversación.", "bot");
        }
    }

    // Botón para limpiar conversación
    const limpiarBtn = document.getElementById("limpiar-btn");
    if (limpiarBtn) {
        limpiarBtn.addEventListener("click", () => {
            if (confirm("¿Deseas iniciar una nueva conversación? Se perderá el historial actual.")) {
                limpiarConversacion();
            }
        });
    }
});