# Estándares de codificación - La Granja (Fruta Congelada)

Autor: Raul Julian Caceres Salgado - Ficha 3389056 - SENA ADSO

## Introducción

Un proyecto de software necesita reglas comunes para desarrollarse de forma ordenada. Si cada persona nombrara las ramas, los commits y los archivos a su manera, el repositorio se volvería desordenado: no se sabría qué contiene cada elemento ni a qué hace referencia. Estos estándares establecen un acuerdo único para que cualquier integrante pueda entender el repositorio sin preguntar.

## 1. Ramas

- `main` es la rama estable.
- Las ramas de trabajo se nombran `tipo/nombre-corto`, por ejemplo `feature/base-de-datos` o `docs/plan-de-trabajo`.
- Siempre en minúsculas, sin tildes ni espacios, separando palabras con guiones.

## 2. Commits

Se usa la convención Conventional Commits: `tipo: descripción corta en español, en minúscula`.

| Tipo | Uso |
|---|---|
| `feat` | Algo nuevo en el proyecto |
| `fix` | Corrección de un error |
| `docs` | Documentación |
| `style` | Formato, sin cambiar el funcionamiento |
| `refactor` | Reorganizar sin cambiar el comportamiento |
| `test` | Pruebas |
| `chore` | Configuración y tareas de mantenimiento |

Ejemplos: `feat: agrega script de base de datos` y `docs: completa el README`.
Mal ejemplo: `cambios`.

## 3. Archivos y carpetas

Minúsculas, separadas por guiones, sin tildes ni espacios, y sin palabras como "final" o "copia". Ejemplo: `base-datos/bd-la-granja.sql`.

## 4. Exclusiones

El archivo `.gitignore` evita subir credenciales (`.env`), dependencias (`node_modules/`) y archivos temporales. Nunca se suben claves ni contraseñas.

## 5. Documentación

El `README.md` es obligatorio e incluye: descripción del proyecto, instalación, uso y autor.

## 6. Formato

El archivo `.editorconfig` declara la codificación UTF-8, la indentación con 2 espacios y la línea final vacía, para que todos los editores respeten el mismo formato.
