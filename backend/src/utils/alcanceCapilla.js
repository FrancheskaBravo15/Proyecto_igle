/**
 * Alcance por capilla (SC-02, DEF-03).
 *
 * Un Catequista o un Coordinador solo puede gestionar registros de su propia capilla.
 * El Sacerdote tiene alcance parroquial y puede gestionar cualquier capilla.
 */
export const ROLES_CON_ALCANCE_PARROQUIAL = ['Sacerdote'];

export const puedeGestionarCapilla = (usuario, idCapillaRegistro) => {
    if (!usuario) {
        return false;
    }

    if (ROLES_CON_ALCANCE_PARROQUIAL.includes(usuario.rol)) {
        return true;
    }

    if (usuario.id_capilla === null || usuario.id_capilla === undefined) {
        return false;
    }

    return Number(usuario.id_capilla) === Number(idCapillaRegistro);
};
