const db = require('./db'); // El './' significa: "busca en esta misma carpeta"

async function probarConexion() {
  try {
    console.log('⏳ Conectando a PostgreSQL...');
    
    // Le pedimos la hora actual al servidor de la base de datos
    const res = await db.query('SELECT NOW();');
    
    console.log('✅ ¡Conexión exitosa, profe!');
    console.log('🕒 Hora del servidor Postgres:', res.rows[0].now);

  } catch (error) {
    console.error('❌ Ups, hubo un error en el cableado:');
    console.error(error.message);
  } finally {
    // Cerramos el proceso de prueba
    process.exit();
  }
}

probarConexion();