# Ficha técnica del Sistema de Gestión Parroquial – versión 1.1

| Campo | Valor |
|---|---|
| Elemento de configuración | SGP-REQ-01 |
| Versión | 1.1 (reemplaza a la v1.0 del 31-jul-2026, `PROYECTO_HEMI1_IS1_FINAL.pdf`) |
| Solicitud de cambio | SC-07 |
| Responsable | Francheska Bravo (Product Owner) |

Esta versión corrige las inconsistencias de la ficha v1.0 detectadas en la auditoría (DEF-29, DEF-30 y DEF-31) para que el documento describa el producto que realmente existe.

## 1. Arquitectura y tecnologías (corrige DEF-29)

La ficha v1.0 mezclaba Angular 20 y Angular 21 y describía el backend como TypeScript. Los valores correctos, tomados de `frontend/package.json` y `backend/package.json`, son:

| Capa | Tecnología | Versión |
|---|---|---|
| Frontend | Angular con TypeScript | Angular 21.2 · TypeScript 5.9 |
| Backend | Node.js con Express, en **JavaScript** (módulos ES) | Express 5.2 |
| Base de datos | PostgreSQL con funciones PL/pgSQL, triggers y vistas | 18.3 |
| Autenticación | JSON Web Tokens con vigencia de 8 horas | jsonwebtoken 9 |
| Otros | bcryptjs (contraseñas), pdfkit (certificados), nodemailer (correo) | — |

Arquitectura: cliente-servidor de tres capas. La API REST se organiza en rutas, controladores, servicios y repositorios.

