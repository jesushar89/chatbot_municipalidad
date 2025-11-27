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
    // Variables globales
    // ==============================
    let botEscribiendo = false;
    let ultimaConversacionId = null;  // ID de la última conversación para calificación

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
    // Sistema de Calificación con Estrellas
    // ==============================

    function agregarCalificacion(elementoRespuesta) {
        /**
         * Agrega estrellas de calificación (1-5) después de una respuesta del bot
         */
        const ratingDiv = document.createElement('div');
        ratingDiv.classList.add('rating-container');
        ratingDiv.innerHTML = `
            <div class="rating-stars">
                <span class="rating-label">¿Te fue útil?</span>
                <span class="star" data-rating="1">⭐</span>
                <span class="star" data-rating="2">⭐</span>
                <span class="star" data-rating="3">⭐</span>
                <span class="star" data-rating="4">⭐</span>
                <span class="star" data-rating="5">⭐</span>
            </div>
            <div class="rating-thanks hidden">¡Gracias por tu calificación!</div>
        `;

        chatBox.appendChild(ratingDiv);
        chatBox.scrollTop = chatBox.scrollHeight;

        // Event listeners para las estrellas
        const stars = ratingDiv.querySelectorAll('.star');
        stars.forEach(star => {
            star.addEventListener('click', async () => {
                const rating = parseInt(star.getAttribute('data-rating'));
                await enviarCalificacion(rating);

                // Mostrar agradecimiento y ocultar estrellas
                ratingDiv.querySelector('.rating-stars').classList.add('hidden');
                ratingDiv.querySelector('.rating-thanks').classList.remove('hidden');
            });

            // Efecto hover - resalta las estrellas hasta la seleccionada
            star.addEventListener('mouseenter', () => {
                const rating = parseInt(star.getAttribute('data-rating'));
                stars.forEach((s, index) => {
                    if (index < rating) {
                        s.classList.add('hover');
                    } else {
                        s.classList.remove('hover');
                    }
                });
            });
        });

        // Limpiar hover al salir del contenedor
        ratingDiv.addEventListener('mouseleave', () => {
            stars.forEach(s => s.classList.remove('hover'));
        });
    }

    async function enviarCalificacion(rating) {
        /**
         * Envía la calificación al backend
         */
        try {
            const response = await fetch("/calificar", {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({
                    conversacion_id: ultimaConversacionId,
                    calificacion: rating
                })
            });

            const data = await response.json();
            console.log(`✅ Calificación enviada: ${rating} estrellas -`, data.mensaje);
        } catch (error) {
            console.error("❌ Error al enviar calificación:", error);
        }
    }

    function agregarCalificacionManual() {
        /**
         * Muestra el sistema de calificación cuando el usuario hace clic en el botón
         */
        const ratingDiv = document.createElement('div');
        ratingDiv.classList.add('rating-container', 'rating-manual');
        ratingDiv.innerHTML = `
            <div class="rating-stars">
                <span class="rating-label">¿Cómo ha sido tu experiencia?</span>
                <span class="star" data-rating="1">⭐</span>
                <span class="star" data-rating="2">⭐</span>
                <span class="star" data-rating="3">⭐</span>
                <span class="star" data-rating="4">⭐</span>
                <span class="star" data-rating="5">⭐</span>
            </div>
            <div class="rating-thanks hidden">¡Gracias por tu calificación!</div>
        `;

        chatBox.appendChild(ratingDiv);
        chatBox.scrollTop = chatBox.scrollHeight;

        // Event listeners para las estrellas
        const stars = ratingDiv.querySelectorAll('.star');
        stars.forEach(star => {
            star.addEventListener('click', async () => {
                const rating = parseInt(star.getAttribute('data-rating'));
                await enviarCalificacion(rating);

                ratingDiv.querySelector('.rating-stars').classList.add('hidden');
                ratingDiv.querySelector('.rating-thanks').classList.remove('hidden');

                // Opcional: ocultar después de 3 segundos
                setTimeout(() => {
                    ratingDiv.remove();
                }, 3000);
            });

            star.addEventListener('mouseenter', () => {
                const rating = parseInt(star.getAttribute('data-rating'));
                stars.forEach((s, index) => {
                    if (index < rating) {
                        s.classList.add('hover');
                    } else {
                        s.classList.remove('hover');
                    }
                });
            });
        });

        ratingDiv.addEventListener('mouseleave', () => {
            stars.forEach(s => s.classList.remove('hover'));
        });
    }

