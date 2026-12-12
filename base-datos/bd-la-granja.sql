-- =============================================================================
-- PROYECTO: La Granja - Sistema de gestión de fruta congelada
-- APRENDIZ: Raúl Julián Cáceres Salgado        FICHA: 3389056
-- MOTOR: PostgreSQL (Supabase)                  FECHA: 2026-11-14
-- EVIDENCIAS: GA6-220501096-AA1-EV03, AA2-EV02, AA2-EV03
-- =============================================================================

-- 1. LIMPIEZA (orden inverso a la creación)
DROP TABLE IF EXISTS detalle_venta CASCADE;
DROP TABLE IF EXISTS registro_produccion CASCADE;
DROP TABLE IF EXISTS movimiento_financiero CASCADE;
DROP TABLE IF EXISTS reporte_produccion CASCADE;
DROP TABLE IF EXISTS reporte_ventas CASCADE;
DROP TABLE IF EXISTS reporte_inventario CASCADE;
DROP TABLE IF EXISTS generador_reporte CASCADE;
DROP TABLE IF EXISTS salida_inventario CASCADE;
DROP TABLE IF EXISTS entrada_inventario CASCADE;
DROP TABLE IF EXISTS venta CASCADE;
DROP TABLE IF EXISTS jornada_produccion CASCADE;
DROP TABLE IF EXISTS producto CASCADE;
DROP TABLE IF EXISTS gerente CASCADE;
DROP TABLE IF EXISTS vendedor CASCADE;
DROP TABLE IF EXISTS operario CASCADE;
DROP TABLE IF EXISTS encargado_bodega CASCADE;
DROP TABLE IF EXISTS administrador CASCADE;
DROP TABLE IF EXISTS categoria_financiera CASCADE;
DROP TABLE IF EXISTS cliente CASCADE;
DROP TABLE IF EXISTS categoria_producto CASCADE;
DROP TABLE IF EXISTS usuario CASCADE;

-- 2. TABLAS INDEPENDIENTES (no tienen llaves foráneas)

-- usuario: Usuarios del sistema. Se desactivan (estado) y no se eliminan.
CREATE TABLE usuario (
    id_usuario  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre      VARCHAR(80) NOT NULL,
    correo      VARCHAR(100) NOT NULL UNIQUE CHECK (position('@' in correo) > 1),
    contrasena  VARCHAR(255) NOT NULL,
    rol         VARCHAR(30) NOT NULL CHECK (rol IN ('administrador', 'encargado_bodega', 'operario', 'vendedor', 'gerente')),
    estado      BOOLEAN NOT NULL DEFAULT TRUE
);

-- categoria_producto: Categorías para clasificar los productos.
CREATE TABLE categoria_producto (
    id_categoria_producto  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre                 VARCHAR(80) NOT NULL UNIQUE,
    descripcion            VARCHAR(255)
);

-- cliente: Clientes de la empresa.
CREATE TABLE cliente (
    id_cliente  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre      VARCHAR(100) NOT NULL,
    documento   VARCHAR(20) NOT NULL UNIQUE,
    telefono    VARCHAR(20),
    correo      VARCHAR(100),
    direccion   VARCHAR(200)
);

-- categoria_financiera: Categorías de ingresos y egresos (origen o concepto del dinero).
CREATE TABLE categoria_financiera (
    id_categoria_financiera  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre                   VARCHAR(80) NOT NULL UNIQUE,
    tipo                     VARCHAR(10) NOT NULL CHECK (tipo IN ('ingreso', 'egreso')),
    descripcion              VARCHAR(255)
);

-- 3. TABLAS DEPENDIENTES (tienen llaves foráneas)

-- administrador: Especialización de usuario (rol administrador).
CREATE TABLE administrador (
    id_usuario          INT PRIMARY KEY REFERENCES usuario(id_usuario) ON DELETE RESTRICT,
    permisos_completos  BOOLEAN NOT NULL DEFAULT TRUE
);

-- encargado_bodega: Especialización de usuario (rol encargado de bodega).
CREATE TABLE encargado_bodega (
    id_usuario     INT PRIMARY KEY REFERENCES usuario(id_usuario) ON DELETE RESTRICT,
    zona_asignada  VARCHAR(50)
);

-- operario: Especialización de usuario (rol operario).
CREATE TABLE operario (
    id_usuario        INT PRIMARY KEY REFERENCES usuario(id_usuario) ON DELETE RESTRICT,
    linea_produccion  VARCHAR(50)
);

-- vendedor: Especialización de usuario (rol vendedor).
CREATE TABLE vendedor (
    id_usuario    INT PRIMARY KEY REFERENCES usuario(id_usuario) ON DELETE RESTRICT,
    meta_mensual  NUMERIC(12,2) CHECK (meta_mensual >= 0)
);

-- gerente: Especialización de usuario (rol gerente).
CREATE TABLE gerente (
    id_usuario    INT PRIMARY KEY REFERENCES usuario(id_usuario) ON DELETE RESTRICT,
    departamento  VARCHAR(50)
);

