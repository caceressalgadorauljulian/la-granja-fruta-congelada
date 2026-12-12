# La Granja - Fruta Congelada

Sistema de gestión de inventario para La Granja, empresa dedicada a la venta de fruta congelada.

## Descripción

La Granja vende fruta congelada y necesita llevar de forma organizada su producto: lo que ingresa, lo que se vende y lo que egresa, junto con las finanzas del negocio. El sistema permite a los empleados registrar todos los movimientos de la empresa de manera rápida y sencilla, manteniendo el stock actualizado según las ventas, los ingresos y las salidas de producto.

## Usuarios y roles

| Rol | Funciones principales |
|---|---|
| Administrador | Gestionar usuarios y generar reportes |
| Encargado de bodega | Registrar entradas y salidas de inventario |
| Vendedor | Registrar ventas y clientes |
| Gerente | Consultar reportes |
| Operario | Registrar la producción |

## Módulos del modelo

- **Inventario:** productos, categorías, entradas y salidas, con verificación de stock mínimo.
- **Ventas:** clientes, ventas con su detalle y comprobante.
- **Producción:** jornadas de producción y cantidad producida.
- **Reportes:** de inventario, de producción y de ventas, con exportación a PDF.

El diseño completo está en el diagrama de clases (`docs/diagrama-de-clases.pdf`).

## Estado del proyecto

En desarrollo. Actualmente el repositorio contiene la documentación de análisis y diseño, el script de la base de datos y un prototipo de interfaz (maqueta HTML con seis pantallas: inicio de sesión, registro de cliente con y sin errores, inventario, registro de venta y reportes). El sistema funcional completo aún no está construido.

## Estructura del repositorio

- `docs/`: estándares de codificación, diagramas y modelo de datos.
- `base-datos/`: script SQL de la base de datos.
- `interfaz/`: pantallas del prototipo y maqueta HTML.

## Instalación

No requiere instalar dependencias.

1. Clonar el repositorio: `git clone https://github.com/caceressalgadorauljulian/la-granja-fruta-congelada.git`
2. Entrar a la carpeta: `cd la-granja-fruta-congelada`
3. Base de datos: ejecutar `base-datos/bd-la-granja.sql` en un gestor PostgreSQL (por ejemplo, el editor SQL de Supabase).
   **Advertencia:** el script elimina (`DROP TABLE`) las tablas existentes antes de crearlas. No lo ejecutes en una base de datos con datos que quieras conservar.

## Uso

Abrir `interfaz/la-granja-maqueta/index.html` en el navegador y navegar entre las pantallas del prototipo. Las capturas de cada pantalla están en `interfaz/pantallas/`.

## Estándares

Las reglas de ramas, commits, archivos y formato están en `docs/estandares-codificacion.md`.

## Autor

Raul Julian Caceres Salgado - Aprendiz SENA, Análisis y Desarrollo de Software, ficha 3389056.
