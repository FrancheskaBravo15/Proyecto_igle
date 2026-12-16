import {
    obtenerInscripcionesService,
    obtenerInscripcionPorIdService,
    crearInscripcionService,
    aprobarInscripcionService,
    rechazarInscripcionService,
    eliminarInscripcionService
} from '../services/inscripcionesCatequesis.service.js';
import { crearNotificacionService } from '../services/notificaciones.service.js';
import { puedeGestionarCapilla } from '../utils/alcanceCapilla.js';

export const listarInscripciones = async(req, res) => {
    try {
        const { id_capilla, nivel, estado } = req.query;

        const filtros = { id_capilla, nivel, estado };

        if (req.usuario.rol === 'Laico') {
            filtros.id_laico = req.usuario.id_usuario;
        } else if (['Catequista', 'Coordinador'].includes(req.usuario.rol)) {
            filtros.id_capilla = req.usuario.id_capilla;
        }

        const inscripciones = await obtenerInscripcionesService(filtros);

        res.json({
            mensaje: 'Listado de solicitudes de inscripción a catequesis',
            total: inscripciones.length,
            inscripciones
        });
    } catch (error) {
        res.status(500).json({
            mensaje: 'Error al listar solicitudes de inscripción',
            error: error.message
        });
    }
};

export const buscarInscripcionPorId = async(req, res) => {
    try {
        const id = Number(req.params.id);

        const inscripcion = await obtenerInscripcionPorIdService(id);

        if (!inscripcion) {
            return res.status(404).json({
                mensaje: 'Solicitud de inscripción no encontrada'
            });
        }

        res.json({
            mensaje: 'Solicitud de inscripción encontrada',
            inscripcion
        });
    } catch (error) {
        res.status(500).json({
            mensaje: 'Error al buscar solicitud de inscripción',
            error: error.message
        });
    }
};

export const registrarInscripcion = async(req, res) => {
    try {
        const { nivel, id_capilla, monto, id_documento, id_laico } = req.body;

        if (!nivel || !id_capilla) {
            return res.status(400).json({
                mensaje: 'Los campos nivel e id_capilla son obligatorios'
            });
        }

        if (!id_documento) {
            return res.status(400).json({
                mensaje: 'La foto del comprobante es obligatoria'
            });
        }

        // Un Laico solo puede registrar su propia solicitud; un Catequista/Coordinador/
        // Sacerdote la registra a nombre de la persona que inscribe (id_laico en el body).
        const idLaico = req.usuario.rol === 'Laico' ? req.usuario.id_usuario : id_laico;

        if (!idLaico) {
            return res.status(400).json({
                mensaje: 'El campo id_laico es obligatorio cuando la solicitud la registra personal de la parroquia'
            });
        }

        const inscripcion = await crearInscripcionService({
            id_laico: idLaico, nivel, id_capilla, monto, id_documento
        });

        res.status(201).json({
            mensaje: 'Solicitud de inscripción enviada correctamente, queda pendiente de validación',
            inscripcion
        });
    } catch (error) {
        res.status(400).json({
            mensaje: error.message,
            error: error.message
        });
    }
};

/**
 * P-07 (Tarea 16): lógica común para aprobar o rechazar una solicitud de inscripción.
 * Antes estaba duplicada en aprobarInscripcion y rechazarInscripcion.
 * Conserva las reglas DEF-03 (el Catequista o el Coordinador solo gestiona solicitudes
 * de su capilla) y DEF-04 (solo una solicitud Pendiente puede resolverse).
 */
const resolverInscripcion = async(req, res, accion) => {
    try {
        const id = Number(req.params.id);

        const actual = await obtenerInscripcionPorIdService(id);

        if (!actual) {
            return res.status(404).json({
                mensaje: 'Solicitud de inscripción no encontrada'
            });
        }

        if (!puedeGestionarCapilla(req.usuario, actual.id_capilla)) {
            return res.status(403).json({
                mensaje: 'Solo puede gestionar solicitudes de su propia capilla'
            });
        }

        if (actual.estado !== 'Pendiente') {
            return res.status(409).json({
                mensaje: `La solicitud ya fue resuelta (estado: ${actual.estado})`
            });
        }

        const inscripcion = await accion.servicio(id, req.usuario.id_usuario);

        if (!inscripcion) {
            return res.status(404).json({
                mensaje: 'Solicitud de inscripción no encontrada'
            });
        }

        await crearNotificacionService(
            inscripcion.id_laico,
            `Inscripción de catequesis ${accion.resultado}`,
            `Tu inscripción a ${inscripcion.nivel} fue ${accion.resultado} por el catequista.`
        );

        res.json({
            mensaje: `Solicitud de inscripción ${accion.resultado} correctamente`,
            inscripcion
        });
    } catch (error) {
        res.status(500).json({
            mensaje: `Error al ${accion.verbo} solicitud de inscripción`,
            error: error.message
        });
    }
};

export const aprobarInscripcion = (req, res) => resolverInscripcion(req, res, {
    servicio: aprobarInscripcionService,
    resultado: 'aprobada',
    verbo: 'aprobar'
});

export const rechazarInscripcion = (req, res) => resolverInscripcion(req, res, {
    servicio: rechazarInscripcionService,
    resultado: 'rechazada',
    verbo: 'rechazar'
});

export const borrarInscripcion = async(req, res) => {
    try {
        const id = Number(req.params.id);

        const inscripcion = await eliminarInscripcionService(id);

        if (!inscripcion) {
            return res.status(404).json({
                mensaje: 'Solicitud de inscripción no encontrada'
            });
        }

        res.json({
            mensaje: 'Solicitud de inscripción eliminada correctamente',
            inscripcion
        });
    } catch (error) {
        res.status(500).json({
            mensaje: 'Error al eliminar solicitud de inscripción',
            error: error.message
        });
    }
};