-- producto: Catálogo de productos con su stock.
CREATE TABLE producto (
    id_producto            INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_categoria_producto  INT NOT NULL REFERENCES categoria_producto(id_categoria_producto) ON DELETE RESTRICT,
    codigo                 VARCHAR(20) NOT NULL UNIQUE,
    nombre                 VARCHAR(100) NOT NULL,
    descripcion            VARCHAR(255),
    unidad_medida          VARCHAR(10) NOT NULL DEFAULT 'kg' CHECK (unidad_medida IN ('kg', 'unidad')),
    stock_actual           NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (stock_actual >= 0),
    stock_minimo           NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (stock_minimo >= 0),
    precio_unitario        NUMERIC(10,2) NOT NULL CHECK (precio_unitario > 0)
);

-- jornada_produccion: Jornada de trabajo de un operario.
CREATE TABLE jornada_produccion (
    id_jornada_produccion  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_usuario             INT NOT NULL REFERENCES operario(id_usuario) ON DELETE RESTRICT,
    fecha                  DATE NOT NULL DEFAULT CURRENT_DATE,
    turno                  VARCHAR(20) NOT NULL,
    CONSTRAINT uq_jornada_operario_fecha_turno UNIQUE (id_usuario, fecha, turno)
);

-- venta: Ventas registradas por los vendedores.
CREATE TABLE venta (
    id_venta            INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_cliente          INT NOT NULL REFERENCES cliente(id_cliente) ON DELETE RESTRICT,
    id_usuario          INT NOT NULL REFERENCES vendedor(id_usuario) ON DELETE RESTRICT,
    fecha               TIMESTAMPTZ NOT NULL DEFAULT now(),
    impuesto            NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (impuesto >= 0),
    total               NUMERIC(12,2) NOT NULL CHECK (total >= 0),
    numero_comprobante  VARCHAR(20) NOT NULL UNIQUE,
    estado              VARCHAR(20) NOT NULL DEFAULT 'registrada' CHECK (estado IN ('registrada', 'anulada'))
);

-- entrada_inventario: Entradas de inventario (manuales o generadas por una producción).
CREATE TABLE entrada_inventario (
    id_entrada_inventario   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_producto             INT NOT NULL REFERENCES producto(id_producto) ON DELETE RESTRICT,
    id_usuario              INT REFERENCES encargado_bodega(id_usuario) ON DELETE RESTRICT,
    id_registro_produccion  INT UNIQUE,
    cantidad                NUMERIC(10,2) NOT NULL CHECK (cantidad > 0),
    fecha                   TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT ck_entrada_un_origen CHECK ((id_usuario IS NOT NULL AND id_registro_produccion IS NULL) OR (id_usuario IS NULL AND id_registro_produccion IS NOT NULL))
);

-- salida_inventario: Salidas de inventario (por venta o por movimiento de bodega).
CREATE TABLE salida_inventario (
    id_salida_inventario  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_producto           INT NOT NULL REFERENCES producto(id_producto) ON DELETE RESTRICT,
    id_usuario            INT REFERENCES encargado_bodega(id_usuario) ON DELETE RESTRICT,
    id_detalle_venta      INT UNIQUE,
    cantidad              NUMERIC(10,2) NOT NULL CHECK (cantidad > 0),
    fecha                 TIMESTAMPTZ NOT NULL DEFAULT now(),
    motivo                VARCHAR(150),
    CONSTRAINT ck_salida_origen CHECK (id_usuario IS NOT NULL OR id_detalle_venta IS NOT NULL)
);

-- generador_reporte: Reporte general que genera un gerente para un período.
CREATE TABLE generador_reporte (
    id_generador_reporte  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_usuario            INT NOT NULL REFERENCES gerente(id_usuario) ON DELETE RESTRICT,
    fecha_generacion      TIMESTAMPTZ NOT NULL DEFAULT now(),
    periodo_inicio        DATE NOT NULL,
    periodo_fin           DATE NOT NULL,
    CONSTRAINT ck_generador_periodo CHECK (periodo_fin >= periodo_inicio)
);

-- reporte_inventario: Detalle de un reporte de inventario.
CREATE TABLE reporte_inventario (
    id_reporte_inventario  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_generador_reporte   INT NOT NULL UNIQUE REFERENCES generador_reporte(id_generador_reporte) ON DELETE RESTRICT,
    resumen_stock          TEXT
);

-- reporte_ventas: Detalle de un reporte de ventas.
CREATE TABLE reporte_ventas (
    id_reporte_ventas     INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_generador_reporte  INT NOT NULL UNIQUE REFERENCES generador_reporte(id_generador_reporte) ON DELETE RESTRICT,
    ingresos_totales      NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (ingresos_totales >= 0)
);

-- reporte_produccion: Detalle de un reporte de producción.
CREATE TABLE reporte_produccion (
    id_reporte_produccion  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_generador_reporte   INT NOT NULL UNIQUE REFERENCES generador_reporte(id_generador_reporte) ON DELETE RESTRICT,
    total_fabricado        NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (total_fabricado >= 0)
);

