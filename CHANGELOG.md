# Registro de cambios

Todos los cambios relevantes del proyecto se documentan en este archivo.
El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y el proyecto usa [versionado semántico](https://semver.org/lang/es/).

## [1.2.0] - 2026-12-11

### Añadido
- Aviso de acceso denegado ante respuestas 403 (SC-06, #4).
- Pruebas unitarias del alcance por capilla, incluye CP-CAT-20 (SC-02, #3).

### Cambiado
- Ante un token vencido (401) se cierra la sesión y se pide iniciarla otra vez (SC-06, #4).
- README del frontend en español, con el manejo de errores HTTP (SC-06, #4).

### Corregido
- Solo se aprueban o rechazan inscripciones de catequesis Pendientes (DEF-04, SC-02, #3).
- El Catequista y el Coordinador solo gestionan inscripciones de su capilla (DEF-03, SC-02, #3).
- Ficha técnica v1.1: tecnologías (DEF-29), lista de 13 módulos (DEF-30) y retiro del vínculo exclusivo evento/misa (DEF-31) (SC-07, #5).

## [1.1.0] - 2026-12-11

### Corregido
- Solo se aprueban o rechazan donaciones Pendientes; evita ingresos duplicados (DEF-01, SC-05, #2).
- El monto de inscripción de catequesis queda fijo en $5 (DEF-02, SC-05, #2).
- Una caída de PostgreSQL ya no detiene el servidor (DEF-19, SC-05, #2).

## [1.0.0] - 2026-12-11

### Añadido
- Versión inicial del Sistema de Gestión Parroquial: backend (Express y PostgreSQL) y frontend (Angular) con 13 módulos.
- Estructura del repositorio, README.md, .gitignore y plantilla `backend/.env.example`.
- Esquema de la base de datos sin datos personales (`database/esquema/`).
- Plantillas de solicitud de cambio y de pull request.

### Seguridad
- Se retiró `backend/.env` del historial del repositorio y se cambiaron las credenciales expuestas.

[1.2.0]: https://github.com/FrancheskaBravo15/Proyecto_igle/compare/v1.1.0...v1.2.0
[1.1.0]: https://github.com/FrancheskaBravo15/Proyecto_igle/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/FrancheskaBravo15/Proyecto_igle/releases/tag/v1.0.0