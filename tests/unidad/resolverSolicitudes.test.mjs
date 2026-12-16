// Pruebas unitarias de la refactorización P-07 (Tarea 16).
// Verifican que aprobar/rechazar donaciones e inscripciones conservan exactamente
// el mismo comportamiento (códigos HTTP, mensajes y notificaciones) después de
// extraer la lógica común a resolverDonacion y resolverInscripcion.
// Ejecutar desde la raíz del repositorio:
//   node --test --experimental-test-module-mocks tests/unidad/
import { test, mock, beforeEach } from 'node:test';
import assert from 'node:assert/strict';

const raiz = new URL('../../backend/src/', import.meta.url);
const ruta = (relativa) => new URL(relativa, raiz).href;

// ── Estado simulado de los servicios ──
const estado = { actual: null, resultado: null, error: null, notificaciones: [] };

beforeEach(() => {
    estado.actual = null;
    estado.resultado = null;
    estado.error = null;
    estado.notificaciones = [];
});

const accionSimulada = async() => {
    if (estado.error) throw estado.error;
    return estado.resultado;
};

mock.module(ruta('services/notificaciones.service.js'), {
    namedExports: {
        crearNotificacionService: async(id, titulo, mensaje) => {
            estado.notificaciones.push({ id, titulo, mensaje });
        }
    }
});

mock.module(ruta('services/donaciones.service.js'), {
    namedExports: {
        obtenerDonacionesService: async() => [],
        obtenerDonacionPorIdService: async() => estado.actual,
        crearDonacionService: async() => null,
        aprobarDonacionService: accionSimulada,
        rechazarDonacionService: accionSimulada,
        eliminarDonacionService: async() => null,
        puedeGestionarDonacion: (usuario) => usuario.rol !== 'Laico'
    }
});

mock.module(ruta('services/inscripcionesCatequesis.service.js'), {
    namedExports: {
        obtenerInscripcionesService: async() => [],
        obtenerInscripcionPorIdService: async() => estado.actual,
        crearInscripcionService: async() => null,
        aprobarInscripcionService: accionSimulada,
        rechazarInscripcionService: accionSimulada,
        eliminarInscripcionService: async() => null
    }
});

const donaciones = await import(ruta('controllers/donaciones.controller.js'));
const inscripciones = await import(ruta('controllers/inscripcionesCatequesis.controller.js'));

// ── Utilidades ──
const crearRes = () => {
    const res = { codigo: 200, cuerpo: null };
    res.status = (codigo) => { res.codigo = codigo; return res; };
    res.json = (cuerpo) => { res.cuerpo = cuerpo; return res; };
    return res;
};

const ejecutar = async(controlador, usuario) => {
    const res = crearRes();
    await controlador({ params: { id: '7' }, usuario }, res);
    return res;
};

const sacerdote = { rol: 'Sacerdote', id_usuario: 1, id_capilla: 1 };
const laico = { rol: 'Laico', id_usuario: 9, id_capilla: 1 };
const catequistaOtraCapilla = { rol: 'Catequista', id_usuario: 3, id_capilla: 2 };

// ── Donaciones ──
test('donación: 404 si no existe', async() => {
    const res = await ejecutar(donaciones.aprobarDonacion, sacerdote);
    assert.equal(res.codigo, 404);
    assert.equal(res.cuerpo.mensaje, 'Donación no encontrada');
});

test('donación: 403 si el usuario no puede gestionarla', async() => {
    estado.actual = { estado: 'Pendiente' };
    const res = await ejecutar(donaciones.rechazarDonacion, laico);
    assert.equal(res.codigo, 403);
    assert.equal(res.cuerpo.mensaje, 'No tiene permisos para gestionar esta donación');
});

test('donación: 409 si ya fue resuelta (DEF-01)', async() => {
    estado.actual = { estado: 'Aprobada' };
    const res = await ejecutar(donaciones.aprobarDonacion, sacerdote);
    assert.equal(res.codigo, 409);
    assert.equal(res.cuerpo.mensaje, 'La donación ya fue resuelta (estado: Aprobada)');
});

test('donación: aprobar responde 200 y notifica al donante', async() => {
    estado.actual = { estado: 'Pendiente' };
    estado.resultado = { id_usuario: 9, monto: '12.5' };
    const res = await ejecutar(donaciones.aprobarDonacion, sacerdote);
    assert.equal(res.codigo, 200);
    assert.equal(res.cuerpo.mensaje, 'Donación aprobada correctamente');
    assert.deepEqual(estado.notificaciones, [{
        id: 9,
        titulo: 'Donación aprobada',
        mensaje: 'Tu donación de $12.50 fue aprobada. ¡Gracias por tu aporte!'
    }]);
});

