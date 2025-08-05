-- Primero eliminamos las tablas con dependencias (las que tienen claves foráneas)
DROP TABLE IF EXISTS fact_venta_combos CASCADE;
DROP TABLE IF EXISTS fact_factura_combo CASCADE;
DROP TABLE IF EXISTS fact_factura_producto CASCADE;
DROP TABLE IF EXISTS dim_combo_producto CASCADE;
DROP TABLE IF EXISTS fact_factura CASCADE;
-- Luego eliminamos las tablas independientes
DROP TABLE IF EXISTS dim_combo CASCADE;
DROP TABLE IF EXISTS dim_producto CASCADE;
DROP TABLE IF EXISTS dim_cliente CASCADE;
DROP TABLE IF EXISTS dim_sucursal CASCADE;
DROP TABLE IF EXISTS dim_fecha CASCADE;
DROP TABLE IF EXISTS dim_segmento_de_edad CASCADE;
DROP TABLE IF EXISTS fact_retencion_cliente CASCADE;
-- Tabla Producto (ahora dim_producto)
CREATE TABLE dim_producto (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    precio DECIMAL(10, 2) NOT NULL
);

-- Tabla Combo (ahora dim_combo)
CREATE TABLE dim_combo (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL
);

-- Tabla Combo_producto (ahora dim_combo_producto)
CREATE TABLE dim_combo_producto (
    id SERIAL PRIMARY KEY,
    id_producto INT NULL,
    id_combo INT NULL,
    FOREIGN KEY (id_producto) REFERENCES dim_producto(id) ON DELETE SET NULL,
    FOREIGN KEY (id_combo) REFERENCES dim_combo(id) ON DELETE SET NULL,
    UNIQUE (id_producto, id_combo)
);

-- Tabla Cliente (mantiene dim_cliente)
CREATE TABLE dim_cliente (
    id SERIAL PRIMARY KEY,
    email VARCHAR(100) UNIQUE NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    sexo CHAR(1) CHECK (sexo IN ('M', 'F', 'O')), -- M: Masculino, F: Femenino, O: Otro
    fecha_nacimiento DATE NOT NULL
);

-- Tabla Factura (ahora fact_factura)
CREATE TABLE fact_factura (
    id SERIAL PRIMARY KEY,
    fecha TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    monto_total DECIMAL(12, 2) NOT NULL
);

-- Tabla Factura_producto (ahora fact_factura_producto)
CREATE TABLE fact_factura_producto (
    id SERIAL PRIMARY KEY,
    id_factura INT NULL,
    id_producto INT NULL,
    precio DECIMAL(10, 2) NOT NULL,
    descuento DECIMAL(10, 2) DEFAULT 0,
    cantidad INT NOT NULL DEFAULT 1,
    FOREIGN KEY (id_factura) REFERENCES fact_factura(id) ON DELETE SET NULL,
    FOREIGN KEY (id_producto) REFERENCES dim_producto(id) ON DELETE SET NULL
);

-- Tabla Factura_combo (ahora fact_factura_combo)
CREATE TABLE fact_factura_combo (
    id SERIAL PRIMARY KEY,
    id_factura INT NULL,
    id_combo INT NULL,
    precio DECIMAL(10, 2) NOT NULL,
    descuento DECIMAL(10, 2) DEFAULT 0,
    cantidad INT NOT NULL DEFAULT 1,
    FOREIGN KEY (id_factura) REFERENCES fact_factura(id) ON DELETE SET NULL,
    FOREIGN KEY (id_combo) REFERENCES dim_combo(id) ON DELETE SET NULL
);

-- Tabla Sucursal (ahora dim_sucursal)
CREATE TABLE dim_sucursal (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    direccion VARCHAR(200) NOT NULL
);

-- Tabla dim_fecha (mantiene su nombre)
CREATE TABLE dim_fecha (
    id SERIAL PRIMARY KEY,
    dia VARCHAR(10),
    mes VARCHAR(10),
    ano VARCHAR(10)
);

-- Tabla dim_segmento_de_edad (mantiene su nombre)
CREATE TABLE dim_segmento_de_edad (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(32)
);

-- Tabla de hechos: fact_venta_combos (antes Venta_Combos)
CREATE TABLE fact_venta_combos (
    id SERIAL PRIMARY KEY,
    id_dimension_fecha INT NULL,
    id_dimension_producto INT NULL,
    id_dimension_sucursal INT NULL,
    id_cliente INT NULL,
    id_segmento_de_edad INT NULL,

    cantidad_vendido INT NOT NULL,
    monto_total_vendido DECIMAL(12, 2) NOT NULL,
    monto_descuento DECIMAL(12, 2) DEFAULT 0,
    min_promedio_venta_producto DECIMAL(12, 2),
    FOREIGN KEY (id_dimension_producto) REFERENCES dim_producto(id) ON DELETE SET NULL,
    FOREIGN KEY (id_dimension_sucursal) REFERENCES dim_sucursal(id) ON DELETE SET NULL,
    FOREIGN KEY (id_dimension_fecha) REFERENCES dim_fecha(id) ON DELETE SET NULL,
    FOREIGN KEY (id_cliente) REFERENCES dim_cliente(id) ON DELETE SET NULL,
    FOREIGN KEY (id_segmento_de_edad) REFERENCES dim_segmento_de_edad(id) ON DELETE SET NULL
);

-- Tabla fact_retencion_cliente (mantiene su nombre)
CREATE TABLE fact_retencion_cliente (
    id SERIAL PRIMARY KEY,
    id_cliente INT NULL,
    id_fecha INT NULL,
    FOREIGN KEY (id_cliente) REFERENCES dim_cliente(id) ON DELETE SET NULL,
    FOREIGN KEY (id_fecha) REFERENCES dim_fecha(id) ON DELETE SET NULL
);
