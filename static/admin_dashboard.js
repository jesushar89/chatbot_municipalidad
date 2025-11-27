// Variables globales para los gráficos
let chartTendencias, chartFuentes, chartCategorias, chartHoras;


document.addEventListener('DOMContentLoaded', async () => {
    console.log('Dashboard cargado');
    await cargarDashboard();
});

async function cargarDashboard() {
    try {
        // Cargar todas las métricas en paralelo
        await Promise.all([
            cargarMetricasGenerales(),
            cargarTendencias(),
            cargarDistribucionFuentes(),
            cargarCategorias(),
            cargarSatisfaccionPorHora(),
            cargarTopPreguntas(),
            cargarPreguntasMejorar()
        ]);

        console.log('✅ Dashboard cargado completamente');
    } catch (error) {
        console.error('❌ Error al cargar dashboard:', error);
        alert('Error al cargar el dashboard. Por favor recarga la página.');
    }
}

async function cargarMetricasGenerales() {
    try {
        const response = await fetch('/admin/api/metricas-generales');
        const result = await response.json();

        if (result.status === 'success') {
            const data = result.data;

            document.getElementById('total-conversaciones').textContent = data.total_conversaciones.toLocaleString();
            document.getElementById('usuarios-unicos').textContent = data.usuarios_unicos.toLocaleString();
            document.getElementById('satisfaccion-promedio').textContent = data.satisfaccion_promedio + ' ⭐';
            document.getElementById('tiempo-promedio').textContent = data.tiempo_respuesta_promedio + 's';
            document.getElementById('consultas-hoy').textContent = data.consultas_hoy.toLocaleString();
        }
    } catch (error) {
        console.error('Error al cargar métricas generales:', error);
    }
}


async function cargarTendencias() {
    try {
        const response = await fetch('/admin/api/tendencias');
        const result = await response.json();

        if (result.status === 'success') {
            const datos = result.data;

            const labels = datos.map(d => d.fecha);
            const consultas = datos.map(d => d.total_consultas);
            const usuarios = datos.map(d => d.usuarios_unicos);
            const satisfaccion = datos.map(d => d.satisfaccion_promedio);

            const ctx = document.getElementById('chartTendencias');
            chartTendencias = new Chart(ctx, {
                type: 'line',
                data: {
                    labels: labels,
                    datasets: [
                        {
                            label: 'Consultas',
                            data: consultas,
                            borderColor: '#1e7e34',
                            backgroundColor: 'rgba(30, 126, 52, 0.1)',
                            tension: 0.4,
                            fill: true
                        },
                        {
                            label: 'Usuarios Únicos',
                            data: usuarios,
                            borderColor: '#0066cc',
                            backgroundColor: 'rgba(0, 102, 204, 0.1)',
                            tension: 0.4,
                            fill: true
                        },
                        {
                            label: 'Satisfacción (x10)',
                            data: satisfaccion.map(s => s * 10),
                            borderColor: '#ffc107',
                            backgroundColor: 'rgba(255, 193, 7, 0.1)',
                            tension: 0.4,
                            fill: false,
                            borderDash: [5, 5]
                        }
                    ]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: true,
                    plugins: {
                        legend: {
                            position: 'bottom'
                        }
                    },
                    scales: {
                        y: {
                            beginAtZero: true
                        }
                    }
                }
            });
        }
    } catch (error) {
        console.error('Error al cargar tendencias:', error);
    }
}


