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

## 2. Módulos del sistema (corrige DEF-30)

La ficha v1.0 describía 6 módulos en una sección y 10 en otra. El producto tiene **13 módulos**, que corresponden a las rutas de `backend/src/routes/`:

| N.º | Módulo | Roles principales |
|---|---|---|
| 1 | Usuarios y autenticación | Todos; el Sacerdote administra |
| 2 | Horarios de misa (eucaristías) | Público, Sacerdote |
| 3 | Catequesis (inscripciones e inscritos) | Laico, Catequista, Coordinador, Sacerdote |
| 4 | Solicitudes de sacramento | Laico, Catequista, Sacerdote |
| 5 | Finanzas (fondos, donaciones, movimientos, cierre de mes) | Laico, Tesorero, Coordinador, Sacerdote |
| 6 | Eventos | Coordinador, Sacerdote |
| 7 | Certificados | Laico, Catequista, Coordinador, Sacerdote |
| 8 | Intenciones de misa | Laico, Sacerdote |
| 9 | Comunicados | Coordinador, Sacerdote |
| 10 | Actas | Coordinador, Tesorero, Sacerdote |
| 11 | Documentos | Usuarios con sesión iniciada |
| 12 | Reportes y estadísticas | Tesorero, Coordinador, Sacerdote |
| 13 | Bitácora de auditoría y notificaciones | Sacerdote; notificaciones para todos |

## 3. Requisitos modificados (corrige DEF-31)

| Requisito | Cambio en la v1.1 | Motivo |
|---|---|---|
| Vínculo exclusivo de un movimiento financiero con un evento **o** una misa | **Eliminado** | El requisito se retiró del diseño y del código, pero seguía escrito en la ficha v1.0. Un movimiento puede registrarse sin evento ni misa asociados. |
| Alcance por capilla del Catequista, Coordinador y Tesorero | **Aclarado** | Cada rol gestiona solo los registros de su capilla; el Sacerdote tiene alcance parroquial (SC-02). |
| Exportar reportes financieros desde el perfil de Coordinador (RF-FIN-07) | **Pendiente de decisión de la parroquia** | Contradicción DR-03 con la sección 3.2; ver SC-03 (pospuesta). |

## 4. Historial del documento

| Versión | Fecha | Cambio |
|---|---|---|
| 1.0 | 31-jul-2026 | Versión entregada en Ingeniería de Software I |
| 1.1 | dic-2026 | Correcciones DEF-29, DEF-30 y DEF-31 (SC-07) |
