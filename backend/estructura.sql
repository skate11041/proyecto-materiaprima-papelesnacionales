-- =============================================================================
-- 1. MÓDULO DE USUARIOS Y ROLES
-- =============================================================================

CREATE TABLE roles (
    id_rol SERIAL PRIMARY KEY,
    nombre_rol VARCHAR(50) UNIQUE NOT NULL -- 'Administrador', 'Operario Montacargas', 'Operario Molino'
);

CREATE TABLE usuarios (
    id_usuario SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,          -- Ej: 'FABER H.'
    correo VARCHAR(100) UNIQUE NOT NULL,
    contrasena VARCHAR(255) NOT NULL,
    id_rol INT REFERENCES roles(id_rol)
);

-- =============================================================================
-- 2. MÓDULO DE PARAMETRIZACIÓN DE MATERIALES
-- =============================================================================

CREATE TABLE categorias_material (
    id_categoria SERIAL PRIMARY KEY,
    nombre_categoria VARCHAR(100) UNIQUE NOT NULL -- 'Lote Cons', 'Lote Libre', 'Broke', 'Cores', 'Cemento'
);

-- =============================================================================
-- 3. MÓDULO DE INGRESO / RECEPCIÓN (La entrada a bodega)
-- =============================================================================

CREATE TABLE ingresos_materia_prima (
    id_ingreso SERIAL PRIMARY KEY,
    numero_remision VARCHAR(50) NOT NULL,    -- Factura o remisión del proveedor/camión
    fecha_ingreso TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Cuándo llegó a la planta
    id_usuario_recibe INT REFERENCES usuarios(id_usuario), -- Quién registró la entrada en el sistema
    observaciones TEXT                       -- Ej: 'Ingreso de 20 pacas estandar'
);

-- =============================================================================
-- 4. MÓDULO DE PACAS INDIVIDUALES (Aquí se genera la identificación para el QR)
-- =============================================================================

CREATE TABLE pacas_materia_prima (
    id_paca SERIAL PRIMARY KEY,
    id_ingreso INT REFERENCES ingresos_materia_prima(id_ingreso) ON DELETE CASCADE, -- Vinculada a su orden de ingreso
    numero_paca INT NOT NULL,              -- El '# Paca' de la planilla (Ej: 109, 110, 107)
    lote_consumo VARCHAR(50) NOT NULL,     -- El 'Lote Cons' de la planilla (Ej: 'L-64', 'L-63')
    id_categoria INT REFERENCES categorias_material(id_categoria),
    peso_kg DECIMAL(10, 2) NOT NULL,       -- El 'Peso' real (Ej: 433, 444, 429)
    
    -- Este texto lo armará el Backend de Node.js automáticamente (Ej: 'QR-L64-P109') para crear el sticker
    codigo_identificacion VARCHAR(255) UNIQUE NOT NULL, 
    
    estado VARCHAR(20) DEFAULT 'Disponible',-- 'Disponible' (en bodega) o 'Consumido' (en producción)
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =============================================================================
-- 5. MÓDULO DE CONSUMO POR TURNO (El espejo digital de tu planilla física de despacho)
-- =============================================================================

CREATE TABLE consumos_turno (
    id_consumo SERIAL PRIMARY KEY,
    fecha_turno DATE NOT NULL,               -- 'FECHA TURNO' (Ej: 2026-05-27)
    hora_inicio_turno TIME NOT NULL,         -- 'Hora Ini Turno' (Ej: 22:00)
    hora_fin_turno TIME NOT NULL,            -- 'Hora Fin Turno' (Ej: 06:00)
    id_operario_montacargas INT REFERENCES usuarios(id_usuario), -- El montacarguista que escanea y despacha
    operario_molino_recibe VARCHAR(100) NOT NULL,                -- Nombre del operario de planta que recibe el material
    id_paca INT REFERENCES pacas_materia_prima(id_paca),         -- La paca exacta que se escaneó con el QR
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);