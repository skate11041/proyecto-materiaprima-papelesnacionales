const express = require('express');
const cors = require('cors');
const db = require('./db');

const app = express();
const PORT = process.env.PORT || 3000;

// Middlewares
app.use(cors());
app.use(express.json());

// Endpoint de prueba
app.get('/api/hora', async (req, res) => {
  try {
    const resultado = await db.query('SELECT NOW() as hora_servidor');
    res.json({
      mensaje: '¡Servidor funcionando!',
      horaServidor: resultado.rows[0].hora_servidor
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Endpoint para buscar una paca por su código QR
app.get('/api/pacas/:codigo', async (req, res) => {
  const { codigo } = req.params;

  try {
    const consulta = `
      SELECT 
        p.id_paca,
        p.codigo_identificacion,
        p.lote_consumo,
        p.peso_kg,
        p.estado,
        p.fecha_registro,
        c.nombre_categoria
      FROM pacas_materia_prima p
      JOIN categorias_material c ON p.id_categoria = c.id_categoria
      WHERE p.codigo_identificacion = $1;
    `;

    const resultado = await db.query(consulta, [codigo]);

    if (resultado.rows.length === 0) {
      return res.status(404).json({ error: 'Paca no encontrada' });
    }

    res.json(resultado.rows[0]);
  } catch (error) {
    console.error('Error al consultar la paca:', error.message);
    res.status(500).json({ error: error.message });
  }
});

// Inicialización del servidor
app.listen(PORT, () => {
  console.log(`🚀 Servidor backend corriendo en http://localhost:${PORT}`);
});