test('donación: rechazar responde 200 y notifica al donante', async() => {
    estado.actual = { estado: 'Pendiente' };
    estado.resultado = { id_usuario: 9, monto: 5 };
    const res = await ejecutar(donaciones.rechazarDonacion, sacerdote);
    assert.equal(res.codigo, 200);
    assert.equal(res.cuerpo.mensaje, 'Donación rechazada correctamente');
    assert.equal(estado.notificaciones[0].titulo, 'Donación rechazada');
    assert.equal(
        estado.notificaciones[0].mensaje,
        'Tu donación de $5.00 fue rechazada. Si crees que es un error, acércate a la parroquia.'
    );
});

test('donación: 500 con el mensaje de la acción si el servicio falla', async() => {
    estado.actual = { estado: 'Pendiente' };
    estado.error = new Error('fallo de base de datos');
    const res = await ejecutar(donaciones.rechazarDonacion, sacerdote);
    assert.equal(res.codigo, 500);
    assert.equal(res.cuerpo.mensaje, 'Error al rechazar donación');
    assert.equal(res.cuerpo.error, 'fallo de base de datos');
});

// ── Inscripciones de catequesis ──
test('inscripción: 404 si no existe', async() => {
    const res = await ejecutar(inscripciones.rechazarInscripcion, sacerdote);
    assert.equal(res.codigo, 404);
    assert.equal(res.cuerpo.mensaje, 'Solicitud de inscripción no encontrada');
});

test('inscripción: 403 si es de otra capilla (DEF-03)', async() => {
    estado.actual = { estado: 'Pendiente', id_capilla: 1 };
    const res = await ejecutar(inscripciones.aprobarInscripcion, catequistaOtraCapilla);
    assert.equal(res.codigo, 403);
    assert.equal(res.cuerpo.mensaje, 'Solo puede gestionar solicitudes de su propia capilla');
});

test('inscripción: 409 si ya fue resuelta (DEF-04)', async() => {
    estado.actual = { estado: 'Rechazada', id_capilla: 1 };
    const res = await ejecutar(inscripciones.aprobarInscripcion, sacerdote);
    assert.equal(res.codigo, 409);
    assert.equal(res.cuerpo.mensaje, 'La solicitud ya fue resuelta (estado: Rechazada)');
});

test('inscripción: 404 si el servicio no devuelve la inscripción', async() => {
    estado.actual = { estado: 'Pendiente', id_capilla: 1 };
    estado.resultado = null;
    const res = await ejecutar(inscripciones.aprobarInscripcion, sacerdote);
    assert.equal(res.codigo, 404);
    assert.equal(estado.notificaciones.length, 0);
});

test('inscripción: aprobar responde 200 y notifica al laico', async() => {
    estado.actual = { estado: 'Pendiente', id_capilla: 1 };
    estado.resultado = { id_laico: 9, nivel: 'Confirmación' };
    const res = await ejecutar(inscripciones.aprobarInscripcion, sacerdote);
    assert.equal(res.codigo, 200);
    assert.equal(res.cuerpo.mensaje, 'Solicitud de inscripción aprobada correctamente');
    assert.deepEqual(estado.notificaciones, [{
        id: 9,
        titulo: 'Inscripción de catequesis aprobada',
        mensaje: 'Tu inscripción a Confirmación fue aprobada por el catequista.'
    }]);
});

test('inscripción: rechazar responde 200 y notifica al laico', async() => {
    estado.actual = { estado: 'Pendiente', id_capilla: 1 };
    estado.resultado = { id_laico: 9, nivel: 'Primera Comunión' };
    const res = await ejecutar(inscripciones.rechazarInscripcion, sacerdote);
    assert.equal(res.codigo, 200);
    assert.equal(res.cuerpo.mensaje, 'Solicitud de inscripción rechazada correctamente');
    assert.equal(estado.notificaciones[0].titulo, 'Inscripción de catequesis rechazada');
    assert.equal(
        estado.notificaciones[0].mensaje,
        'Tu inscripción a Primera Comunión fue rechazada por el catequista.'
    );
});

test('inscripción: 500 con el mensaje de la acción si el servicio falla', async() => {
    estado.actual = { estado: 'Pendiente', id_capilla: 1 };
    estado.error = new Error('fallo de base de datos');
    const res = await ejecutar(inscripciones.aprobarInscripcion, sacerdote);
    assert.equal(res.codigo, 500);
    assert.equal(res.cuerpo.mensaje, 'Error al aprobar solicitud de inscripción');
});