-- movimiento_financiero: Ingresos y egresos de la empresa.
CREATE TABLE movimiento_financiero (
    id_movimiento_financiero  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_categoria_financiera   INT NOT NULL REFERENCES categoria_financiera(id_categoria_financiera) ON DELETE RESTRICT,
    id_usuario                INT NOT NULL REFERENCES usuario(id_usuario) ON DELETE RESTRICT,
    id_venta                  INT REFERENCES venta(id_venta) ON DELETE RESTRICT,
    monto                     NUMERIC(12,2) NOT NULL CHECK (monto > 0),
    fecha                     DATE NOT NULL DEFAULT CURRENT_DATE,
    descripcion               VARCHAR(255) NOT NULL,
    medio_pago                VARCHAR(10) NOT NULL CHECK (medio_pago IN ('efectivo', 'bancario')),
    referencia                VARCHAR(50)
);

-- 4. TABLAS INTERMEDIAS (relaciones N:M)

-- registro_produccion: Intermedia de la relación N:M jornada_produccion - producto.
CREATE TABLE registro_produccion (
    id_registro_produccion  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_jornada_produccion   INT NOT NULL REFERENCES jornada_produccion(id_jornada_produccion) ON DELETE RESTRICT,
    id_producto             INT NOT NULL REFERENCES producto(id_producto) ON DELETE RESTRICT,
    cantidad_producida      NUMERIC(10,2) NOT NULL CHECK (cantidad_producida > 0),
    observaciones           TEXT
);

-- detalle_venta: Intermedia de la relación N:M venta - producto.
CREATE TABLE detalle_venta (
    id_detalle_venta  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_venta          INT NOT NULL REFERENCES venta(id_venta) ON DELETE RESTRICT,
    id_producto       INT NOT NULL REFERENCES producto(id_producto) ON DELETE RESTRICT,
    cantidad          NUMERIC(10,2) NOT NULL CHECK (cantidad > 0),
    precio_unitario   NUMERIC(10,2) NOT NULL CHECK (precio_unitario > 0),
    subtotal          NUMERIC(12,2) NOT NULL,
    CONSTRAINT uq_detalle_venta_producto UNIQUE (id_venta, id_producto),
    CONSTRAINT ck_detalle_subtotal CHECK (subtotal = ROUND(cantidad * precio_unitario, 2))
);

-- 5. MODIFICACIONES E ÍNDICES

-- Llaves foráneas que apuntan a tablas intermedias (se crean después de ellas)
ALTER TABLE entrada_inventario ADD CONSTRAINT fk_entrada_registro_produccion
    FOREIGN KEY (id_registro_produccion) REFERENCES registro_produccion(id_registro_produccion) ON DELETE RESTRICT;
ALTER TABLE salida_inventario ADD CONSTRAINT fk_salida_detalle_venta
    FOREIGN KEY (id_detalle_venta) REFERENCES detalle_venta(id_detalle_venta) ON DELETE RESTRICT;

-- Índices sobre llaves foráneas y columnas de búsqueda frecuente
CREATE INDEX IF NOT EXISTS idx_producto_categoria ON producto(id_categoria_producto);
CREATE INDEX IF NOT EXISTS idx_producto_nombre ON producto(nombre);
CREATE INDEX IF NOT EXISTS idx_cliente_nombre ON cliente(nombre);
CREATE INDEX IF NOT EXISTS idx_venta_cliente ON venta(id_cliente);
CREATE INDEX IF NOT EXISTS idx_venta_vendedor ON venta(id_usuario);
CREATE INDEX IF NOT EXISTS idx_venta_fecha ON venta(fecha);
CREATE INDEX IF NOT EXISTS idx_detalle_venta_producto ON detalle_venta(id_producto);
CREATE INDEX IF NOT EXISTS idx_entrada_producto ON entrada_inventario(id_producto);
CREATE INDEX IF NOT EXISTS idx_entrada_fecha ON entrada_inventario(fecha);
CREATE INDEX IF NOT EXISTS idx_salida_producto ON salida_inventario(id_producto);
CREATE INDEX IF NOT EXISTS idx_salida_fecha ON salida_inventario(fecha);
CREATE INDEX IF NOT EXISTS idx_jornada_fecha ON jornada_produccion(fecha);
CREATE INDEX IF NOT EXISTS idx_registro_jornada ON registro_produccion(id_jornada_produccion);
CREATE INDEX IF NOT EXISTS idx_registro_producto ON registro_produccion(id_producto);
CREATE INDEX IF NOT EXISTS idx_generador_gerente ON generador_reporte(id_usuario);
CREATE INDEX IF NOT EXISTS idx_movimiento_categoria ON movimiento_financiero(id_categoria_financiera);
CREATE INDEX IF NOT EXISTS idx_movimiento_fecha ON movimiento_financiero(fecha);
CREATE INDEX IF NOT EXISTS idx_movimiento_venta ON movimiento_financiero(id_venta);
