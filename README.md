# Sistema de Gestión Parroquial

Sistema web para la gestión administrativa, pastoral y financiera de la **Parroquia Nuestra Señora de Guadalupe** y sus tres capillas (Virgen del Rosario, Virgen de Fátima y Cristo Liberador).

Proyecto de la asignatura Ingeniería de Software II · Carrera de Tecnologías de la Información · Universidad Técnica de Machala · 6.º semestre "B" · periodo 2026-E2.

## Funcionalidades principales

| Módulo | Qué permite |
|---|---|
| Usuarios y autenticación | Inicio de sesión con JWT, roles y capillas, autorregistro y recuperación de contraseña |
| Horarios de misa | Consulta pública de horarios y gestión de eucaristías |
| Catequesis | Solicitud con comprobante de $5, aprobación e inscritos |
| Solicitudes de sacramento | Bautizo, Primera Comunión, Confirmación y Matrimonio |
| Finanzas | Fondos por capilla, donaciones, movimientos y cierre de mes |
| Otros | Eventos, certificados en PDF, intenciones de misa, comunicados, actas, reportes y bitácora |

## Tecnologías

- **Frontend:** Angular 21 y TypeScript 5.9
- **Backend:** Node.js con Express 5 (JavaScript, módulos ES)
- **Base de datos:** PostgreSQL 18 (funciones PL/pgSQL, triggers y vistas)

## Estructura del repositorio

```
├── backend/            API REST (routes, controllers, services, repositories, database)
│   └── .env.example    Plantilla de variables de entorno (el .env real no se versiona)
├── frontend/           Aplicación Angular
├── database/esquema/   Esquema de la base de datos, sin datos personales
├── tests/              Pruebas unitarias y datos de prueba
├── docs/
│   ├── requisitos/     Ficha técnica del proyecto
│   └── gestion/        Plan de Gestión de Configuración
├── .github/            Plantillas de solicitud de cambio y de pull request
└── CHANGELOG.md        Registro de cambios por versión
```

## Instalación local

1. Crear la base de datos y cargar el esquema:
   ```
   psql -U postgres -c "CREATE DATABASE sys_parroquia"
   psql -U postgres -d sys_parroquia -f database/esquema/SyS_esquema_v2.0.sql
   ```
2. Backend:
   ```
   cd backend
   copy .env.example .env      (en Linux o macOS: cp .env.example .env)
   npm install
   npm start
   ```
   Complete el `.env` con sus propios valores. Nunca lo suba al repositorio.
3. Frontend:
   ```
   cd frontend
   npm install
   npm start
   ```
4. Pruebas unitarias del backend (Node 22 o superior): `node --test "tests/unidad/*.test.mjs"`

## Forma de trabajo con Git

- `main` solo recibe cambios por **pull request revisado** por otro integrante.
- Una rama por solicitud de cambio: `feature/SC-NN-descripcion` o `fix/DEF-NN-descripcion`.
- Mensajes de commit: `tipo(módulo): descripción [SC-NN]`, con tipo `feat`, `fix`, `docs`, `test`, `refactor` o `chore`.
- Las solicitudes de cambio se registran como **Issues** con la plantilla «Solicitud de cambio».
- Versionado semántico: `vMAYOR.MENOR.PARCHE`. Cada versión tiene su etiqueta y su entrada en el `CHANGELOG.md`.

## Equipo

| Integrante | Usuario de GitHub |
|---|---|
| Bravo Hurel Francheska Milenka | @FrancheskaBravo15 |
| Espinoza Medina Jennifer Carolina | @JenniferEspinoza2025 |
| Gómez Jaramillo Jocelyn Mishell | @jocelyngomez28 |
| Loayza Jumbo Roberto Daniel | @Danfries-Mj |

Docente: Ing. Jimmy Rolando Molina Ríos, PhD.
