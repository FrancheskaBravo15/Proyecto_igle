# Frontend – Sistema de Gestión Parroquial

Aplicación Angular 21 del Sistema de Gestión Parroquial. Consume la API REST del backend (`backend/`).

## Ejecutar en desarrollo

```
npm install
npm start
```

La aplicación queda en `http://localhost:4200/`. La URL de la API se configura en `src/app/core/config/api.config.ts`.

## Estructura principal

| Carpeta | Contenido |
|---|---|
| `src/app/pages/` | Vistas por rol (laico, catequista, coordinador, tesorero, sacerdote) |
| `src/app/components/` | Componentes compartidos: barra de navegación, modales, pie de página, aviso |
| `src/app/services/` | Servicios que llaman a la API |
| `src/app/core/guards/` | Guards de autenticación y de rol |
| `src/app/core/interceptors/` | Interceptor HTTP |

## Manejo de errores HTTP (SC-06)

El interceptor `core/interceptors/auth.interceptor.ts` agrega el token JWT a cada petición hacia la API y reacciona a dos respuestas del backend:

| Respuesta | Qué significa | Qué hace la aplicación |
|---|---|---|
| **401** | El token venció (dura 8 horas) o no es válido | Cierra la sesión, vuelve al inicio y abre el modal de inicio de sesión |
| **403** | El usuario no tiene permiso para esa acción, por ejemplo sobre otra capilla | Muestra un aviso con el mensaje del backend durante 5 segundos (`AvisoService` y componente `app-aviso`) |

El error se vuelve a emitir con `throwError`, así que cada pantalla puede seguir mostrando su propio mensaje si lo necesita.

### Cómo verificarlo

1. **401:** iniciar sesión, borrar o alterar el token en el almacenamiento del navegador y recargar una vista que pida datos. Debe abrirse el modal de inicio de sesión.
2. **403:** iniciar sesión como Coordinador de una capilla e intentar aprobar una inscripción de otra capilla. Debe aparecer el aviso «Solo puede gestionar solicitudes de su propia capilla».

## Pruebas

```
npm test
```