async function cargarDistribucionFuentes() {
    try {
        const response = await fetch('/admin/api/distribucion-fuentes');
        const result = await response.json();

        if (result.status === 'success') {
            const datos = result.data;

            const labels = datos.map(d => d.fuente_categorizada);
            const valores = datos.map(d => d.total_consultas);

            const colores = [
                '#1e7e34', 
                '#0066cc', 
                '#ffc107', 
                '#dc3545', 
                '#6c757d', 
                '#17a2b8', 
                '#6f42c1'  
            ];

            const ctx = document.getElementById('chartFuentes');
            chartFuentes = new Chart(ctx, {
                type: 'doughnut',
                data: {
                    labels: labels,
                    datasets: [{
                        data: valores,
                        backgroundColor: colores,
                        borderWidth: 2,
                        borderColor: '#fff'
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: true,
                    plugins: {
                        legend: {
                            position: 'right'
                        }
                    }
                }
            });
        }
    } catch (error) {
        console.error('Error al cargar distribución de fuentes:', error);
    }
}

async function cargarCategorias() {
    try {
        const response = await fetch('/admin/api/categorias');
        const result = await response.json();

        if (result.status === 'success') {
            const datos = result.data;

            const labels = datos.map(d => d.categoria);
            const valores = datos.map(d => d.total_consultas);

            const ctx = document.getElementById('chartCategorias');
            chartCategorias = new Chart(ctx, {
                type: 'bar',
                data: {
                    labels: labels,
                    datasets: [{
                        label: 'Consultas',
                        data: valores,
                        backgroundColor: '#1e7e34',
                        borderColor: '#155724',
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: true,
                    plugins: {
                        legend: {
                            display: false
                        }
                    },
                    scales: {
                        y: {
                            beginAtZero: true
                        }
                    }
                }
            });
        }
    } catch (error) {
        console.error('Error al cargar categorías:', error);
    }
}

async function cargarSatisfaccionPorHora() {
    try {
        const response = await fetch('/admin/api/satisfaccion-por-hora');
        const result = await response.json();

        if (result.status === 'success') {
            const datos = result.data;

            // Crear array de 24 horas con datos completos
            const horasCompletas = Array.from({length: 24}, (_, i) => {
                const hora = datos.find(d => d.hora === i);
                return {
                    hora: i,
                    satisfaccion: hora ? hora.satisfaccion_promedio : null,
                    consultas: hora ? hora.total_consultas : 0
                };
            });

            const labels = horasCompletas.map(h => h.hora + ':00');
            const satisfaccion = horasCompletas.map(h => h.satisfaccion);

            const ctx = document.getElementById('chartHoras');
            chartHoras = new Chart(ctx, {
                type: 'line',
                data: {
                    labels: labels,
                    datasets: [{
                        label: 'Satisfacción Promedio',
                        data: satisfaccion,
                        borderColor: '#ffc107',
                        backgroundColor: 'rgba(255, 193, 7, 0.1)',
                        tension: 0.4,
                        fill: true,
                        spanGaps: true
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: true,
                    plugins: {
                        legend: {
                            display: false
                        }
                    },
                    scales: {
                        y: {
                            beginAtZero: true,
                            max: 5,
                            ticks: {
                                stepSize: 1
                            }
                        }
                    }
                }
            });
        }
    } catch (error) {
        console.error('Error al cargar satisfacción por hora:', error);
    }
}

async function cargarTopPreguntas() {
    try {
        const response = await fetch('/admin/api/top-preguntas');
        const result = await response.json();

        if (result.status === 'success') {
            const datos = result.data.slice(0, 10); // Solo top 10
            const tbody = document.querySelector('#tableTopPreguntas tbody');

            if (datos.length === 0) {
                tbody.innerHTML = '<tr><td colspan="4" class="loading">No hay datos disponibles</td></tr>';
                return;
            }

            tbody.innerHTML = datos.map(pregunta => `
                <tr>
                    <td>${truncarTexto(pregunta.pregunta, 60)}</td>
                    <td><strong>${pregunta.veces_preguntada}</strong></td>
                    <td>${getBadgeSatisfaccion(pregunta.satisfaccion_promedio)}</td>
                    <td><span style="font-size: 11px; color: #6c757d;">${pregunta.fuente}</span></td>
                </tr>
            `).join('');
        }
    } catch (error) {
        console.error('Error al cargar top preguntas:', error);
    }
}

async function cargarPreguntasMejorar() {
    try {
        const response = await fetch('/admin/api/preguntas-mejorar');
        const result = await response.json();

        if (result.status === 'success') {
            const datos = result.data.slice(0, 10); // Solo top 10
            const tbody = document.querySelector('#tablePreguntasMejorar tbody');

            if (datos.length === 0) {
                tbody.innerHTML = '<tr><td colspan="4" class="loading">¡Excelente! No hay preguntas con baja satisfacción</td></tr>';
                return;
            }

            tbody.innerHTML = datos.map(pregunta => `
                <tr>
                    <td>${truncarTexto(pregunta.pregunta, 60)}</td>
                    <td><strong>${pregunta.veces_preguntada}</strong></td>
                    <td>${getBadgeSatisfaccion(pregunta.satisfaccion_promedio)}</td>
                    <td><span style="font-size: 11px; color: #6c757d;">${pregunta.modelo_usado || 'N/A'}</span></td>
                </tr>
            `).join('');
        }
    } catch (error) {
        console.error('Error al cargar preguntas a mejorar:', error);
    }
}

function truncarTexto(texto, maxLength) {
    if (!texto) return 'N/A';
    return texto.length > maxLength ? texto.substring(0, maxLength) + '...' : texto;
}

function getBadgeSatisfaccion(satisfaccion) {
    if (satisfaccion === null || satisfaccion === undefined) {
        return '<span class="badge-satisfaction badge-medium">N/A</span>';
    }

    const valor = parseFloat(satisfaccion);
    let clase = 'badge-medium';

    if (valor >= 4.0) {
        clase = 'badge-high';
    } else if (valor < 3.0) {
        clase = 'badge-low';
    }

    return `<span class="badge-satisfaction ${clase}">${valor.toFixed(1)} ⭐</span>`;
}

async function logout() {
    if (!confirm('¿Estás seguro de que deseas cerrar sesión?')) {
        return;
    }

    try {
        const response = await fetch('/admin/logout', {
            method: 'POST'
        });

        const data = await response.json();

        if (data.status === 'success') {
            window.location.href = data.redirect;
        }
    } catch (error) {
        console.error('Error al cerrar sesión:', error);
        alert('Error al cerrar sesión');
    }
}