async function crearBarraEfectividad(fuente, modeloUsado, pregunta) {
    /**
     * Crea una barra de efectividad con estadísticas de popularidad
     * @param {string} fuente - Fuente de la respuesta (RAG, BD, OLLAMA, etc.)
     * @param {string} modeloUsado - Modelo usado (opcional)
     * @param {string} pregunta - Pregunta del usuario para obtener estadísticas
     * @returns {object} - {div, porcentaje, label}
     */

    let porcentaje = 0;
    let label = '';
    let clase = '';
    let icono = '';

    // Mapeo de fuentes a efectividad
    if (fuente && fuente.includes('RAG')) {
        porcentaje = fuente.includes('CONTEXTO') ? 95 : 90;
        label = fuente.includes('CONTEXTO') ? 'RAG con contexto' : 'Búsqueda semántica (RAG)';
        clase = 'rag';
        icono = '🔍';
    }
    else if (fuente === 'BD') {
        porcentaje = 98;
        label = 'Base de datos (coincidencia exacta)';
        clase = 'bd';
        icono = '💾';
    }
    else if (fuente && fuente.includes('OLLAMA')) {
        porcentaje = fuente.includes('CONTEXTO') ? 82 : 75;
        label = fuente.includes('CONTEXTO') ? 'IA Local (con contexto)' : 'IA Local (Ollama)';
        clase = 'ollama';
        icono = '🤖';
    }
    else if (fuente && fuente.includes('IA')) {
        porcentaje = fuente.includes('CONTEXTO') ? 72 : 68;
        label = 'IA en la nube (HuggingFace)';
        clase = 'ollama';
        icono = '☁️';
    }
    else if (fuente === 'FALLBACK') {
        porcentaje = 40;
        label = 'Respuesta predefinida (fallback)';
        clase = 'fallback';
        icono = '⚠️';
    }
    else if (fuente === 'MENU') {
        porcentaje = 85;
        label = 'Opción del menú';
        clase = 'menu';
        icono = '📋';
    }
    else if (fuente && fuente.includes('INTENCION')) {
        porcentaje = 88;
        label = 'Intención detectada';
        clase = 'intention';
        icono = '💡';
    }
    else if (fuente && fuente.includes('ANTI_REPETICION')) {
        porcentaje = 60;
        label = 'Respuesta variada';
        clase = 'ollama';
        icono = '🔄';
    }
    else {
        porcentaje = 50;
        label = 'Respuesta procesada';
        clase = 'ollama';
        icono = '❓';
    }

    // NUEVO: Obtener estadísticas de la pregunta
    let estadisticas = null;
    try {
        const response = await fetch('/api/estadisticas-pregunta', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ pregunta: pregunta })
        });
        estadisticas = await response.json();
    } catch (error) {
        console.error('Error al obtener estadísticas:', error);
    }

    // Construir HTML con estadísticas
    let estadisticasHTML = '';
    if (estadisticas && !estadisticas.error) {
        const badges = [];

        // Badge de popularidad
        if (estadisticas.porcentaje_popularidad >= 70) {
            badges.push(`<span class="badge badge-popular">🔥 Top ${Math.round(100 - estadisticas.porcentaje_popularidad)}% más consultada</span>`);
        }

        // Badge de satisfacción
        if (estadisticas.satisfaccion_promedio !== null && estadisticas.satisfaccion_promedio >= 4.0) {
            badges.push(`<span class="badge badge-satisfaction">⭐ ${estadisticas.satisfaccion_promedio} promedio</span>`);
        } else if (estadisticas.satisfaccion_promedio !== null) {
            badges.push(`<span class="badge badge-satisfaction-low">📊 ${estadisticas.satisfaccion_promedio}⭐ promedio</span>`);
        }

        if (badges.length > 0) {
            estadisticasHTML = `<div class="effectiveness-badges">${badges.join(' ')}</div>`;
        }
    }

    // Crear el elemento HTML
    const effectivenessDiv = document.createElement('div');
    effectivenessDiv.classList.add('effectiveness-bar', clase);
    effectivenessDiv.innerHTML = `
        <div class="effectiveness-bar-label">
            <div class="effectiveness-bar-label-text">
                <span>${icono}</span>
                <span>${label}</span>
            </div>
            <span class="effectiveness-percentage">${porcentaje}%</span>
        </div>
        <div class="effectiveness-progress">
            <div class="effectiveness-progress-bar" style="width: 0%"></div>
        </div>
        ${estadisticasHTML}
    `;

    // Animar la barra (después de inserción en DOM)
    setTimeout(() => {
        const progressBar = effectivenessDiv.querySelector('.effectiveness-progress-bar');
        progressBar.style.width = porcentaje + '%';
    }, 100);

    return {
        div: effectivenessDiv,
        porcentaje: porcentaje,
        label: label
    };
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

            // Guardar ID de conversación para calificación
            ultimaConversacionId = data.conversacion_id;

            // Obtener fuente de la respuesta
            const fuente = data.fuente || null;
            const modeloUsado = data.modelo_usado || null;

            // Quitar el indicador de carga
            loadingDiv.classList.remove("loading");

            // Usar efecto de escritura progresiva
            await typeWriterEffect(loadingDiv, data.respuesta, 30);

            // Crear barra de efectividad con estadísticas
            const barraEfectividad = await crearBarraEfectividad(fuente, modeloUsado, mensaje);

            // Agregar la barra de efectividad
            chatBox.appendChild(barraEfectividad.div);
            chatBox.scrollTop = chatBox.scrollHeight;

            // Ya NO agregar calificación automáticamente
            // (se agregará solo cuando el usuario haga clic en el botón "Calificar")
            // agregarCalificacion(loadingDiv);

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

    // Event listener para el botón "Calificar"
    const btnCalificar = document.getElementById('btn-calificar');
    if (btnCalificar) {
        btnCalificar.addEventListener('click', function() {
            if (!ultimaConversacionId) {
                alert('Aún no has tenido ninguna conversación para calificar.');
                return;
            }

            // Mostrar sistema de calificación
            agregarCalificacionManual();
        });
    }
});