# Registro de cambios

Todos los cambios relevantes del proyecto se documentan en este archivo.
El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y el proyecto usa [versionado semántico](https://semver.org/lang/es/).

## [1.0.0] - 2026-12-11

### Añadido
- Versión inicial del Sistema de Gestión Parroquial: backend (Express y PostgreSQL) y frontend (Angular) con 13 módulos.
- Estructura del repositorio, README.md, .gitignore y plantilla `backend/.env.example`.
- Esquema de la base de datos sin datos personales (`database/esquema/`).
- Plantillas de solicitud de cambio y de pull request.

### Seguridad
- Se retiró `backend/.env` del historial del repositorio y se cambiaron las credenciales expuestas.
