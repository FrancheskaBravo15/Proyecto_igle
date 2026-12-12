// Pruebas unitarias del alcance por capilla (SC-02, DEF-03).
// Ejecutar desde la raíz del repositorio:  node --test tests/unidad/
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { puedeGestionarCapilla } from '../../backend/src/utils/alcanceCapilla.js';

const ROSARIO = 1;
const FATIMA = 2;

test('CP-CAT-20: el coordinador de otra capilla no puede gestionar la solicitud', () => {
    const coordinadorFatima = { rol: 'Coordinador', id_capilla: FATIMA };
    assert.equal(puedeGestionarCapilla(coordinadorFatima, ROSARIO), false);
});

test('el catequista de la misma capilla sí puede gestionar la solicitud', () => {
    const catequistaRosario = { rol: 'Catequista', id_capilla: ROSARIO };
    assert.equal(puedeGestionarCapilla(catequistaRosario, ROSARIO), true);
});

test('el id de capilla se compara como número aunque llegue como texto', () => {
    const catequistaRosario = { rol: 'Catequista', id_capilla: '1' };
    assert.equal(puedeGestionarCapilla(catequistaRosario, 1), true);
});

test('el sacerdote tiene alcance parroquial', () => {
    const sacerdote = { rol: 'Sacerdote', id_capilla: null };
    assert.equal(puedeGestionarCapilla(sacerdote, FATIMA), true);
});

test('un usuario sin capilla asignada no puede gestionar solicitudes de capilla', () => {
    const coordinadorSinCapilla = { rol: 'Coordinador', id_capilla: null };
    assert.equal(puedeGestionarCapilla(coordinadorSinCapilla, ROSARIO), false);
});

test('sin usuario autenticado no hay acceso', () => {
    assert.equal(puedeGestionarCapilla(undefined, ROSARIO), false);
});
