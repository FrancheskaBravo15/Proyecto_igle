--
-- PostgreSQL database dump
--

\restrict uGanvvTd90UWxFVzpo8uyrarfFOhOqT4Ca4hDpuUNuq7jUsnYEc6KJBd85bcIO9

-- Dumped from database version 18.3
-- Dumped by pg_dump version 18.3

-- Started on 2026-10-24 23:06:39

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 219 (class 1259 OID 33107)
-- Name: actas; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.actas (
    id_acta integer NOT NULL,
    numero character varying(20),
    titulo character varying(150) NOT NULL,
    tipo character varying(20) DEFAULT 'Capilla'::character varying,
    id_capilla integer,
    lugar character varying(150),
    descripcion text,
    asistentes integer,
    fecha date NOT NULL,
    proxima_reunion date,
    estado character varying(20) DEFAULT 'Borrador'::character varying,
    creado_por integer NOT NULL,
    CONSTRAINT actas_estado_check CHECK (((estado)::text = ANY (ARRAY[('Borrador'::character varying)::text, ('Firmada'::character varying)::text]))),
    CONSTRAINT actas_tipo_check CHECK (((tipo)::text = ANY (ARRAY[('Parroquial'::character varying)::text, ('Capilla'::character varying)::text])))
);


ALTER TABLE public.actas OWNER TO postgres;

--
-- TOC entry 337 (class 1255 OID 33120)
-- Name: fn_actualizar_acta(integer, character varying, character varying, integer, character varying, text, integer, date, date, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_actualizar_acta(p_id integer, p_titulo character varying, p_tipo character varying, p_id_capilla integer, p_lugar character varying, p_descripcion text, p_asistentes integer, p_fecha date, p_proxima_reunion date, p_estado character varying) RETURNS SETOF public.actas
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE actas
    SET titulo = p_titulo,
        tipo = p_tipo,
        id_capilla = p_id_capilla,
        lugar = p_lugar,
        descripcion = p_descripcion,
        asistentes = p_asistentes,
        fecha = p_fecha,
        proxima_reunion = p_proxima_reunion,
        estado = p_estado
    WHERE id_acta = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_actualizar_acta(p_id integer, p_titulo character varying, p_tipo character varying, p_id_capilla integer, p_lugar character varying, p_descripcion text, p_asistentes integer, p_fecha date, p_proxima_reunion date, p_estado character varying) OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 33121)
-- Name: capillas; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.capillas (
    id_capilla integer NOT NULL,
    nombre character varying(100) NOT NULL,
    direccion character varying(200) NOT NULL,
    telefono character varying(20) NOT NULL,
    activa boolean DEFAULT true
);


ALTER TABLE public.capillas OWNER TO postgres;

--
-- TOC entry 324 (class 1255 OID 33129)
-- Name: fn_actualizar_capilla(integer, character varying, character varying, character varying, boolean); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_actualizar_capilla(p_id integer, p_nombre character varying, p_direccion character varying, p_telefono character varying, p_activa boolean) RETURNS SETOF public.capillas
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE capillas
    SET nombre = p_nombre,
        direccion = p_direccion,
        telefono = p_telefono,
        activa = p_activa
    WHERE id_capilla = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_actualizar_capilla(p_id integer, p_nombre character varying, p_direccion character varying, p_telefono character varying, p_activa boolean) OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 33130)
-- Name: comunicados; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.comunicados (
    id_comunicado integer NOT NULL,
    titulo character varying(150) NOT NULL,
    mensaje text NOT NULL,
    id_capilla integer,
    estado character varying(20) DEFAULT 'Borrador'::character varying,
    creado_por integer NOT NULL,
    fecha_creacion timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    fecha_publicacion timestamp without time zone,
    CONSTRAINT comunicados_estado_check CHECK (((estado)::text = ANY (ARRAY[('Borrador'::character varying)::text, ('Enviado'::character varying)::text])))
);


ALTER TABLE public.comunicados OWNER TO postgres;

--
-- TOC entry 308 (class 1255 OID 33142)
-- Name: fn_actualizar_comunicado(integer, character varying, text, integer, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_actualizar_comunicado(p_id integer, p_titulo character varying, p_mensaje text, p_id_capilla integer, p_estado character varying) RETURNS SETOF public.comunicados
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE comunicados
    SET titulo = p_titulo,
        mensaje = p_mensaje,
        id_capilla = p_id_capilla,
        estado = p_estado
    WHERE id_comunicado = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_actualizar_comunicado(p_id integer, p_titulo character varying, p_mensaje text, p_id_capilla integer, p_estado character varying) OWNER TO postgres;

--
-- TOC entry 332 (class 1255 OID 33143)
-- Name: fn_actualizar_contrasena_y_limpiar_codigo(integer, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_actualizar_contrasena_y_limpiar_codigo(p_id_usuario integer, p_contrasena_hash character varying) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE usuarios
    SET contrasena_hash = p_contrasena_hash,
        codigo_recuperacion_hash = NULL,
        codigo_recuperacion_expira = NULL
    WHERE id_usuario = p_id_usuario;
END;
$$;


ALTER FUNCTION public.fn_actualizar_contrasena_y_limpiar_codigo(p_id_usuario integer, p_contrasena_hash character varying) OWNER TO postgres;

--
-- TOC entry 361 (class 1255 OID 33144)
-- Name: fn_actualizar_estado_eventos(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_actualizar_estado_eventos() RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
  UPDATE eventos
  SET estado = 'Realizado'
  WHERE estado = 'Proximo' AND fecha < CURRENT_DATE;
END;
$$;


ALTER FUNCTION public.fn_actualizar_estado_eventos() OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 33145)
-- Name: eucaristias; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.eucaristias (
    id_eucaristia integer NOT NULL,
    id_capilla integer,
    dia_semana character varying(15),
    fecha date NOT NULL,
    hora_inicio time without time zone NOT NULL,
    hora_fin time without time zone,
    id_sacerdote integer,
    estado character varying(20) DEFAULT 'Programada'::character varying,
    id_solicitud integer,
    id_evento integer,
    CONSTRAINT eucaristias_estado_check CHECK (((estado)::text = ANY (ARRAY[('Activa'::character varying)::text, ('Programada'::character varying)::text, ('Cancelada'::character varying)::text, ('Realizada'::character varying)::text])))
);


ALTER TABLE public.eucaristias OWNER TO postgres;

--
-- TOC entry 286 (class 1255 OID 33153)
-- Name: fn_actualizar_eucaristia(integer, integer, character varying, date, time without time zone, time without time zone, integer, character varying, integer, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_actualizar_eucaristia(p_id integer, p_id_capilla integer, p_dia_semana character varying, p_fecha date, p_hora_inicio time without time zone, p_hora_fin time without time zone, p_id_sacerdote integer, p_estado character varying, p_id_solicitud integer, p_id_evento integer) RETURNS SETOF public.eucaristias
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE eucaristias
    SET id_capilla = p_id_capilla,
        dia_semana = p_dia_semana,
        fecha = p_fecha,
        hora_inicio = p_hora_inicio,
        hora_fin = p_hora_fin,
        id_sacerdote = p_id_sacerdote,
        estado = p_estado,
        id_solicitud = p_id_solicitud,
        id_evento = p_id_evento
    WHERE id_eucaristia = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_actualizar_eucaristia(p_id integer, p_id_capilla integer, p_dia_semana character varying, p_fecha date, p_hora_inicio time without time zone, p_hora_fin time without time zone, p_id_sacerdote integer, p_estado character varying, p_id_solicitud integer, p_id_evento integer) OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 33154)
-- Name: eventos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.eventos (
    id_evento integer NOT NULL,
    nombre character varying(150) NOT NULL,
    descripcion text,
    tipo_ambito character varying(20) NOT NULL,
    categoria character varying(20) DEFAULT 'Evento'::character varying,
    id_capilla integer,
    fecha date NOT NULL,
    hora_inicio time without time zone,
    hora_fin time without time zone,
    lugar character varying(150),
    capacidad integer,
    estado character varying(20) DEFAULT 'Proximo'::character varying,
    creado_por integer NOT NULL,
    CONSTRAINT eventos_categoria_check CHECK (((categoria)::text = ANY (ARRAY[('Eucaristia'::character varying)::text, ('Evento'::character varying)::text, ('Reunion'::character varying)::text, ('Catequesis'::character varying)::text, ('Retiro'::character varying)::text, ('Procesion'::character varying)::text, ('Formacion'::character varying)::text, ('Otro'::character varying)::text]))),
    CONSTRAINT eventos_estado_check CHECK (((estado)::text = ANY (ARRAY[('Proximo'::character varying)::text, ('Realizado'::character varying)::text]))),
    CONSTRAINT eventos_tipo_ambito_check CHECK (((tipo_ambito)::text = ANY (ARRAY[('Parroquial'::character varying)::text, ('Capilla'::character varying)::text])))
);


ALTER TABLE public.eventos OWNER TO postgres;

--
-- TOC entry 297 (class 1255 OID 33169)
-- Name: fn_actualizar_evento(integer, character varying, text, character varying, character varying, integer, date, time without time zone, time without time zone, character varying, integer, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_actualizar_evento(p_id integer, p_nombre character varying, p_descripcion text, p_tipo_ambito character varying, p_categoria character varying, p_id_capilla integer, p_fecha date, p_hora_inicio time without time zone, p_hora_fin time without time zone, p_lugar character varying, p_capacidad integer, p_estado character varying) RETURNS SETOF public.eventos
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE eventos
    SET nombre = p_nombre,
        descripcion = p_descripcion,
        tipo_ambito = p_tipo_ambito,
        categoria = p_categoria,
        id_capilla = p_id_capilla,
        fecha = p_fecha,
        hora_inicio = p_hora_inicio,
        hora_fin = p_hora_fin,
        lugar = p_lugar,
        capacidad = p_capacidad,
        estado = p_estado
    WHERE id_evento = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_actualizar_evento(p_id integer, p_nombre character varying, p_descripcion text, p_tipo_ambito character varying, p_categoria character varying, p_id_capilla integer, p_fecha date, p_hora_inicio time without time zone, p_hora_fin time without time zone, p_lugar character varying, p_capacidad integer, p_estado character varying) OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 33170)
-- Name: fondos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.fondos (
    id_fondo integer NOT NULL,
    nombre character varying(100) NOT NULL,
    descripcion character varying(150),
    saldo_actual numeric(12,2) DEFAULT 0,
    id_capilla integer
);


ALTER TABLE public.fondos OWNER TO postgres;

--
-- TOC entry 354 (class 1255 OID 33176)
-- Name: fn_actualizar_fondo(integer, character varying, character varying, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_actualizar_fondo(p_id integer, p_nombre character varying, p_descripcion character varying, p_id_capilla integer) RETURNS SETOF public.fondos
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE fondos
    SET nombre = p_nombre,
        descripcion = p_descripcion,
        id_capilla = p_id_capilla
    WHERE id_fondo = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_actualizar_fondo(p_id integer, p_nombre character varying, p_descripcion character varying, p_id_capilla integer) OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 33177)
-- Name: inscritos_catequesis; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.inscritos_catequesis (
    id_inscrito integer NOT NULL,
    id_inscripcion integer,
    cedula character varying(10) NOT NULL,
    nombres character varying(250) NOT NULL,
    nivel character varying(20) NOT NULL,
    id_capilla integer NOT NULL,
    id_catequista integer,
    fecha_inscripcion date NOT NULL,
    monto numeric(6,2) DEFAULT 5.00,
    comprobante character varying(500),
    estado character varying(20) DEFAULT 'Pendiente'::character varying,
    CONSTRAINT inscritos_catequesis_estado_check CHECK (((estado)::text = ANY (ARRAY[('Pendiente'::character varying)::text, ('Activo'::character varying)::text, ('Finalizado'::character varying)::text]))),
    CONSTRAINT inscritos_catequesis_nivel_check CHECK (((nivel)::text = ANY (ARRAY[('Primera Comunion'::character varying)::text, ('Confirmacion'::character varying)::text])))
);


ALTER TABLE public.inscritos_catequesis OWNER TO postgres;

--
-- TOC entry 305 (class 1255 OID 33192)
-- Name: fn_actualizar_inscrito_catequesis(integer, integer, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_actualizar_inscrito_catequesis(p_id integer, p_id_catequista integer, p_estado character varying) RETURNS SETOF public.inscritos_catequesis
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE inscritos_catequesis
    SET id_catequista = p_id_catequista,
        estado = p_estado
    WHERE id_inscrito = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_actualizar_inscrito_catequesis(p_id integer, p_id_catequista integer, p_estado character varying) OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 33193)
-- Name: movimientos_financieros; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.movimientos_financieros (
    id_movimiento integer NOT NULL,
    tipo character varying(10) NOT NULL,
    categoria character varying(50),
    descripcion character varying(150),
    id_fondo integer NOT NULL,
    monto numeric(10,2) NOT NULL,
    fecha date NOT NULL,
    justificacion text,
    registrado_por integer NOT NULL,
    CONSTRAINT movimientos_financieros_tipo_check CHECK (((tipo)::text = ANY (ARRAY[('Ingreso'::character varying)::text, ('Egreso'::character varying)::text])))
);


ALTER TABLE public.movimientos_financieros OWNER TO postgres;

--
-- TOC entry 340 (class 1255 OID 33205)
-- Name: fn_actualizar_movimiento_financiero(integer, character varying, character varying, character varying, integer, numeric, date, text); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_actualizar_movimiento_financiero(p_id integer, p_tipo character varying, p_categoria character varying, p_descripcion character varying, p_id_fondo integer, p_monto numeric, p_fecha date, p_justificacion text) RETURNS SETOF public.movimientos_financieros
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE movimientos_financieros
    SET tipo = p_tipo,
        categoria = p_categoria,
        descripcion = p_descripcion,
        id_fondo = p_id_fondo,
        monto = p_monto,
        fecha = p_fecha,
        justificacion = p_justificacion
    WHERE id_movimiento = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_actualizar_movimiento_financiero(p_id integer, p_tipo character varying, p_categoria character varying, p_descripcion character varying, p_id_fondo integer, p_monto numeric, p_fecha date, p_justificacion text) OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 33206)
-- Name: documentos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.documentos (
    id_documento integer NOT NULL,
    id_usuario integer NOT NULL,
    tipo character varying(100),
    archivo_nombre character varying(200),
    archivo_url text,
    mime_type character varying(100),
    fecha_subida timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.documentos OWNER TO postgres;

--
-- TOC entry 344 (class 1255 OID 33214)
-- Name: fn_actualizar_nombre_documento(integer, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_actualizar_nombre_documento(p_id integer, p_archivo_nombre character varying) RETURNS SETOF public.documentos
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE documentos
    SET archivo_nombre = p_archivo_nombre
    WHERE id_documento = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_actualizar_nombre_documento(p_id integer, p_archivo_nombre character varying) OWNER TO postgres;

--
-- TOC entry 300 (class 1255 OID 33215)
-- Name: fn_actualizar_perfil_usuario(integer, character varying, character varying, character varying, character varying, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_actualizar_perfil_usuario(p_id integer, p_nombres character varying, p_apellidos character varying, p_telefono character varying, p_correo character varying, p_contrasena_hash character varying) RETURNS TABLE(id_usuario integer, id_persona integer, correo character varying, rol character varying, id_capilla integer, activo boolean, fecha_registro timestamp without time zone)
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE persona
    SET nombres = p_nombres,
        apellidos = p_apellidos,
        telefono = p_telefono
    WHERE persona.id_persona = (SELECT u.id_persona FROM usuarios u WHERE u.id_usuario = p_id);

    RETURN QUERY
    UPDATE usuarios
    SET correo = p_correo,
        contrasena_hash = COALESCE(p_contrasena_hash, contrasena_hash)
    WHERE usuarios.id_usuario = p_id
    RETURNING usuarios.id_usuario, usuarios.id_persona, usuarios.correo, usuarios.rol, usuarios.id_capilla, usuarios.activo, usuarios.fecha_registro;
END;
$$;


ALTER FUNCTION public.fn_actualizar_perfil_usuario(p_id integer, p_nombres character varying, p_apellidos character varying, p_telefono character varying, p_correo character varying, p_contrasena_hash character varying) OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 33216)
-- Name: persona; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.persona (
    id_persona integer NOT NULL,
    cedula character varying(10) NOT NULL,
    nombres character varying(100) NOT NULL,
    apellidos character varying(100) NOT NULL,
    telefono character varying(20)
);


ALTER TABLE public.persona OWNER TO postgres;

--
-- TOC entry 338 (class 1255 OID 33223)
-- Name: fn_actualizar_persona(integer, character varying, character varying, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_actualizar_persona(p_id integer, p_nombres character varying, p_apellidos character varying, p_telefono character varying) RETURNS SETOF public.persona
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE persona
    SET nombres = p_nombres,
        apellidos = p_apellidos,
        telefono = p_telefono
    WHERE id_persona = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_actualizar_persona(p_id integer, p_nombres character varying, p_apellidos character varying, p_telefono character varying) OWNER TO postgres;

--
-- TOC entry 355 (class 1255 OID 33224)
-- Name: fn_actualizar_saldo_fondo(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_actualizar_saldo_fondo() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    UPDATE fondos SET saldo_actual = saldo_actual +
      CASE WHEN NEW.tipo = 'Ingreso' THEN NEW.monto ELSE -NEW.monto END
    WHERE id_fondo = NEW.id_fondo;
    RETURN NEW;

  ELSIF TG_OP = 'UPDATE' THEN
    UPDATE fondos SET saldo_actual = saldo_actual -
      CASE WHEN OLD.tipo = 'Ingreso' THEN OLD.monto ELSE -OLD.monto END
    WHERE id_fondo = OLD.id_fondo;
    UPDATE fondos SET saldo_actual = saldo_actual +
      CASE WHEN NEW.tipo = 'Ingreso' THEN NEW.monto ELSE -NEW.monto END
    WHERE id_fondo = NEW.id_fondo;
    RETURN NEW;

  ELSIF TG_OP = 'DELETE' THEN
    UPDATE fondos SET saldo_actual = saldo_actual -
      CASE WHEN OLD.tipo = 'Ingreso' THEN OLD.monto ELSE -OLD.monto END
    WHERE id_fondo = OLD.id_fondo;
    RETURN OLD;
  END IF;
  RETURN NULL;
END;
$$;


ALTER FUNCTION public.fn_actualizar_saldo_fondo() OWNER TO postgres;

--
-- TOC entry 341 (class 1255 OID 33225)
-- Name: fn_actualizar_usuario(integer, character varying, integer, boolean); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_actualizar_usuario(p_id integer, p_rol character varying, p_id_capilla integer, p_activo boolean) RETURNS TABLE(id_usuario integer, id_persona integer, correo character varying, rol character varying, id_capilla integer, activo boolean, fecha_registro timestamp without time zone)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE usuarios
    SET rol = p_rol,
        id_capilla = p_id_capilla,
        activo = p_activo
    WHERE usuarios.id_usuario = p_id
    RETURNING usuarios.id_usuario, usuarios.id_persona, usuarios.correo, usuarios.rol, usuarios.id_capilla, usuarios.activo, usuarios.fecha_registro;
END;
$$;


ALTER FUNCTION public.fn_actualizar_usuario(p_id integer, p_rol character varying, p_id_capilla integer, p_activo boolean) OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 33226)
-- Name: solicitudes_sacramento; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.solicitudes_sacramento (
    id_solicitud integer NOT NULL,
    id_usuario integer NOT NULL,
    sacramento character varying(20) NOT NULL,
    modalidad character varying(10),
    id_capilla integer,
    id_documento integer,
    fecha_solicitud timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    fecha_asignada date,
    hora_inicio time without time zone,
    hora_fin time without time zone,
    estado character varying(20) DEFAULT 'Pendiente'::character varying,
    CONSTRAINT solicitudes_sacramento_estado_check CHECK (((estado)::text = ANY (ARRAY[('Pendiente'::character varying)::text, ('Atendida'::character varying)::text, ('Rechazada'::character varying)::text]))),
    CONSTRAINT solicitudes_sacramento_modalidad_check CHECK (((modalidad)::text = ANY (ARRAY[('Propia'::character varying)::text, ('Terceros'::character varying)::text]))),
    CONSTRAINT solicitudes_sacramento_sacramento_check CHECK (((sacramento)::text = ANY (ARRAY[('Bautizo'::character varying)::text, ('Primera Comunion'::character varying)::text, ('Confirmacion'::character varying)::text, ('Matrimonio'::character varying)::text])))
);


ALTER TABLE public.solicitudes_sacramento OWNER TO postgres;

--
-- TOC entry 313 (class 1255 OID 33237)
-- Name: fn_aprobar_solicitud_sacramento(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_aprobar_solicitud_sacramento(p_id integer) RETURNS SETOF public.solicitudes_sacramento
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE solicitudes_sacramento
    SET estado = 'Atendida'
    WHERE id_solicitud = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_aprobar_solicitud_sacramento(p_id integer) OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 33238)
-- Name: intenciones_misa; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.intenciones_misa (
    id_intencion integer NOT NULL,
    id_usuario integer NOT NULL,
    nombre_mencionar character varying(150) NOT NULL,
    tipo character varying(30) NOT NULL,
    fecha_deseada date NOT NULL,
    id_eucaristia integer,
    estado character varying(20) DEFAULT 'Pendiente'::character varying,
    CONSTRAINT intenciones_misa_estado_check CHECK (((estado)::text = ANY (ARRAY[('Pendiente'::character varying)::text, ('Asignada'::character varying)::text, ('Rechazada'::character varying)::text]))),
    CONSTRAINT intenciones_misa_tipo_check CHECK (((tipo)::text = ANY (ARRAY[('Por Difunto'::character varying)::text, ('Por matrimonio'::character varying)::text, ('Por nacimiento'::character varying)::text])))
);


ALTER TABLE public.intenciones_misa OWNER TO postgres;

--
-- TOC entry 357 (class 1255 OID 33249)
-- Name: fn_asignar_intencion_misa(integer, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_asignar_intencion_misa(p_id integer, p_id_eucaristia integer) RETURNS SETOF public.intenciones_misa
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE intenciones_misa
    SET id_eucaristia = p_id_eucaristia,
        estado = 'Asignada'
    WHERE id_intencion = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_asignar_intencion_misa(p_id integer, p_id_eucaristia integer) OWNER TO postgres;

--
-- TOC entry 303 (class 1255 OID 33250)
-- Name: fn_asignar_solicitud_sacramento(integer, date, time without time zone, time without time zone, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_asignar_solicitud_sacramento(p_id integer, p_fecha_asignada date, p_hora_inicio time without time zone, p_hora_fin time without time zone, p_id_capilla integer) RETURNS SETOF public.solicitudes_sacramento
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE solicitudes_sacramento
    SET fecha_asignada = p_fecha_asignada,
        hora_inicio = p_hora_inicio,
        hora_fin = p_hora_fin,
        id_capilla = COALESCE(p_id_capilla, id_capilla),
        estado = 'Atendida'
    WHERE id_solicitud = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_asignar_solicitud_sacramento(p_id integer, p_fecha_asignada date, p_hora_inicio time without time zone, p_hora_fin time without time zone, p_id_capilla integer) OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 33251)
-- Name: donaciones; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.donaciones (
    id_donacion integer NOT NULL,
    id_usuario integer NOT NULL,
    id_capilla integer,
    fecha date NOT NULL,
    monto numeric(10,2) NOT NULL,
    estado character varying(20) DEFAULT 'Pendiente'::character varying,
    id_documento integer,
    id_fondo integer,
    CONSTRAINT donaciones_estado_check CHECK (((estado)::text = ANY (ARRAY[('Pendiente'::character varying)::text, ('Aprobado'::character varying)::text, ('Rechazado'::character varying)::text])))
);


ALTER TABLE public.donaciones OWNER TO postgres;

--
-- TOC entry 289 (class 1255 OID 33260)
-- Name: fn_cambiar_estado_donacion(integer, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_cambiar_estado_donacion(p_id integer, p_estado character varying) RETURNS SETOF public.donaciones
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE donaciones
    SET estado = p_estado
    WHERE id_donacion = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_cambiar_estado_donacion(p_id integer, p_estado character varying) OWNER TO postgres;

--
-- TOC entry 232 (class 1259 OID 33261)
-- Name: inscripciones_catequesis; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.inscripciones_catequesis (
    id_inscripcion integer NOT NULL,
    id_laico integer NOT NULL,
    nivel character varying(20) NOT NULL,
    id_capilla integer NOT NULL,
    monto numeric(6,2) DEFAULT 5.00,
    pago_confirmado boolean DEFAULT false,
    fecha_solicitud timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    estado character varying(20) DEFAULT 'Pendiente'::character varying,
    id_revisor integer,
    id_documento integer,
    CONSTRAINT inscripciones_catequesis_estado_check CHECK (((estado)::text = ANY (ARRAY[('Pendiente'::character varying)::text, ('Aprobada'::character varying)::text, ('Rechazada'::character varying)::text]))),
    CONSTRAINT inscripciones_catequesis_nivel_check CHECK (((nivel)::text = ANY (ARRAY[('Primera Comunion'::character varying)::text, ('Confirmacion'::character varying)::text])))
);


ALTER TABLE public.inscripciones_catequesis OWNER TO postgres;

--
-- TOC entry 350 (class 1255 OID 33274)
-- Name: fn_cambiar_estado_inscripcion_catequesis(integer, character varying, integer, boolean); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_cambiar_estado_inscripcion_catequesis(p_id integer, p_estado character varying, p_id_revisor integer, p_pago_confirmado boolean) RETURNS SETOF public.inscripciones_catequesis
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE inscripciones_catequesis
    SET estado = p_estado,
        id_revisor = p_id_revisor,
        pago_confirmado = p_pago_confirmado
    WHERE id_inscripcion = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_cambiar_estado_inscripcion_catequesis(p_id integer, p_estado character varying, p_id_revisor integer, p_pago_confirmado boolean) OWNER TO postgres;

--
-- TOC entry 301 (class 1255 OID 33275)
-- Name: fn_cambiar_estado_usuario(integer, boolean); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_cambiar_estado_usuario(p_id integer, p_activo boolean) RETURNS TABLE(id_usuario integer, id_persona integer, correo character varying, rol character varying, id_capilla integer, activo boolean, fecha_registro timestamp without time zone)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE usuarios
    SET activo = p_activo
    WHERE usuarios.id_usuario = p_id
    RETURNING usuarios.id_usuario, usuarios.id_persona, usuarios.correo, usuarios.rol, usuarios.id_capilla, usuarios.activo, usuarios.fecha_registro;
END;
$$;


ALTER FUNCTION public.fn_cambiar_estado_usuario(p_id integer, p_activo boolean) OWNER TO postgres;

--
-- TOC entry 319 (class 1255 OID 33276)
-- Name: fn_crear_acta(character varying, character varying, integer, character varying, text, integer, date, date, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_acta(p_titulo character varying, p_tipo character varying, p_id_capilla integer, p_lugar character varying, p_descripcion text, p_asistentes integer, p_fecha date, p_proxima_reunion date, p_creado_por integer) RETURNS SETOF public.actas
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    INSERT INTO actas (titulo, tipo, id_capilla, lugar, descripcion, asistentes, fecha, proxima_reunion, creado_por)
    VALUES (p_titulo, p_tipo, p_id_capilla, p_lugar, p_descripcion, p_asistentes, p_fecha, p_proxima_reunion, p_creado_por)
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_crear_acta(p_titulo character varying, p_tipo character varying, p_id_capilla integer, p_lugar character varying, p_descripcion text, p_asistentes integer, p_fecha date, p_proxima_reunion date, p_creado_por integer) OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 33277)
-- Name: beneficiarios_solicitud; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.beneficiarios_solicitud (
    id_beneficiario integer NOT NULL,
    id_solicitud integer NOT NULL,
    rol_beneficiario character varying(20) NOT NULL,
    nombres character varying(100),
    apellidos character varying(100),
    cedula character varying(10),
    id_persona integer,
    telefono character varying(10),
    CONSTRAINT beneficiarios_solicitud_rol_beneficiario_check CHECK (((rol_beneficiario)::text = ANY (ARRAY[('Bautizando'::character varying)::text, ('Tercero'::character varying)::text, ('Conyuge'::character varying)::text])))
);


ALTER TABLE public.beneficiarios_solicitud OWNER TO postgres;

--
-- TOC entry 302 (class 1255 OID 33284)
-- Name: fn_crear_beneficiario_solicitud(integer, character varying, character varying, character varying, character varying, character varying, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_beneficiario_solicitud(p_id_solicitud integer, p_rol_beneficiario character varying, p_nombres character varying, p_apellidos character varying, p_cedula character varying, p_telefono character varying, p_id_persona integer) RETURNS SETOF public.beneficiarios_solicitud
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    INSERT INTO beneficiarios_solicitud (id_solicitud, rol_beneficiario, nombres, apellidos, cedula, telefono, id_persona)
    VALUES (p_id_solicitud, p_rol_beneficiario, p_nombres, p_apellidos, p_cedula, p_telefono, p_id_persona)
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_crear_beneficiario_solicitud(p_id_solicitud integer, p_rol_beneficiario character varying, p_nombres character varying, p_apellidos character varying, p_cedula character varying, p_telefono character varying, p_id_persona integer) OWNER TO postgres;

--
-- TOC entry 339 (class 1255 OID 33285)
-- Name: fn_crear_capilla(character varying, character varying, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_capilla(p_nombre character varying, p_direccion character varying, p_telefono character varying) RETURNS SETOF public.capillas
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    INSERT INTO capillas (nombre, direccion, telefono)
    VALUES (p_nombre, p_direccion, p_telefono)
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_crear_capilla(p_nombre character varying, p_direccion character varying, p_telefono character varying) OWNER TO postgres;

--
-- TOC entry 234 (class 1259 OID 33286)
-- Name: certificados; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.certificados (
    id_certificado integer NOT NULL,
    id_persona integer CONSTRAINT certificados_id_usuario_not_null NOT NULL,
    tipo character varying(30) NOT NULL,
    id_capilla integer,
    estado character varying(20) DEFAULT 'Pendiente'::character varying,
    fecha_solicitud timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    fecha_emision date,
    archivo_url text,
    archivo_nombre character varying(255),
    mime_type character varying(100),
    CONSTRAINT certificados_estado_check CHECK (((estado)::text = ANY (ARRAY[('Pendiente'::character varying)::text, ('Emitido'::character varying)::text, ('Rechazado'::character varying)::text]))),
    CONSTRAINT certificados_tipo_check CHECK (((tipo)::text = ANY (ARRAY[('Bautismo'::character varying)::text, ('Primera Comunion'::character varying)::text, ('Confirmacion'::character varying)::text])))
);


ALTER TABLE public.certificados OWNER TO postgres;

--
-- TOC entry 316 (class 1255 OID 33298)
-- Name: fn_crear_certificado(integer, character varying, integer, character varying, text, character varying, character varying, date); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_certificado(p_id_persona integer, p_tipo character varying, p_id_capilla integer, p_archivo_nombre character varying, p_archivo_url text, p_mime_type character varying, p_estado character varying, p_fecha_emision date) RETURNS SETOF public.certificados
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    INSERT INTO certificados (id_persona, tipo, id_capilla, archivo_nombre, archivo_url, mime_type, estado, fecha_emision)
    VALUES (p_id_persona, p_tipo, p_id_capilla, p_archivo_nombre, p_archivo_url, p_mime_type, p_estado, p_fecha_emision)
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_crear_certificado(p_id_persona integer, p_tipo character varying, p_id_capilla integer, p_archivo_nombre character varying, p_archivo_url text, p_mime_type character varying, p_estado character varying, p_fecha_emision date) OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 33299)
-- Name: cierres_mes; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cierres_mes (
    id_cierre integer NOT NULL,
    mes integer NOT NULL,
    anio integer NOT NULL,
    total_ingresos numeric(12,2),
    total_egresos numeric(12,2),
    estado character varying(20) DEFAULT 'Cerrado'::character varying,
    fecha_generacion timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    generado_por integer NOT NULL,
    id_capilla integer,
    CONSTRAINT cierres_mes_mes_check CHECK (((mes >= 1) AND (mes <= 12)))
);


ALTER TABLE public.cierres_mes OWNER TO postgres;

--
-- TOC entry 306 (class 1255 OID 33309)
-- Name: fn_crear_cierre_mes(integer, integer, numeric, numeric, integer, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_cierre_mes(p_mes integer, p_anio integer, p_total_ingresos numeric, p_total_egresos numeric, p_generado_por integer, p_id_capilla integer) RETURNS SETOF public.cierres_mes
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    INSERT INTO cierres_mes (mes, anio, total_ingresos, total_egresos, generado_por, id_capilla)
    VALUES (p_mes, p_anio, p_total_ingresos, p_total_egresos, p_generado_por, p_id_capilla)
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_crear_cierre_mes(p_mes integer, p_anio integer, p_total_ingresos numeric, p_total_egresos numeric, p_generado_por integer, p_id_capilla integer) OWNER TO postgres;

--
-- TOC entry 345 (class 1255 OID 33310)
-- Name: fn_crear_comunicado(character varying, text, integer, character varying, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_comunicado(p_titulo character varying, p_mensaje text, p_id_capilla integer, p_estado character varying, p_creado_por integer) RETURNS SETOF public.comunicados
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    INSERT INTO comunicados (titulo, mensaje, id_capilla, estado, creado_por)
    VALUES (p_titulo, p_mensaje, p_id_capilla, p_estado, p_creado_por)
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_crear_comunicado(p_titulo character varying, p_mensaje text, p_id_capilla integer, p_estado character varying, p_creado_por integer) OWNER TO postgres;

--
-- TOC entry 368 (class 1255 OID 33311)
-- Name: fn_crear_documento(integer, character varying, character varying, text, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_documento(p_id_usuario integer, p_tipo character varying, p_archivo_nombre character varying, p_archivo_url text, p_mime_type character varying) RETURNS SETOF public.documentos
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    INSERT INTO documentos (id_usuario, tipo, archivo_nombre, archivo_url, mime_type)
    VALUES (p_id_usuario, p_tipo, p_archivo_nombre, p_archivo_url, p_mime_type)
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_crear_documento(p_id_usuario integer, p_tipo character varying, p_archivo_nombre character varying, p_archivo_url text, p_mime_type character varying) OWNER TO postgres;

--
-- TOC entry 363 (class 1255 OID 33312)
-- Name: fn_crear_donacion(integer, integer, date, numeric, integer, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_donacion(p_id_usuario integer, p_id_capilla integer, p_fecha date, p_monto numeric, p_id_documento integer, p_id_fondo integer) RETURNS SETOF public.donaciones
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    INSERT INTO donaciones (id_usuario, id_capilla, fecha, monto, id_documento, id_fondo, estado)
    VALUES (p_id_usuario, p_id_capilla, p_fecha, p_monto, p_id_documento, p_id_fondo, 'Pendiente')
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_crear_donacion(p_id_usuario integer, p_id_capilla integer, p_fecha date, p_monto numeric, p_id_documento integer, p_id_fondo integer) OWNER TO postgres;

--
-- TOC entry 322 (class 1255 OID 33313)
-- Name: fn_crear_eucaristia(integer, character varying, date, time without time zone, time without time zone, integer, character varying, integer, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_eucaristia(p_id_capilla integer, p_dia_semana character varying, p_fecha date, p_hora_inicio time without time zone, p_hora_fin time without time zone, p_id_sacerdote integer, p_estado character varying, p_id_solicitud integer, p_id_evento integer) RETURNS SETOF public.eucaristias
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    INSERT INTO eucaristias (id_capilla, dia_semana, fecha, hora_inicio, hora_fin, id_sacerdote, estado, id_solicitud, id_evento)
    VALUES (p_id_capilla, p_dia_semana, p_fecha, p_hora_inicio, p_hora_fin, p_id_sacerdote, p_estado, p_id_solicitud, p_id_evento)
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_crear_eucaristia(p_id_capilla integer, p_dia_semana character varying, p_fecha date, p_hora_inicio time without time zone, p_hora_fin time without time zone, p_id_sacerdote integer, p_estado character varying, p_id_solicitud integer, p_id_evento integer) OWNER TO postgres;

--
-- TOC entry 318 (class 1255 OID 33314)
-- Name: fn_crear_evento(character varying, text, character varying, character varying, integer, date, time without time zone, time without time zone, character varying, integer, character varying, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_evento(p_nombre character varying, p_descripcion text, p_tipo_ambito character varying, p_categoria character varying, p_id_capilla integer, p_fecha date, p_hora_inicio time without time zone, p_hora_fin time without time zone, p_lugar character varying, p_capacidad integer, p_estado character varying, p_creado_por integer) RETURNS SETOF public.eventos
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    INSERT INTO eventos
        (nombre, descripcion, tipo_ambito, categoria, id_capilla, fecha, hora_inicio, hora_fin, lugar, capacidad, estado, creado_por)
    VALUES (p_nombre, p_descripcion, p_tipo_ambito, p_categoria, p_id_capilla, p_fecha, p_hora_inicio, p_hora_fin, p_lugar, p_capacidad, p_estado, p_creado_por)
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_crear_evento(p_nombre character varying, p_descripcion text, p_tipo_ambito character varying, p_categoria character varying, p_id_capilla integer, p_fecha date, p_hora_inicio time without time zone, p_hora_fin time without time zone, p_lugar character varying, p_capacidad integer, p_estado character varying, p_creado_por integer) OWNER TO postgres;

--
-- TOC entry 310 (class 1255 OID 33315)
-- Name: fn_crear_evento_misa(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_evento_misa() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_dia_semana TEXT;
BEGIN
    IF NEW.estado = 'Atendida'
       AND NEW.sacramento IN ('Bautizo', 'Matrimonio')
       AND NEW.fecha_asignada IS NOT NULL THEN

        v_dia_semana := CASE EXTRACT(DOW FROM NEW.fecha_asignada)
            WHEN 0 THEN 'Domingo'
            WHEN 1 THEN 'Lunes'
            WHEN 2 THEN 'Martes'
            WHEN 3 THEN 'Miercoles'
            WHEN 4 THEN 'Jueves'
            WHEN 5 THEN 'Viernes'
            WHEN 6 THEN 'Sabado'
        END;

        -- Migra una eucaristÃ­a heredada (creada antes de existir id_solicitud, y por lo
        -- tanto sin vÃ­nculo) que coincida con los valores anteriores de la solicitud:
        -- se le asigna el id_solicitud y se actualiza con los nuevos valores.
        UPDATE eucaristias
           SET id_solicitud = NEW.id_solicitud,
               id_capilla = NEW.id_capilla,
               dia_semana = v_dia_semana,
               fecha = NEW.fecha_asignada,
               hora_inicio = NEW.hora_inicio,
               hora_fin = NEW.hora_fin
         WHERE id_eucaristia = (
             SELECT id_eucaristia
               FROM eucaristias
              WHERE id_solicitud IS NULL
                AND id_capilla = OLD.id_capilla
                AND fecha = OLD.fecha_asignada
                AND hora_inicio = OLD.hora_inicio
              LIMIT 1
         );

        -- Crea la eucaristÃ­a al atender la solicitud, o actualiza la vinculada (mismo
        -- id_solicitud) cuando el Sacerdote modifica fecha/hora de una ya Atendida.
        INSERT INTO eucaristias (
            id_capilla, dia_semana, fecha, hora_inicio, hora_fin, id_sacerdote, estado, id_solicitud
        ) VALUES (
            NEW.id_capilla, v_dia_semana, NEW.fecha_asignada, NEW.hora_inicio,
            NEW.hora_fin, NULL, 'Programada', NEW.id_solicitud
        )
        ON CONFLICT (id_solicitud) DO UPDATE SET
            id_capilla = EXCLUDED.id_capilla,
            dia_semana = EXCLUDED.dia_semana,
            fecha = EXCLUDED.fecha,
            hora_inicio = EXCLUDED.hora_inicio,
            hora_fin = EXCLUDED.hora_fin;
    END IF;
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.fn_crear_evento_misa() OWNER TO postgres;

--
-- TOC entry 331 (class 1255 OID 33316)
-- Name: fn_crear_fondo(character varying, character varying, numeric, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_fondo(p_nombre character varying, p_descripcion character varying, p_saldo_actual numeric, p_id_capilla integer) RETURNS SETOF public.fondos
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    INSERT INTO fondos (nombre, descripcion, saldo_actual, id_capilla)
    VALUES (p_nombre, p_descripcion, p_saldo_actual, p_id_capilla)
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_crear_fondo(p_nombre character varying, p_descripcion character varying, p_saldo_actual numeric, p_id_capilla integer) OWNER TO postgres;

--
-- TOC entry 236 (class 1259 OID 33317)
-- Name: historial_inscrito; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.historial_inscrito (
    id_historial integer NOT NULL,
    id_inscrito integer NOT NULL,
    comprobante character varying(50),
    estado_anterior character varying(20),
    estado_nuevo character varying(20),
    nota text,
    fecha_cambio timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.historial_inscrito OWNER TO postgres;

--
-- TOC entry 304 (class 1255 OID 33325)
-- Name: fn_crear_historial_inscrito(integer, character varying, character varying, character varying, text); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_historial_inscrito(p_id_inscrito integer, p_comprobante character varying, p_estado_anterior character varying, p_estado_nuevo character varying, p_nota text) RETURNS SETOF public.historial_inscrito
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    INSERT INTO historial_inscrito (id_inscrito, comprobante, estado_anterior, estado_nuevo, nota)
    VALUES (p_id_inscrito, p_comprobante, p_estado_anterior, p_estado_nuevo, p_nota)
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_crear_historial_inscrito(p_id_inscrito integer, p_comprobante character varying, p_estado_anterior character varying, p_estado_nuevo character varying, p_nota text) OWNER TO postgres;

--
-- TOC entry 294 (class 1255 OID 33326)
-- Name: fn_crear_inscripcion_catequesis(integer, character varying, integer, numeric, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_inscripcion_catequesis(p_id_laico integer, p_nivel character varying, p_id_capilla integer, p_monto numeric, p_id_documento integer) RETURNS SETOF public.inscripciones_catequesis
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    INSERT INTO inscripciones_catequesis (id_laico, nivel, id_capilla, monto, id_documento)
    VALUES (p_id_laico, p_nivel, p_id_capilla, p_monto, p_id_documento)
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_crear_inscripcion_catequesis(p_id_laico integer, p_nivel character varying, p_id_capilla integer, p_monto numeric, p_id_documento integer) OWNER TO postgres;

--
-- TOC entry 356 (class 1255 OID 33327)
-- Name: fn_crear_inscrito_al_aprobar(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_inscrito_al_aprobar() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
    DECLARE
      v_cedula VARCHAR(10);
      v_nombre_completo VARCHAR(250);
      v_comprobante VARCHAR(500);
    BEGIN
      IF NEW.estado = 'Aprobada' AND OLD.estado IS DISTINCT FROM 'Aprobada' THEN
        SELECT p.cedula, p.nombres || ' ' || p.apellidos, d.archivo_nombre
        INTO v_cedula, v_nombre_completo, v_comprobante
        FROM usuarios u
        JOIN persona p ON p.id_persona = u.id_persona
        LEFT JOIN documentos d ON d.id_documento = NEW.id_documento
        WHERE u.id_usuario = NEW.id_laico;

        INSERT INTO inscritos_catequesis
          (id_inscripcion, cedula, nombres, nivel, id_capilla, fecha_inscripcion, monto, comprobante, estado)
        VALUES
          (NEW.id_inscripcion, v_cedula, v_nombre_completo, NEW.nivel, NEW.id_capilla,
           CURRENT_DATE, NEW.monto, v_comprobante, 'Activo');
      END IF;
      RETURN NEW;
    END;
    $$;


ALTER FUNCTION public.fn_crear_inscrito_al_aprobar() OWNER TO postgres;

--
-- TOC entry 293 (class 1255 OID 33328)
-- Name: fn_crear_inscrito_catequesis(integer, character varying, character varying, character varying, integer, integer, date, numeric, character varying, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_inscrito_catequesis(p_id_inscripcion integer, p_cedula character varying, p_nombres character varying, p_nivel character varying, p_id_capilla integer, p_id_catequista integer, p_fecha_inscripcion date, p_monto numeric, p_comprobante character varying, p_estado character varying) RETURNS SETOF public.inscritos_catequesis
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    INSERT INTO inscritos_catequesis
        (id_inscripcion, cedula, nombres, nivel, id_capilla, id_catequista, fecha_inscripcion, monto, comprobante, estado)
    VALUES (p_id_inscripcion, p_cedula, p_nombres, p_nivel, p_id_capilla, p_id_catequista, p_fecha_inscripcion, p_monto, p_comprobante, p_estado)
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_crear_inscrito_catequesis(p_id_inscripcion integer, p_cedula character varying, p_nombres character varying, p_nivel character varying, p_id_capilla integer, p_id_catequista integer, p_fecha_inscripcion date, p_monto numeric, p_comprobante character varying, p_estado character varying) OWNER TO postgres;

--
-- TOC entry 365 (class 1255 OID 33329)
-- Name: fn_crear_intencion_misa(integer, character varying, character varying, date, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_intencion_misa(p_id_usuario integer, p_nombre_mencionar character varying, p_tipo character varying, p_fecha_deseada date, p_id_eucaristia integer) RETURNS SETOF public.intenciones_misa
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    INSERT INTO intenciones_misa (id_usuario, nombre_mencionar, tipo, fecha_deseada, id_eucaristia)
    VALUES (p_id_usuario, p_nombre_mencionar, p_tipo, p_fecha_deseada, p_id_eucaristia)
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_crear_intencion_misa(p_id_usuario integer, p_nombre_mencionar character varying, p_tipo character varying, p_fecha_deseada date, p_id_eucaristia integer) OWNER TO postgres;

--
-- TOC entry 287 (class 1255 OID 33330)
-- Name: fn_crear_movimiento_financiero(character varying, character varying, character varying, integer, numeric, date, text, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_movimiento_financiero(p_tipo character varying, p_categoria character varying, p_descripcion character varying, p_id_fondo integer, p_monto numeric, p_fecha date, p_justificacion text, p_registrado_por integer) RETURNS SETOF public.movimientos_financieros
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    INSERT INTO movimientos_financieros (tipo, categoria, descripcion, id_fondo, monto, fecha, justificacion, registrado_por)
    VALUES (p_tipo, p_categoria, p_descripcion, p_id_fondo, p_monto, p_fecha, p_justificacion, p_registrado_por)
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_crear_movimiento_financiero(p_tipo character varying, p_categoria character varying, p_descripcion character varying, p_id_fondo integer, p_monto numeric, p_fecha date, p_justificacion text, p_registrado_por integer) OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 33331)
-- Name: notificaciones; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notificaciones (
    id_notificacion integer NOT NULL,
    id_usuario integer NOT NULL,
    titulo character varying(255) NOT NULL,
    mensaje text NOT NULL,
    leida boolean DEFAULT false NOT NULL,
    fecha_creacion timestamp without time zone DEFAULT now() NOT NULL
);


ALTER TABLE public.notificaciones OWNER TO postgres;

--
-- TOC entry 290 (class 1255 OID 33344)
-- Name: fn_crear_notificacion(integer, character varying, text); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_notificacion(p_id_usuario integer, p_titulo character varying, p_mensaje text) RETURNS SETOF public.notificaciones
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    INSERT INTO notificaciones (id_usuario, titulo, mensaje)
    VALUES (p_id_usuario, p_titulo, p_mensaje)
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_crear_notificacion(p_id_usuario integer, p_titulo character varying, p_mensaje text) OWNER TO postgres;

--
-- TOC entry 307 (class 1255 OID 33345)
-- Name: fn_crear_persona(character varying, character varying, character varying, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_persona(p_cedula character varying, p_nombres character varying, p_apellidos character varying, p_telefono character varying) RETURNS SETOF public.persona
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    INSERT INTO persona (cedula, nombres, apellidos, telefono)
    VALUES (p_cedula, p_nombres, p_apellidos, p_telefono)
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_crear_persona(p_cedula character varying, p_nombres character varying, p_apellidos character varying, p_telefono character varying) OWNER TO postgres;

--
-- TOC entry 328 (class 1255 OID 33346)
-- Name: fn_crear_solicitud_con_beneficiarios(integer, character varying, character varying, integer, integer, jsonb); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_solicitud_con_beneficiarios(p_id_usuario integer, p_sacramento character varying, p_modalidad character varying, p_id_capilla integer, p_id_documento integer, p_beneficiarios jsonb) RETURNS jsonb
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_solicitud      solicitudes_sacramento%ROWTYPE;
    v_beneficiario   beneficiarios_solicitud%ROWTYPE;
    v_beneficiarios  JSONB := '[]'::jsonb;
    v_item           JSONB;
BEGIN
    INSERT INTO solicitudes_sacramento (id_usuario, sacramento, modalidad, id_capilla, id_documento)
    VALUES (p_id_usuario, p_sacramento, p_modalidad, p_id_capilla, p_id_documento)
    RETURNING * INTO v_solicitud;

    FOR v_item IN SELECT * FROM jsonb_array_elements(p_beneficiarios)
    LOOP
        SELECT * INTO v_beneficiario
        FROM fn_crear_beneficiario_solicitud(
            v_solicitud.id_solicitud,
            v_item->>'rol_beneficiario',
            v_item->>'nombres',
            v_item->>'apellidos',
            v_item->>'cedula',
            v_item->>'telefono',
            (v_item->>'id_persona')::integer
        );

        v_beneficiarios := v_beneficiarios || to_jsonb(v_beneficiario);
    END LOOP;

    RETURN to_jsonb(v_solicitud) || jsonb_build_object('beneficiarios', v_beneficiarios);
END;
$$;


ALTER FUNCTION public.fn_crear_solicitud_con_beneficiarios(p_id_usuario integer, p_sacramento character varying, p_modalidad character varying, p_id_capilla integer, p_id_documento integer, p_beneficiarios jsonb) OWNER TO postgres;

--
-- TOC entry 367 (class 1255 OID 33347)
-- Name: fn_crear_usuario_con_persona(integer, character varying, character varying, character varying, character varying, character varying, character varying, character varying, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_crear_usuario_con_persona(p_id_persona_existente integer, p_cedula character varying, p_nombres character varying, p_apellidos character varying, p_telefono character varying, p_correo character varying, p_contrasena_hash character varying, p_rol character varying, p_id_capilla integer) RETURNS jsonb
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_persona  persona%ROWTYPE;
    v_usuario  RECORD;
BEGIN
    IF p_id_persona_existente IS NOT NULL THEN
        UPDATE persona
        SET nombres = p_nombres,
            apellidos = p_apellidos,
            telefono = p_telefono
        WHERE id_persona = p_id_persona_existente
        RETURNING * INTO v_persona;
    ELSE
        INSERT INTO persona (cedula, nombres, apellidos, telefono)
        VALUES (p_cedula, p_nombres, p_apellidos, p_telefono)
        RETURNING * INTO v_persona;
    END IF;

    INSERT INTO usuarios (id_persona, correo, contrasena_hash, rol, id_capilla)
    VALUES (v_persona.id_persona, p_correo, p_contrasena_hash, p_rol, p_id_capilla)
    RETURNING id_usuario, id_persona, correo, rol, id_capilla, activo, fecha_registro
    INTO v_usuario;

    RETURN to_jsonb(v_usuario) || to_jsonb(v_persona);
END;
$$;


ALTER FUNCTION public.fn_crear_usuario_con_persona(p_id_persona_existente integer, p_cedula character varying, p_nombres character varying, p_apellidos character varying, p_telefono character varying, p_correo character varying, p_contrasena_hash character varying, p_rol character varying, p_id_capilla integer) OWNER TO postgres;

--
-- TOC entry 358 (class 1255 OID 33348)
-- Name: fn_eliminar_acta(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_eliminar_acta(p_id integer) RETURNS SETOF public.actas
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    DELETE FROM actas
    WHERE id_acta = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_eliminar_acta(p_id integer) OWNER TO postgres;

--
-- TOC entry 349 (class 1255 OID 33349)
-- Name: fn_eliminar_beneficiario_solicitud(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_eliminar_beneficiario_solicitud(p_id integer) RETURNS SETOF public.beneficiarios_solicitud
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    DELETE FROM beneficiarios_solicitud
    WHERE id_beneficiario = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_eliminar_beneficiario_solicitud(p_id integer) OWNER TO postgres;

--
-- TOC entry 351 (class 1255 OID 33350)
-- Name: fn_eliminar_capilla(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_eliminar_capilla(p_id integer) RETURNS SETOF public.capillas
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    DELETE FROM capillas
    WHERE id_capilla = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_eliminar_capilla(p_id integer) OWNER TO postgres;

--
-- TOC entry 299 (class 1255 OID 33351)
-- Name: fn_eliminar_certificado(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_eliminar_certificado(p_id integer) RETURNS SETOF public.certificados
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    DELETE FROM certificados
    WHERE id_certificado = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_eliminar_certificado(p_id integer) OWNER TO postgres;

--
-- TOC entry 329 (class 1255 OID 33352)
-- Name: fn_eliminar_cierre_mes(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_eliminar_cierre_mes(p_id integer) RETURNS SETOF public.cierres_mes
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    DELETE FROM cierres_mes
    WHERE id_cierre = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_eliminar_cierre_mes(p_id integer) OWNER TO postgres;

--
-- TOC entry 360 (class 1255 OID 33353)
-- Name: fn_eliminar_comunicado(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_eliminar_comunicado(p_id integer) RETURNS SETOF public.comunicados
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    DELETE FROM comunicados
    WHERE id_comunicado = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_eliminar_comunicado(p_id integer) OWNER TO postgres;

--
-- TOC entry 326 (class 1255 OID 33354)
-- Name: fn_eliminar_documento(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_eliminar_documento(p_id integer) RETURNS SETOF public.documentos
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    DELETE FROM documentos
    WHERE id_documento = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_eliminar_documento(p_id integer) OWNER TO postgres;

--
-- TOC entry 298 (class 1255 OID 33355)
-- Name: fn_eliminar_donacion(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_eliminar_donacion(p_id integer) RETURNS SETOF public.donaciones
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    DELETE FROM donaciones
    WHERE id_donacion = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_eliminar_donacion(p_id integer) OWNER TO postgres;

--
-- TOC entry 320 (class 1255 OID 33356)
-- Name: fn_eliminar_eucaristia(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_eliminar_eucaristia(p_id integer) RETURNS SETOF public.eucaristias
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    DELETE FROM eucaristias
    WHERE id_eucaristia = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_eliminar_eucaristia(p_id integer) OWNER TO postgres;

--
-- TOC entry 359 (class 1255 OID 33357)
-- Name: fn_eliminar_evento(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_eliminar_evento(p_id integer) RETURNS SETOF public.eventos
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    DELETE FROM eventos
    WHERE id_evento = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_eliminar_evento(p_id integer) OWNER TO postgres;

--
-- TOC entry 333 (class 1255 OID 33358)
-- Name: fn_eliminar_fondo(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_eliminar_fondo(p_id integer) RETURNS SETOF public.fondos
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    DELETE FROM fondos
    WHERE id_fondo = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_eliminar_fondo(p_id integer) OWNER TO postgres;

--
-- TOC entry 335 (class 1255 OID 33359)
-- Name: fn_eliminar_inscripcion_catequesis(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_eliminar_inscripcion_catequesis(p_id integer) RETURNS SETOF public.inscripciones_catequesis
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    DELETE FROM inscripciones_catequesis
    WHERE id_inscripcion = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_eliminar_inscripcion_catequesis(p_id integer) OWNER TO postgres;

--
-- TOC entry 291 (class 1255 OID 33360)
-- Name: fn_eliminar_inscrito_catequesis(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_eliminar_inscrito_catequesis(p_id integer) RETURNS SETOF public.inscritos_catequesis
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    DELETE FROM inscritos_catequesis
    WHERE id_inscrito = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_eliminar_inscrito_catequesis(p_id integer) OWNER TO postgres;

--
-- TOC entry 347 (class 1255 OID 33361)
-- Name: fn_eliminar_intencion_misa(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_eliminar_intencion_misa(p_id integer) RETURNS SETOF public.intenciones_misa
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    DELETE FROM intenciones_misa
    WHERE id_intencion = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_eliminar_intencion_misa(p_id integer) OWNER TO postgres;

--
-- TOC entry 315 (class 1255 OID 33362)
-- Name: fn_eliminar_movimiento_financiero(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_eliminar_movimiento_financiero(p_id integer) RETURNS SETOF public.movimientos_financieros
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    DELETE FROM movimientos_financieros
    WHERE id_movimiento = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_eliminar_movimiento_financiero(p_id integer) OWNER TO postgres;

--
-- TOC entry 343 (class 1255 OID 33363)
-- Name: fn_eliminar_persona(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_eliminar_persona(p_id integer) RETURNS SETOF public.persona
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    DELETE FROM persona
    WHERE id_persona = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_eliminar_persona(p_id integer) OWNER TO postgres;

--
-- TOC entry 312 (class 1255 OID 33364)
-- Name: fn_eliminar_solicitud_sacramento(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_eliminar_solicitud_sacramento(p_id integer) RETURNS SETOF public.solicitudes_sacramento
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    DELETE FROM solicitudes_sacramento
    WHERE id_solicitud = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_eliminar_solicitud_sacramento(p_id integer) OWNER TO postgres;

--
-- TOC entry 336 (class 1255 OID 33365)
-- Name: fn_emitir_certificado(integer, date, text, character varying, character varying); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_emitir_certificado(p_id integer, p_fecha_emision date, p_archivo_url text, p_archivo_nombre character varying, p_mime_type character varying) RETURNS SETOF public.certificados
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE certificados
    SET estado = 'Emitido',
        fecha_emision = p_fecha_emision,
        archivo_url = COALESCE(p_archivo_url, archivo_url),
        archivo_nombre = COALESCE(p_archivo_nombre, archivo_nombre),
        mime_type = COALESCE(p_mime_type, mime_type)
    WHERE id_certificado = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_emitir_certificado(p_id integer, p_fecha_emision date, p_archivo_url text, p_archivo_nombre character varying, p_mime_type character varying) OWNER TO postgres;

--
-- TOC entry 311 (class 1255 OID 33366)
-- Name: fn_fecha_publicacion_comunicado(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_fecha_publicacion_comunicado() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF NEW.estado = 'Enviado' AND NEW.fecha_publicacion IS NULL
     AND (TG_OP = 'INSERT' OR OLD.estado IS DISTINCT FROM 'Enviado') THEN
    NEW.fecha_publicacion := CURRENT_TIMESTAMP;
  END IF;
  RETURN NEW;
END;
$$;


ALTER FUNCTION public.fn_fecha_publicacion_comunicado() OWNER TO postgres;

--
-- TOC entry 296 (class 1255 OID 33367)
-- Name: fn_generar_numero_acta(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_generar_numero_acta() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
  v_anio INT := EXTRACT(YEAR FROM COALESCE(NEW.fecha, CURRENT_DATE));
  v_correlativo INT;
BEGIN
  IF NEW.numero IS NOT NULL THEN
    RETURN NEW;
  END IF;

  SELECT COALESCE(MAX(SUBSTRING(numero FROM 'ACTA-\d{4}-(\d+)')::INT), 0) + 1
  INTO v_correlativo
  FROM actas
  WHERE numero LIKE 'ACTA-' || v_anio || '-%';

  NEW.numero := 'ACTA-' || v_anio || '-' || LPAD(v_correlativo::TEXT, 4, '0');
  RETURN NEW;
END;
$$;


ALTER FUNCTION public.fn_generar_numero_acta() OWNER TO postgres;

--
-- TOC entry 323 (class 1255 OID 33368)
-- Name: fn_guardar_codigo_recuperacion(integer, character varying, timestamp without time zone); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_guardar_codigo_recuperacion(p_id_usuario integer, p_codigo_hash character varying, p_expira timestamp without time zone) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE usuarios
    SET codigo_recuperacion_hash = p_codigo_hash,
        codigo_recuperacion_expira = p_expira
    WHERE id_usuario = p_id_usuario;
END;
$$;


ALTER FUNCTION public.fn_guardar_codigo_recuperacion(p_id_usuario integer, p_codigo_hash character varying, p_expira timestamp without time zone) OWNER TO postgres;

--
-- TOC entry 330 (class 1255 OID 33369)
-- Name: fn_marcar_eucaristias_pasadas_realizadas(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_marcar_eucaristias_pasadas_realizadas() RETURNS SETOF public.eucaristias
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE eucaristias
    SET estado = 'Realizada'
    WHERE estado IN ('Activa', 'Programada')
      AND (
        fecha < CURRENT_DATE
        OR (fecha = CURRENT_DATE AND COALESCE(hora_fin, hora_inicio) < CURRENT_TIME)
      )
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_marcar_eucaristias_pasadas_realizadas() OWNER TO postgres;

--
-- TOC entry 364 (class 1255 OID 33370)
-- Name: fn_marcar_notificacion_leida(integer, integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_marcar_notificacion_leida(p_id_notificacion integer, p_id_usuario integer) RETURNS SETOF public.notificaciones
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE notificaciones
    SET leida = true
    WHERE id_notificacion = p_id_notificacion AND id_usuario = p_id_usuario
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_marcar_notificacion_leida(p_id_notificacion integer, p_id_usuario integer) OWNER TO postgres;

--
-- TOC entry 292 (class 1255 OID 33371)
-- Name: fn_marcar_todas_notificaciones_leidas(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_marcar_todas_notificaciones_leidas(p_id_usuario integer) RETURNS SETOF public.notificaciones
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE notificaciones
    SET leida = true
    WHERE id_usuario = p_id_usuario AND leida = false
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_marcar_todas_notificaciones_leidas(p_id_usuario integer) OWNER TO postgres;

--
-- TOC entry 348 (class 1255 OID 33372)
-- Name: fn_rechazar_certificado(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_rechazar_certificado(p_id integer) RETURNS SETOF public.certificados
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    DELETE FROM certificados
    WHERE id_certificado = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_rechazar_certificado(p_id integer) OWNER TO postgres;

--
-- TOC entry 334 (class 1255 OID 33373)
-- Name: fn_rechazar_intencion_misa(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_rechazar_intencion_misa(p_id integer) RETURNS SETOF public.intenciones_misa
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE intenciones_misa
    SET estado = 'Rechazada'
    WHERE id_intencion = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_rechazar_intencion_misa(p_id integer) OWNER TO postgres;

--
-- TOC entry 283 (class 1255 OID 33374)
-- Name: fn_rechazar_solicitud_sacramento(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_rechazar_solicitud_sacramento(p_id integer) RETURNS SETOF public.solicitudes_sacramento
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    UPDATE solicitudes_sacramento
    SET estado = 'Rechazada'
    WHERE id_solicitud = p_id
    RETURNING *;
END;
$$;


ALTER FUNCTION public.fn_rechazar_solicitud_sacramento(p_id integer) OWNER TO postgres;

--
-- TOC entry 284 (class 1255 OID 33375)
-- Name: fn_registrar_auditoria(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_registrar_auditoria() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
  v_usuario INT;
  v_detalle JSONB;
BEGIN
  BEGIN
    v_usuario := current_setting('app.current_user_id', true)::INT;
  EXCEPTION WHEN OTHERS THEN
    v_usuario := NULL;
  END;

  v_detalle := CASE WHEN TG_OP = 'DELETE' THEN to_jsonb(OLD) ELSE to_jsonb(NEW) END;

  INSERT INTO auditoria (id_usuario, accion, tabla_afectada, detalle)
  VALUES (v_usuario, TG_OP, TG_TABLE_NAME, v_detalle);

  RETURN CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END;
END;
$$;


ALTER FUNCTION public.fn_registrar_auditoria() OWNER TO postgres;

--
-- TOC entry 353 (class 1255 OID 33376)
-- Name: fn_registrar_movimiento_donacion(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_registrar_movimiento_donacion() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
    DECLARE
      v_id_fondo INT;
      v_usuario_registro INT;
      v_detalle VARCHAR(500);
      v_nombre_fondo VARCHAR(150);
    BEGIN
      IF NEW.estado = 'Aprobado' AND OLD.estado IS DISTINCT FROM 'Aprobado' THEN
        v_id_fondo := NEW.id_fondo;

        IF v_id_fondo IS NULL THEN
          SELECT 'Fondo General - ' || nombre INTO v_nombre_fondo
          FROM capillas
          WHERE id_capilla = NEW.id_capilla;

          v_nombre_fondo := COALESCE(v_nombre_fondo, 'Fondo General - Capilla');

          SELECT id_fondo INTO v_id_fondo
          FROM fondos
          WHERE id_capilla = NEW.id_capilla AND nombre = v_nombre_fondo;

          IF v_id_fondo IS NULL THEN
            INSERT INTO fondos (nombre, descripcion, saldo_actual, id_capilla)
            VALUES (v_nombre_fondo, 'Fondo generado automáticamente', 0, NEW.id_capilla)
            RETURNING id_fondo INTO v_id_fondo;
          END IF;
        END IF;

        v_detalle := COALESCE(
          (SELECT d.archivo_nombre FROM documentos d WHERE d.id_documento = NEW.id_documento),
          'S/N'
        );

        BEGIN
          v_usuario_registro := current_setting('app.current_user_id', true)::INT;
        EXCEPTION WHEN OTHERS THEN
          v_usuario_registro := NULL;
        END;
        v_usuario_registro := COALESCE(v_usuario_registro, NEW.id_usuario);

        INSERT INTO movimientos_financieros
          (tipo, categoria, descripcion, id_fondo, monto, fecha, justificacion, registrado_por)
        VALUES
          ('Ingreso', 'Donación',
           'Donación aprobada - comprobante ' || v_detalle,
           v_id_fondo, NEW.monto, CURRENT_DATE,
           'Generado automáticamente al aprobar donación', v_usuario_registro);
      END IF;
      RETURN NEW;
    END;
    $$;


ALTER FUNCTION public.fn_registrar_movimiento_donacion() OWNER TO postgres;

--
-- TOC entry 295 (class 1255 OID 33377)
-- Name: fn_registrar_movimiento_inscripcion(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_registrar_movimiento_inscripcion() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
    DECLARE
      v_usuario_registro INT;
      v_id_fondo INT;
      v_nombre_fondo VARCHAR(150);
    BEGIN
      SELECT 'Fondo General - ' || nombre INTO v_nombre_fondo
      FROM capillas
      WHERE id_capilla = NEW.id_capilla;

      v_nombre_fondo := COALESCE(v_nombre_fondo, 'Fondo General - Capilla');

      SELECT id_fondo INTO v_id_fondo
      FROM fondos
      WHERE id_capilla = NEW.id_capilla AND nombre = v_nombre_fondo;

      IF v_id_fondo IS NULL THEN
        INSERT INTO fondos (nombre, descripcion, saldo_actual, id_capilla)
        VALUES (v_nombre_fondo, 'Fondo generado automáticamente', 0, NEW.id_capilla)
        RETURNING id_fondo INTO v_id_fondo;
      END IF;

      BEGIN
        v_usuario_registro := current_setting('app.current_user_id', true)::INT;
      EXCEPTION WHEN OTHERS THEN
        v_usuario_registro := NULL;
      END;

      IF v_usuario_registro IS NULL THEN
        SELECT id_revisor INTO v_usuario_registro
        FROM inscripciones_catequesis
        WHERE id_inscripcion = NEW.id_inscripcion;
      END IF;

      v_usuario_registro := COALESCE(v_usuario_registro, 1);

      INSERT INTO movimientos_financieros
        (tipo, categoria, descripcion, id_fondo, monto, fecha, justificacion, registrado_por)
      VALUES
        ('Ingreso', 'Catequesis',
         'Inscripción catequesis - ' || COALESCE(NEW.nombres, 'S/N'),
         v_id_fondo, COALESCE(NEW.monto, 5.00), CURRENT_DATE,
         'Generado automáticamente al aprobar inscripción', v_usuario_registro);
      RETURN NEW;
    END;
    $$;


ALTER FUNCTION public.fn_registrar_movimiento_inscripcion() OWNER TO postgres;

--
-- TOC entry 288 (class 1255 OID 33378)
-- Name: fn_validar_catequista(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_validar_catequista() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
  v_rol VARCHAR(20);
  v_activo BOOLEAN;
  v_capilla INT;
BEGIN
  IF NEW.id_catequista IS NULL THEN
    RETURN NEW;
  END IF;

  SELECT rol, activo, id_capilla INTO v_rol, v_activo, v_capilla
  FROM usuarios WHERE id_usuario = NEW.id_catequista;

  IF v_rol IS NULL THEN
    RAISE EXCEPTION 'El usuario asignado como catequista no existe';
  END IF;

  IF v_rol NOT IN ('Catequista','Coordinador') THEN
    RAISE EXCEPTION 'El usuario % no tiene rol de Catequista o Coordinador (rol actual: %)', NEW.id_catequista, v_rol;
  END IF;

  IF NOT v_activo THEN
    RAISE EXCEPTION 'El catequista asignado se encuentra inactivo';
  END IF;

  IF v_capilla IS DISTINCT FROM NEW.id_capilla THEN
    RAISE EXCEPTION 'El catequista no pertenece a la capilla de este inscrito';
  END IF;

  RETURN NEW;
END;
$$;


ALTER FUNCTION public.fn_validar_catequista() OWNER TO postgres;

--
-- TOC entry 352 (class 1255 OID 33379)
-- Name: fn_validar_solicitud_duplicada(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_validar_solicitud_duplicada() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  IF NEW.modalidad = 'Propia' AND EXISTS (
    SELECT 1 FROM solicitudes_sacramento
    WHERE id_usuario = NEW.id_usuario
      AND sacramento = NEW.sacramento
      AND id_capilla IS NOT DISTINCT FROM NEW.id_capilla
      AND estado = 'Pendiente'
  ) THEN
    RAISE EXCEPTION 'Ya existe una solicitud de % pendiente para este usuario en esta capilla', NEW.sacramento;
  END IF;
  RETURN NEW;
END;
$$;


ALTER FUNCTION public.fn_validar_solicitud_duplicada() OWNER TO postgres;

--
-- TOC entry 238 (class 1259 OID 33380)
-- Name: actas_id_acta_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.actas_id_acta_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.actas_id_acta_seq OWNER TO postgres;

--
-- TOC entry 5421 (class 0 OID 0)
-- Dependencies: 238
-- Name: actas_id_acta_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.actas_id_acta_seq OWNED BY public.actas.id_acta;


--
-- TOC entry 239 (class 1259 OID 33381)
-- Name: auditoria; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.auditoria (
    id_auditoria integer NOT NULL,
    id_usuario integer,
    accion character varying(100) NOT NULL,
    tabla_afectada character varying(50),
    fecha timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    detalle jsonb
);


ALTER TABLE public.auditoria OWNER TO postgres;

--
-- TOC entry 240 (class 1259 OID 33389)
-- Name: auditoria_id_auditoria_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.auditoria_id_auditoria_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.auditoria_id_auditoria_seq OWNER TO postgres;

--
-- TOC entry 5422 (class 0 OID 0)
-- Dependencies: 240
-- Name: auditoria_id_auditoria_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.auditoria_id_auditoria_seq OWNED BY public.auditoria.id_auditoria;


--
-- TOC entry 241 (class 1259 OID 33390)
-- Name: beneficiarios_solicitud_id_beneficiario_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.beneficiarios_solicitud_id_beneficiario_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.beneficiarios_solicitud_id_beneficiario_seq OWNER TO postgres;

--
-- TOC entry 5423 (class 0 OID 0)
-- Dependencies: 241
-- Name: beneficiarios_solicitud_id_beneficiario_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.beneficiarios_solicitud_id_beneficiario_seq OWNED BY public.beneficiarios_solicitud.id_beneficiario;


--
-- TOC entry 242 (class 1259 OID 33391)
-- Name: capillas_id_capilla_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.capillas_id_capilla_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.capillas_id_capilla_seq OWNER TO postgres;

--
-- TOC entry 5424 (class 0 OID 0)
-- Dependencies: 242
-- Name: capillas_id_capilla_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.capillas_id_capilla_seq OWNED BY public.capillas.id_capilla;


--
-- TOC entry 243 (class 1259 OID 33392)
-- Name: certificados_id_certificado_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.certificados_id_certificado_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.certificados_id_certificado_seq OWNER TO postgres;

--
-- TOC entry 5425 (class 0 OID 0)
-- Dependencies: 243
-- Name: certificados_id_certificado_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.certificados_id_certificado_seq OWNED BY public.certificados.id_certificado;


--
-- TOC entry 244 (class 1259 OID 33393)
-- Name: cierres_mes_id_cierre_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.cierres_mes_id_cierre_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.cierres_mes_id_cierre_seq OWNER TO postgres;

--
-- TOC entry 5426 (class 0 OID 0)
-- Dependencies: 244
-- Name: cierres_mes_id_cierre_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.cierres_mes_id_cierre_seq OWNED BY public.cierres_mes.id_cierre;


--
-- TOC entry 245 (class 1259 OID 33394)
-- Name: comunicados_id_comunicado_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.comunicados_id_comunicado_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.comunicados_id_comunicado_seq OWNER TO postgres;

--
-- TOC entry 5427 (class 0 OID 0)
-- Dependencies: 245
-- Name: comunicados_id_comunicado_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.comunicados_id_comunicado_seq OWNED BY public.comunicados.id_comunicado;


--
-- TOC entry 246 (class 1259 OID 33395)
-- Name: documentos_id_documento_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.documentos_id_documento_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.documentos_id_documento_seq OWNER TO postgres;

--
-- TOC entry 5428 (class 0 OID 0)
-- Dependencies: 246
-- Name: documentos_id_documento_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.documentos_id_documento_seq OWNED BY public.documentos.id_documento;


--
-- TOC entry 247 (class 1259 OID 33396)
-- Name: donaciones_id_donacion_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.donaciones_id_donacion_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.donaciones_id_donacion_seq OWNER TO postgres;

--
-- TOC entry 5429 (class 0 OID 0)
-- Dependencies: 247
-- Name: donaciones_id_donacion_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.donaciones_id_donacion_seq OWNED BY public.donaciones.id_donacion;


--
-- TOC entry 248 (class 1259 OID 33397)
-- Name: eucaristias_id_eucaristia_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.eucaristias_id_eucaristia_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.eucaristias_id_eucaristia_seq OWNER TO postgres;

--
-- TOC entry 5430 (class 0 OID 0)
-- Dependencies: 248
-- Name: eucaristias_id_eucaristia_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.eucaristias_id_eucaristia_seq OWNED BY public.eucaristias.id_eucaristia;


--
-- TOC entry 249 (class 1259 OID 33398)
-- Name: eventos_id_evento_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.eventos_id_evento_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.eventos_id_evento_seq OWNER TO postgres;

--
-- TOC entry 5431 (class 0 OID 0)
-- Dependencies: 249
-- Name: eventos_id_evento_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.eventos_id_evento_seq OWNED BY public.eventos.id_evento;


--
-- TOC entry 250 (class 1259 OID 33399)
-- Name: fondos_id_fondo_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.fondos_id_fondo_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.fondos_id_fondo_seq OWNER TO postgres;

--
-- TOC entry 5432 (class 0 OID 0)
-- Dependencies: 250
-- Name: fondos_id_fondo_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.fondos_id_fondo_seq OWNED BY public.fondos.id_fondo;


--
-- TOC entry 251 (class 1259 OID 33400)
-- Name: historial_inscrito_id_historial_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.historial_inscrito_id_historial_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.historial_inscrito_id_historial_seq OWNER TO postgres;

--
-- TOC entry 5433 (class 0 OID 0)
-- Dependencies: 251
-- Name: historial_inscrito_id_historial_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.historial_inscrito_id_historial_seq OWNED BY public.historial_inscrito.id_historial;


--
-- TOC entry 252 (class 1259 OID 33401)
-- Name: inscripciones_catequesis_id_inscripcion_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.inscripciones_catequesis_id_inscripcion_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.inscripciones_catequesis_id_inscripcion_seq OWNER TO postgres;

--
-- TOC entry 5434 (class 0 OID 0)
-- Dependencies: 252
-- Name: inscripciones_catequesis_id_inscripcion_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.inscripciones_catequesis_id_inscripcion_seq OWNED BY public.inscripciones_catequesis.id_inscripcion;


--
-- TOC entry 253 (class 1259 OID 33402)
-- Name: inscritos_catequesis_id_inscrito_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.inscritos_catequesis_id_inscrito_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.inscritos_catequesis_id_inscrito_seq OWNER TO postgres;

--
-- TOC entry 5435 (class 0 OID 0)
-- Dependencies: 253
-- Name: inscritos_catequesis_id_inscrito_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.inscritos_catequesis_id_inscrito_seq OWNED BY public.inscritos_catequesis.id_inscrito;


--
-- TOC entry 254 (class 1259 OID 33403)
-- Name: intenciones_misa_id_intencion_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.intenciones_misa_id_intencion_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.intenciones_misa_id_intencion_seq OWNER TO postgres;

--
-- TOC entry 5436 (class 0 OID 0)
-- Dependencies: 254
-- Name: intenciones_misa_id_intencion_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.intenciones_misa_id_intencion_seq OWNED BY public.intenciones_misa.id_intencion;


--
-- TOC entry 255 (class 1259 OID 33404)
-- Name: movimientos_financieros_id_movimiento_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.movimientos_financieros_id_movimiento_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.movimientos_financieros_id_movimiento_seq OWNER TO postgres;

--
-- TOC entry 5437 (class 0 OID 0)
-- Dependencies: 255
-- Name: movimientos_financieros_id_movimiento_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.movimientos_financieros_id_movimiento_seq OWNED BY public.movimientos_financieros.id_movimiento;


--
-- TOC entry 256 (class 1259 OID 33405)
-- Name: notificaciones_id_notificacion_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.notificaciones_id_notificacion_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.notificaciones_id_notificacion_seq OWNER TO postgres;

--
-- TOC entry 5438 (class 0 OID 0)
-- Dependencies: 256
-- Name: notificaciones_id_notificacion_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.notificaciones_id_notificacion_seq OWNED BY public.notificaciones.id_notificacion;


--
-- TOC entry 257 (class 1259 OID 33406)
-- Name: persona_id_persona_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.persona_id_persona_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.persona_id_persona_seq OWNER TO postgres;

--
-- TOC entry 5439 (class 0 OID 0)
-- Dependencies: 257
-- Name: persona_id_persona_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.persona_id_persona_seq OWNED BY public.persona.id_persona;


--
-- TOC entry 258 (class 1259 OID 33407)
-- Name: solicitudes_sacramento_id_solicitud_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.solicitudes_sacramento_id_solicitud_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.solicitudes_sacramento_id_solicitud_seq OWNER TO postgres;

--
-- TOC entry 5440 (class 0 OID 0)
-- Dependencies: 258
-- Name: solicitudes_sacramento_id_solicitud_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.solicitudes_sacramento_id_solicitud_seq OWNED BY public.solicitudes_sacramento.id_solicitud;


--
-- TOC entry 259 (class 1259 OID 33408)
-- Name: usuarios; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.usuarios (
    id_usuario integer NOT NULL,
    id_persona integer NOT NULL,
    correo character varying(150) NOT NULL,
    contrasena_hash character varying(255) NOT NULL,
    rol character varying(20) NOT NULL,
    id_capilla integer,
    activo boolean DEFAULT true,
    fecha_registro timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    token text,
    codigo_recuperacion_hash character varying(255),
    codigo_recuperacion_expira timestamp without time zone,
    CONSTRAINT usuarios_rol_check CHECK (((rol)::text = ANY (ARRAY[('Laico'::character varying)::text, ('Catequista'::character varying)::text, ('Coordinador'::character varying)::text, ('Tesorero'::character varying)::text, ('Sacerdote'::character varying)::text])))
);


ALTER TABLE public.usuarios OWNER TO postgres;

--
-- TOC entry 260 (class 1259 OID 33421)
-- Name: usuarios_id_usuario_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.usuarios_id_usuario_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.usuarios_id_usuario_seq OWNER TO postgres;

--
-- TOC entry 5441 (class 0 OID 0)
-- Dependencies: 260
-- Name: usuarios_id_usuario_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.usuarios_id_usuario_seq OWNED BY public.usuarios.id_usuario;


--
-- TOC entry 261 (class 1259 OID 33422)
-- Name: vista_actas; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_actas AS
 SELECT a.id_acta,
    a.numero,
    a.titulo,
    a.tipo,
    a.id_capilla,
    a.lugar,
    a.descripcion,
    a.asistentes,
    a.fecha,
    a.proxima_reunion,
    a.estado,
    a.creado_por,
    c.nombre AS capilla_nombre
   FROM (public.actas a
     LEFT JOIN public.capillas c ON ((c.id_capilla = a.id_capilla)));


ALTER VIEW public.vista_actas OWNER TO postgres;

--
-- TOC entry 262 (class 1259 OID 33427)
-- Name: vista_auditoria; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_auditoria AS
 SELECT id_auditoria,
    id_usuario,
    accion,
    tabla_afectada,
    fecha,
    detalle
   FROM public.auditoria;


ALTER VIEW public.vista_auditoria OWNER TO postgres;

--
-- TOC entry 263 (class 1259 OID 33431)
-- Name: vista_beneficiarios_solicitud; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_beneficiarios_solicitud AS
 SELECT id_beneficiario,
    id_solicitud,
    rol_beneficiario,
    nombres,
    apellidos,
    cedula,
    id_persona,
    telefono
   FROM public.beneficiarios_solicitud;


ALTER VIEW public.vista_beneficiarios_solicitud OWNER TO postgres;

--
-- TOC entry 264 (class 1259 OID 33435)
-- Name: vista_capillas; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_capillas AS
 SELECT id_capilla,
    nombre,
    direccion,
    telefono,
    activa
   FROM public.capillas;


ALTER VIEW public.vista_capillas OWNER TO postgres;

--
-- TOC entry 265 (class 1259 OID 33439)
-- Name: vista_certificados; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_certificados AS
 SELECT cert.id_certificado,
    cert.id_persona,
    cert.tipo,
    cert.id_capilla,
    cert.estado,
    cert.fecha_solicitud,
    cert.fecha_emision,
    cert.archivo_url,
    cert.archivo_nombre,
    cert.mime_type,
    cap.nombre AS capilla_nombre,
    p.nombres AS solicitante_nombres,
    p.apellidos AS solicitante_apellidos
   FROM ((public.certificados cert
     LEFT JOIN public.capillas cap ON ((cap.id_capilla = cert.id_capilla)))
     LEFT JOIN public.persona p ON ((p.id_persona = cert.id_persona)));


ALTER VIEW public.vista_certificados OWNER TO postgres;

--
-- TOC entry 266 (class 1259 OID 33444)
-- Name: vista_cierres_mes; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_cierres_mes AS
 SELECT c.id_cierre,
    c.mes,
    c.anio,
    c.total_ingresos,
    c.total_egresos,
    c.estado,
    c.fecha_generacion,
    c.generado_por,
    c.id_capilla,
    cap.nombre AS capilla_nombre
   FROM (public.cierres_mes c
     LEFT JOIN public.capillas cap ON ((cap.id_capilla = c.id_capilla)));


ALTER VIEW public.vista_cierres_mes OWNER TO postgres;

--
-- TOC entry 267 (class 1259 OID 33448)
-- Name: vista_comunicados; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_comunicados AS
 SELECT com.id_comunicado,
    com.titulo,
    com.mensaje,
    com.id_capilla,
    com.estado,
    com.creado_por,
    com.fecha_creacion,
    com.fecha_publicacion,
    c.nombre AS capilla_nombre
   FROM (public.comunicados com
     LEFT JOIN public.capillas c ON ((c.id_capilla = com.id_capilla)));


ALTER VIEW public.vista_comunicados OWNER TO postgres;

--
-- TOC entry 268 (class 1259 OID 33452)
-- Name: vista_documentos; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_documentos AS
 SELECT id_documento,
    id_usuario,
    tipo,
    archivo_nombre,
    archivo_url,
    mime_type,
    fecha_subida
   FROM public.documentos;


ALTER VIEW public.vista_documentos OWNER TO postgres;

--
-- TOC entry 269 (class 1259 OID 33456)
-- Name: vista_donaciones; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_donaciones AS
 SELECT d.id_donacion,
    d.id_usuario,
    d.id_capilla,
    d.fecha,
    d.monto,
    d.estado,
    d.id_documento,
    d.id_fondo,
    c.nombre AS capilla_nombre,
    p.nombres AS donante_nombres,
    p.apellidos AS donante_apellidos,
    f.nombre AS fondo_nombre,
    f.id_capilla AS fondo_id_capilla
   FROM ((((public.donaciones d
     LEFT JOIN public.capillas c ON ((c.id_capilla = d.id_capilla)))
     LEFT JOIN public.usuarios u ON ((u.id_usuario = d.id_usuario)))
     LEFT JOIN public.persona p ON ((p.id_persona = u.id_persona)))
     LEFT JOIN public.fondos f ON ((f.id_fondo = d.id_fondo)));


ALTER VIEW public.vista_donaciones OWNER TO postgres;

--
-- TOC entry 270 (class 1259 OID 33461)
-- Name: vista_estadisticas_publicas; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_estadisticas_publicas AS
 SELECT ( SELECT count(*) AS count
           FROM public.capillas
          WHERE (capillas.activa = true)) AS capillas,
    ( SELECT count(DISTINCT inscritos_catequesis.cedula) AS count
           FROM public.inscritos_catequesis
          WHERE ((inscritos_catequesis.estado)::text = 'Activo'::text)) AS catequizandos,
    ( SELECT count(*) AS count
           FROM public.usuarios
          WHERE (((usuarios.rol)::text = 'Catequista'::text) AND (usuarios.activo = true))) AS catequistas;


ALTER VIEW public.vista_estadisticas_publicas OWNER TO postgres;

--
-- TOC entry 271 (class 1259 OID 33466)
-- Name: vista_eucaristias; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_eucaristias AS
 SELECT e.id_eucaristia,
    e.id_capilla,
    e.dia_semana,
    e.fecha,
    e.hora_inicio,
    e.hora_fin,
    e.id_sacerdote,
    e.estado,
    e.id_solicitud,
    e.id_evento,
    c.nombre AS capilla_nombre,
    p.nombres AS sacerdote_nombres,
    p.apellidos AS sacerdote_apellidos
   FROM (((public.eucaristias e
     LEFT JOIN public.capillas c ON ((c.id_capilla = e.id_capilla)))
     LEFT JOIN public.usuarios u ON ((u.id_usuario = e.id_sacerdote)))
     LEFT JOIN public.persona p ON ((p.id_persona = u.id_persona)));


ALTER VIEW public.vista_eucaristias OWNER TO postgres;

--
-- TOC entry 272 (class 1259 OID 33471)
-- Name: vista_eventos; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_eventos AS
 SELECT e.id_evento,
    e.nombre,
    e.descripcion,
    e.tipo_ambito,
    e.categoria,
    e.id_capilla,
    e.fecha,
    e.hora_inicio,
    e.hora_fin,
    e.lugar,
    e.capacidad,
    e.estado,
    e.creado_por,
    c.nombre AS capilla_nombre
   FROM (public.eventos e
     LEFT JOIN public.capillas c ON ((c.id_capilla = e.id_capilla)));


ALTER VIEW public.vista_eventos OWNER TO postgres;

--
-- TOC entry 273 (class 1259 OID 33476)
-- Name: vista_fondos; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_fondos AS
 SELECT f.id_fondo,
    f.nombre,
    f.descripcion,
    f.saldo_actual,
    f.id_capilla,
    c.nombre AS capilla_nombre
   FROM (public.fondos f
     LEFT JOIN public.capillas c ON ((c.id_capilla = f.id_capilla)));


ALTER VIEW public.vista_fondos OWNER TO postgres;

--
-- TOC entry 274 (class 1259 OID 33480)
-- Name: vista_historial_inscrito; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_historial_inscrito AS
 SELECT id_historial,
    id_inscrito,
    comprobante,
    estado_anterior,
    estado_nuevo,
    nota,
    fecha_cambio
   FROM public.historial_inscrito;


ALTER VIEW public.vista_historial_inscrito OWNER TO postgres;

--
-- TOC entry 275 (class 1259 OID 33484)
-- Name: vista_inscripciones_catequesis; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_inscripciones_catequesis AS
 SELECT i.id_inscripcion,
    i.id_laico,
    i.nivel,
    i.id_capilla,
    i.monto,
    i.pago_confirmado,
    i.fecha_solicitud,
    i.estado,
    i.id_revisor,
    i.id_documento,
    c.nombre AS capilla_nombre,
    p.nombres AS laico_nombres,
    p.apellidos AS laico_apellidos,
    p.cedula AS laico_cedula
   FROM (((public.inscripciones_catequesis i
     LEFT JOIN public.capillas c ON ((c.id_capilla = i.id_capilla)))
     LEFT JOIN public.usuarios u ON ((u.id_usuario = i.id_laico)))
     LEFT JOIN public.persona p ON ((p.id_persona = u.id_persona)));


ALTER VIEW public.vista_inscripciones_catequesis OWNER TO postgres;

--
-- TOC entry 276 (class 1259 OID 33489)
-- Name: vista_inscritos_catequesis; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_inscritos_catequesis AS
 SELECT ic.id_inscrito,
    ic.id_inscripcion,
    ic.cedula,
    ic.nombres,
    ic.nivel,
    ic.id_capilla,
    ic.id_catequista,
    ic.fecha_inscripcion,
    ic.monto,
    ic.comprobante,
    ic.estado,
    c.nombre AS capilla_nombre,
    p.nombres AS catequista_nombres,
    p.apellidos AS catequista_apellidos
   FROM (((public.inscritos_catequesis ic
     LEFT JOIN public.capillas c ON ((c.id_capilla = ic.id_capilla)))
     LEFT JOIN public.usuarios u ON ((u.id_usuario = ic.id_catequista)))
     LEFT JOIN public.persona p ON ((p.id_persona = u.id_persona)));


ALTER VIEW public.vista_inscritos_catequesis OWNER TO postgres;

--
-- TOC entry 277 (class 1259 OID 33494)
-- Name: vista_intenciones_misa; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_intenciones_misa AS
 SELECT i.id_intencion,
    i.id_usuario,
    i.nombre_mencionar,
    i.tipo,
    i.fecha_deseada,
    i.id_eucaristia,
    i.estado,
    p.nombres AS solicitante_nombres,
    p.apellidos AS solicitante_apellidos,
    u.id_capilla
   FROM ((public.intenciones_misa i
     LEFT JOIN public.usuarios u ON ((u.id_usuario = i.id_usuario)))
     LEFT JOIN public.persona p ON ((p.id_persona = u.id_persona)));


ALTER VIEW public.vista_intenciones_misa OWNER TO postgres;

--
-- TOC entry 278 (class 1259 OID 33499)
-- Name: vista_movimientos_financieros; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_movimientos_financieros AS
 SELECT m.id_movimiento,
    m.tipo,
    m.categoria,
    m.descripcion,
    m.id_fondo,
    m.monto,
    m.fecha,
    m.justificacion,
    m.registrado_por,
    f.nombre AS fondo_nombre,
    f.id_capilla
   FROM (public.movimientos_financieros m
     JOIN public.fondos f ON ((f.id_fondo = m.id_fondo)));


ALTER VIEW public.vista_movimientos_financieros OWNER TO postgres;

--
-- TOC entry 279 (class 1259 OID 33503)
-- Name: vista_notificaciones; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_notificaciones AS
 SELECT id_notificacion,
    id_usuario,
    titulo,
    mensaje,
    leida,
    fecha_creacion
   FROM public.notificaciones;


ALTER VIEW public.vista_notificaciones OWNER TO postgres;

--
-- TOC entry 280 (class 1259 OID 33507)
-- Name: vista_persona; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_persona AS
 SELECT id_persona,
    cedula,
    nombres,
    apellidos,
    telefono
   FROM public.persona;


ALTER VIEW public.vista_persona OWNER TO postgres;

--
-- TOC entry 281 (class 1259 OID 33511)
-- Name: vista_solicitudes_sacramento; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_solicitudes_sacramento AS
 SELECT s.id_solicitud,
    s.id_usuario,
    s.sacramento,
    s.modalidad,
    s.id_capilla,
    s.id_documento,
    s.fecha_solicitud,
    s.fecha_asignada,
    s.hora_inicio,
    s.hora_fin,
    s.estado,
    c.nombre AS capilla_nombre,
    p.nombres AS solicitante_nombres,
    p.apellidos AS solicitante_apellidos
   FROM (((public.solicitudes_sacramento s
     LEFT JOIN public.capillas c ON ((c.id_capilla = s.id_capilla)))
     LEFT JOIN public.usuarios u ON ((u.id_usuario = s.id_usuario)))
     LEFT JOIN public.persona p ON ((p.id_persona = u.id_persona)));


ALTER VIEW public.vista_solicitudes_sacramento OWNER TO postgres;

--
-- TOC entry 282 (class 1259 OID 33516)
-- Name: vista_usuarios; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_usuarios AS
 SELECT u.id_usuario,
    u.id_persona,
    u.correo,
    u.rol,
    u.id_capilla,
    u.activo,
    u.fecha_registro,
    p.cedula,
    p.nombres,
    p.apellidos,
    p.telefono,
    c.nombre AS capilla_nombre
   FROM ((public.usuarios u
     JOIN public.persona p ON ((p.id_persona = u.id_persona)))
     LEFT JOIN public.capillas c ON ((c.id_capilla = u.id_capilla)));


ALTER VIEW public.vista_usuarios OWNER TO postgres;

--
-- TOC entry 5018 (class 2604 OID 33521)
-- Name: actas id_acta; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.actas ALTER COLUMN id_acta SET DEFAULT nextval('public.actas_id_acta_seq'::regclass);


--
-- TOC entry 5064 (class 2604 OID 33522)
-- Name: auditoria id_auditoria; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.auditoria ALTER COLUMN id_auditoria SET DEFAULT nextval('public.auditoria_id_auditoria_seq'::regclass);


--
-- TOC entry 5052 (class 2604 OID 33523)
-- Name: beneficiarios_solicitud id_beneficiario; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.beneficiarios_solicitud ALTER COLUMN id_beneficiario SET DEFAULT nextval('public.beneficiarios_solicitud_id_beneficiario_seq'::regclass);


--
-- TOC entry 5021 (class 2604 OID 33524)
-- Name: capillas id_capilla; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.capillas ALTER COLUMN id_capilla SET DEFAULT nextval('public.capillas_id_capilla_seq'::regclass);


--
-- TOC entry 5053 (class 2604 OID 33525)
-- Name: certificados id_certificado; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.certificados ALTER COLUMN id_certificado SET DEFAULT nextval('public.certificados_id_certificado_seq'::regclass);


--
-- TOC entry 5056 (class 2604 OID 33526)
-- Name: cierres_mes id_cierre; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cierres_mes ALTER COLUMN id_cierre SET DEFAULT nextval('public.cierres_mes_id_cierre_seq'::regclass);


--
-- TOC entry 5023 (class 2604 OID 33527)
-- Name: comunicados id_comunicado; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.comunicados ALTER COLUMN id_comunicado SET DEFAULT nextval('public.comunicados_id_comunicado_seq'::regclass);


--
-- TOC entry 5037 (class 2604 OID 33528)
-- Name: documentos id_documento; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.documentos ALTER COLUMN id_documento SET DEFAULT nextval('public.documentos_id_documento_seq'::regclass);


--
-- TOC entry 5045 (class 2604 OID 33529)
-- Name: donaciones id_donacion; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.donaciones ALTER COLUMN id_donacion SET DEFAULT nextval('public.donaciones_id_donacion_seq'::regclass);


--
-- TOC entry 5026 (class 2604 OID 33530)
-- Name: eucaristias id_eucaristia; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.eucaristias ALTER COLUMN id_eucaristia SET DEFAULT nextval('public.eucaristias_id_eucaristia_seq'::regclass);


--
-- TOC entry 5028 (class 2604 OID 33531)
-- Name: eventos id_evento; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.eventos ALTER COLUMN id_evento SET DEFAULT nextval('public.eventos_id_evento_seq'::regclass);


--
-- TOC entry 5031 (class 2604 OID 33532)
-- Name: fondos id_fondo; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fondos ALTER COLUMN id_fondo SET DEFAULT nextval('public.fondos_id_fondo_seq'::regclass);


--
-- TOC entry 5059 (class 2604 OID 33533)
-- Name: historial_inscrito id_historial; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.historial_inscrito ALTER COLUMN id_historial SET DEFAULT nextval('public.historial_inscrito_id_historial_seq'::regclass);


--
-- TOC entry 5047 (class 2604 OID 33534)
-- Name: inscripciones_catequesis id_inscripcion; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inscripciones_catequesis ALTER COLUMN id_inscripcion SET DEFAULT nextval('public.inscripciones_catequesis_id_inscripcion_seq'::regclass);


--
-- TOC entry 5033 (class 2604 OID 33535)
-- Name: inscritos_catequesis id_inscrito; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inscritos_catequesis ALTER COLUMN id_inscrito SET DEFAULT nextval('public.inscritos_catequesis_id_inscrito_seq'::regclass);


--
-- TOC entry 5043 (class 2604 OID 33536)
-- Name: intenciones_misa id_intencion; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.intenciones_misa ALTER COLUMN id_intencion SET DEFAULT nextval('public.intenciones_misa_id_intencion_seq'::regclass);


--
-- TOC entry 5036 (class 2604 OID 33537)
-- Name: movimientos_financieros id_movimiento; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos_financieros ALTER COLUMN id_movimiento SET DEFAULT nextval('public.movimientos_financieros_id_movimiento_seq'::regclass);


--
-- TOC entry 5061 (class 2604 OID 33538)
-- Name: notificaciones id_notificacion; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notificaciones ALTER COLUMN id_notificacion SET DEFAULT nextval('public.notificaciones_id_notificacion_seq'::regclass);


--
-- TOC entry 5039 (class 2604 OID 33539)
-- Name: persona id_persona; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.persona ALTER COLUMN id_persona SET DEFAULT nextval('public.persona_id_persona_seq'::regclass);


--
-- TOC entry 5040 (class 2604 OID 33540)
-- Name: solicitudes_sacramento id_solicitud; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solicitudes_sacramento ALTER COLUMN id_solicitud SET DEFAULT nextval('public.solicitudes_sacramento_id_solicitud_seq'::regclass);


--
-- TOC entry 5066 (class 2604 OID 33541)
-- Name: usuarios id_usuario; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios ALTER COLUMN id_usuario SET DEFAULT nextval('public.usuarios_id_usuario_seq'::regclass);


--
-- TOC entry 5374 (class 0 OID 33107)
-- Dependencies: 219
-- Data for Name: actas; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5394 (class 0 OID 33381)
-- Dependencies: 239
-- Data for Name: auditoria; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5388 (class 0 OID 33277)
-- Dependencies: 233
-- Data for Name: beneficiarios_solicitud; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5375 (class 0 OID 33121)
-- Dependencies: 220
-- Data for Name: capillas; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5389 (class 0 OID 33286)
-- Dependencies: 234
-- Data for Name: certificados; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5390 (class 0 OID 33299)
-- Dependencies: 235
-- Data for Name: cierres_mes; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5376 (class 0 OID 33130)
-- Dependencies: 221
-- Data for Name: comunicados; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5382 (class 0 OID 33206)
-- Dependencies: 227
-- Data for Name: documentos; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5386 (class 0 OID 33251)
-- Dependencies: 231
-- Data for Name: donaciones; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5377 (class 0 OID 33145)
-- Dependencies: 222
-- Data for Name: eucaristias; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5378 (class 0 OID 33154)
-- Dependencies: 223
-- Data for Name: eventos; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5379 (class 0 OID 33170)
-- Dependencies: 224
-- Data for Name: fondos; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5391 (class 0 OID 33317)
-- Dependencies: 236
-- Data for Name: historial_inscrito; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5387 (class 0 OID 33261)
-- Dependencies: 232
-- Data for Name: inscripciones_catequesis; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5380 (class 0 OID 33177)
-- Dependencies: 225
-- Data for Name: inscritos_catequesis; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5385 (class 0 OID 33238)
-- Dependencies: 230
-- Data for Name: intenciones_misa; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5381 (class 0 OID 33193)
-- Dependencies: 226
-- Data for Name: movimientos_financieros; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5392 (class 0 OID 33331)
-- Dependencies: 237
-- Data for Name: notificaciones; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5383 (class 0 OID 33216)
-- Dependencies: 228
-- Data for Name: persona; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5384 (class 0 OID 33226)
-- Dependencies: 229
-- Data for Name: solicitudes_sacramento; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5414 (class 0 OID 33408)
-- Dependencies: 259
-- Data for Name: usuarios; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- TOC entry 5442 (class 0 OID 0)
-- Dependencies: 238
-- Name: actas_id_acta_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.actas_id_acta_seq', 9, true);


--
-- TOC entry 5443 (class 0 OID 0)
-- Dependencies: 240
-- Name: auditoria_id_auditoria_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.auditoria_id_auditoria_seq', 427, true);


--
-- TOC entry 5444 (class 0 OID 0)
-- Dependencies: 241
-- Name: beneficiarios_solicitud_id_beneficiario_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.beneficiarios_solicitud_id_beneficiario_seq', 25, true);


--
-- TOC entry 5445 (class 0 OID 0)
-- Dependencies: 242
-- Name: capillas_id_capilla_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.capillas_id_capilla_seq', 3, true);


--
-- TOC entry 5446 (class 0 OID 0)
-- Dependencies: 243
-- Name: certificados_id_certificado_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.certificados_id_certificado_seq', 74, true);


--
-- TOC entry 5447 (class 0 OID 0)
-- Dependencies: 244
-- Name: cierres_mes_id_cierre_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.cierres_mes_id_cierre_seq', 6, true);


--
-- TOC entry 5448 (class 0 OID 0)
-- Dependencies: 245
-- Name: comunicados_id_comunicado_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.comunicados_id_comunicado_seq', 9, true);


--
-- TOC entry 5449 (class 0 OID 0)
-- Dependencies: 246
-- Name: documentos_id_documento_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.documentos_id_documento_seq', 92, true);


--
-- TOC entry 5450 (class 0 OID 0)
-- Dependencies: 247
-- Name: donaciones_id_donacion_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.donaciones_id_donacion_seq', 26, true);


--
-- TOC entry 5451 (class 0 OID 0)
-- Dependencies: 248
-- Name: eucaristias_id_eucaristia_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.eucaristias_id_eucaristia_seq', 27, true);


--
-- TOC entry 5452 (class 0 OID 0)
-- Dependencies: 249
-- Name: eventos_id_evento_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.eventos_id_evento_seq', 17, true);


--
-- TOC entry 5453 (class 0 OID 0)
-- Dependencies: 250
-- Name: fondos_id_fondo_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.fondos_id_fondo_seq', 8, true);


--
-- TOC entry 5454 (class 0 OID 0)
-- Dependencies: 251
-- Name: historial_inscrito_id_historial_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.historial_inscrito_id_historial_seq', 56, true);


--
-- TOC entry 5455 (class 0 OID 0)
-- Dependencies: 252
-- Name: inscripciones_catequesis_id_inscripcion_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.inscripciones_catequesis_id_inscripcion_seq', 18, true);


--
-- TOC entry 5456 (class 0 OID 0)
-- Dependencies: 253
-- Name: inscritos_catequesis_id_inscrito_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.inscritos_catequesis_id_inscrito_seq', 48, true);


--
-- TOC entry 5457 (class 0 OID 0)
-- Dependencies: 254
-- Name: intenciones_misa_id_intencion_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.intenciones_misa_id_intencion_seq', 10, true);


--
-- TOC entry 5458 (class 0 OID 0)
-- Dependencies: 255
-- Name: movimientos_financieros_id_movimiento_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.movimientos_financieros_id_movimiento_seq', 120, true);


--
-- TOC entry 5459 (class 0 OID 0)
-- Dependencies: 256
-- Name: notificaciones_id_notificacion_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.notificaciones_id_notificacion_seq', 230, true);


--
-- TOC entry 5460 (class 0 OID 0)
-- Dependencies: 257
-- Name: persona_id_persona_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.persona_id_persona_seq', 57, true);


--
-- TOC entry 5461 (class 0 OID 0)
-- Dependencies: 258
-- Name: solicitudes_sacramento_id_solicitud_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.solicitudes_sacramento_id_solicitud_seq', 45, true);


--
-- TOC entry 5462 (class 0 OID 0)
-- Dependencies: 260
-- Name: usuarios_id_usuario_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.usuarios_id_usuario_seq', 33, true);


--
-- TOC entry 5093 (class 2606 OID 33613)
-- Name: actas actas_numero_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.actas
    ADD CONSTRAINT actas_numero_key UNIQUE (numero);


--
-- TOC entry 5095 (class 2606 OID 33615)
-- Name: actas actas_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.actas
    ADD CONSTRAINT actas_pkey PRIMARY KEY (id_acta);


--
-- TOC entry 5143 (class 2606 OID 33617)
-- Name: auditoria auditoria_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.auditoria
    ADD CONSTRAINT auditoria_pkey PRIMARY KEY (id_auditoria);


--
-- TOC entry 5129 (class 2606 OID 33619)
-- Name: beneficiarios_solicitud beneficiarios_solicitud_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.beneficiarios_solicitud
    ADD CONSTRAINT beneficiarios_solicitud_pkey PRIMARY KEY (id_beneficiario);


--
-- TOC entry 5097 (class 2606 OID 33621)
-- Name: capillas capillas_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.capillas
    ADD CONSTRAINT capillas_pkey PRIMARY KEY (id_capilla);


--
-- TOC entry 5131 (class 2606 OID 33623)
-- Name: certificados certificados_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.certificados
    ADD CONSTRAINT certificados_pkey PRIMARY KEY (id_certificado);


--
-- TOC entry 5133 (class 2606 OID 33625)
-- Name: cierres_mes cierres_mes_mes_anio_capilla_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cierres_mes
    ADD CONSTRAINT cierres_mes_mes_anio_capilla_key UNIQUE (mes, anio, id_capilla);


--
-- TOC entry 5135 (class 2606 OID 33627)
-- Name: cierres_mes cierres_mes_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cierres_mes
    ADD CONSTRAINT cierres_mes_pkey PRIMARY KEY (id_cierre);


--
-- TOC entry 5099 (class 2606 OID 33629)
-- Name: comunicados comunicados_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.comunicados
    ADD CONSTRAINT comunicados_pkey PRIMARY KEY (id_comunicado);


--
-- TOC entry 5115 (class 2606 OID 33631)
-- Name: documentos documentos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.documentos
    ADD CONSTRAINT documentos_pkey PRIMARY KEY (id_documento);


--
-- TOC entry 5125 (class 2606 OID 33633)
-- Name: donaciones donaciones_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.donaciones
    ADD CONSTRAINT donaciones_pkey PRIMARY KEY (id_donacion);


--
-- TOC entry 5101 (class 2606 OID 33635)
-- Name: eucaristias eucaristias_id_evento_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.eucaristias
    ADD CONSTRAINT eucaristias_id_evento_key UNIQUE (id_evento);


--
-- TOC entry 5103 (class 2606 OID 33637)
-- Name: eucaristias eucaristias_id_solicitud_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.eucaristias
    ADD CONSTRAINT eucaristias_id_solicitud_key UNIQUE (id_solicitud);


--
-- TOC entry 5105 (class 2606 OID 33639)
-- Name: eucaristias eucaristias_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.eucaristias
    ADD CONSTRAINT eucaristias_pkey PRIMARY KEY (id_eucaristia);


--
-- TOC entry 5107 (class 2606 OID 33641)
-- Name: eventos eventos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.eventos
    ADD CONSTRAINT eventos_pkey PRIMARY KEY (id_evento);


--
-- TOC entry 5109 (class 2606 OID 33643)
-- Name: fondos fondos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fondos
    ADD CONSTRAINT fondos_pkey PRIMARY KEY (id_fondo);


--
-- TOC entry 5137 (class 2606 OID 33645)
-- Name: historial_inscrito historial_inscrito_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.historial_inscrito
    ADD CONSTRAINT historial_inscrito_pkey PRIMARY KEY (id_historial);


--
-- TOC entry 5127 (class 2606 OID 33647)
-- Name: inscripciones_catequesis inscripciones_catequesis_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inscripciones_catequesis
    ADD CONSTRAINT inscripciones_catequesis_pkey PRIMARY KEY (id_inscripcion);


--
-- TOC entry 5111 (class 2606 OID 33649)
-- Name: inscritos_catequesis inscritos_catequesis_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inscritos_catequesis
    ADD CONSTRAINT inscritos_catequesis_pkey PRIMARY KEY (id_inscrito);


--
-- TOC entry 5123 (class 2606 OID 33651)
-- Name: intenciones_misa intenciones_misa_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.intenciones_misa
    ADD CONSTRAINT intenciones_misa_pkey PRIMARY KEY (id_intencion);


--
-- TOC entry 5113 (class 2606 OID 33653)
-- Name: movimientos_financieros movimientos_financieros_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos_financieros
    ADD CONSTRAINT movimientos_financieros_pkey PRIMARY KEY (id_movimiento);


--
-- TOC entry 5141 (class 2606 OID 33655)
-- Name: notificaciones notificaciones_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notificaciones
    ADD CONSTRAINT notificaciones_pkey PRIMARY KEY (id_notificacion);


--
-- TOC entry 5117 (class 2606 OID 33657)
-- Name: persona persona_cedula_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.persona
    ADD CONSTRAINT persona_cedula_key UNIQUE (cedula);


--
-- TOC entry 5119 (class 2606 OID 33659)
-- Name: persona persona_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.persona
    ADD CONSTRAINT persona_pkey PRIMARY KEY (id_persona);


--
-- TOC entry 5121 (class 2606 OID 33661)
-- Name: solicitudes_sacramento solicitudes_sacramento_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solicitudes_sacramento
    ADD CONSTRAINT solicitudes_sacramento_pkey PRIMARY KEY (id_solicitud);


--
-- TOC entry 5145 (class 2606 OID 33663)
-- Name: usuarios usuarios_correo_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_correo_key UNIQUE (correo);


--
-- TOC entry 5147 (class 2606 OID 33665)
-- Name: usuarios usuarios_id_persona_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_id_persona_key UNIQUE (id_persona);


--
-- TOC entry 5149 (class 2606 OID 33667)
-- Name: usuarios usuarios_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_pkey PRIMARY KEY (id_usuario);


--
-- TOC entry 5138 (class 1259 OID 33668)
-- Name: idx_notificaciones_pendientes; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_notificaciones_pendientes ON public.notificaciones USING btree (id_usuario, leida);


--
-- TOC entry 5139 (class 1259 OID 33669)
-- Name: idx_notificaciones_usuario; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_notificaciones_usuario ON public.notificaciones USING btree (id_usuario);


--
-- TOC entry 5195 (class 2620 OID 33670)
-- Name: movimientos_financieros trg_actualizar_saldo_fondo; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_actualizar_saldo_fondo AFTER INSERT OR DELETE OR UPDATE ON public.movimientos_financieros FOR EACH ROW EXECUTE FUNCTION public.fn_actualizar_saldo_fondo();


--
-- TOC entry 5200 (class 2620 OID 33671)
-- Name: donaciones trg_auditoria_donaciones; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_auditoria_donaciones AFTER INSERT OR DELETE OR UPDATE ON public.donaciones FOR EACH ROW EXECUTE FUNCTION public.fn_registrar_auditoria();


--
-- TOC entry 5202 (class 2620 OID 33672)
-- Name: inscripciones_catequesis trg_auditoria_inscripciones; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_auditoria_inscripciones AFTER INSERT OR DELETE OR UPDATE ON public.inscripciones_catequesis FOR EACH ROW EXECUTE FUNCTION public.fn_registrar_auditoria();


--
-- TOC entry 5196 (class 2620 OID 33673)
-- Name: movimientos_financieros trg_auditoria_movimientos; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_auditoria_movimientos AFTER INSERT OR DELETE OR UPDATE ON public.movimientos_financieros FOR EACH ROW EXECUTE FUNCTION public.fn_registrar_auditoria();


--
-- TOC entry 5197 (class 2620 OID 33674)
-- Name: solicitudes_sacramento trg_auditoria_solicitudes_sacramento; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_auditoria_solicitudes_sacramento AFTER INSERT OR DELETE OR UPDATE ON public.solicitudes_sacramento FOR EACH ROW EXECUTE FUNCTION public.fn_registrar_auditoria();


--
-- TOC entry 5204 (class 2620 OID 33675)
-- Name: usuarios trg_auditoria_usuarios; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_auditoria_usuarios AFTER INSERT OR DELETE OR UPDATE ON public.usuarios FOR EACH ROW EXECUTE FUNCTION public.fn_registrar_auditoria();


--
-- TOC entry 5198 (class 2620 OID 33676)
-- Name: solicitudes_sacramento trg_crear_evento_misa; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_crear_evento_misa AFTER UPDATE ON public.solicitudes_sacramento FOR EACH ROW EXECUTE FUNCTION public.fn_crear_evento_misa();


--
-- TOC entry 5203 (class 2620 OID 33677)
-- Name: inscripciones_catequesis trg_crear_inscrito_al_aprobar; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_crear_inscrito_al_aprobar AFTER UPDATE ON public.inscripciones_catequesis FOR EACH ROW EXECUTE FUNCTION public.fn_crear_inscrito_al_aprobar();


--
-- TOC entry 5192 (class 2620 OID 33678)
-- Name: comunicados trg_fecha_publicacion_comunicado; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_fecha_publicacion_comunicado BEFORE INSERT OR UPDATE ON public.comunicados FOR EACH ROW EXECUTE FUNCTION public.fn_fecha_publicacion_comunicado();


--
-- TOC entry 5191 (class 2620 OID 33679)
-- Name: actas trg_generar_numero_acta; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_generar_numero_acta BEFORE INSERT ON public.actas FOR EACH ROW EXECUTE FUNCTION public.fn_generar_numero_acta();


--
-- TOC entry 5201 (class 2620 OID 33680)
-- Name: donaciones trg_registrar_movimiento_donacion; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_registrar_movimiento_donacion AFTER UPDATE ON public.donaciones FOR EACH ROW EXECUTE FUNCTION public.fn_registrar_movimiento_donacion();


--
-- TOC entry 5193 (class 2620 OID 33681)
-- Name: inscritos_catequesis trg_registrar_movimiento_inscripcion; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_registrar_movimiento_inscripcion AFTER INSERT ON public.inscritos_catequesis FOR EACH ROW EXECUTE FUNCTION public.fn_registrar_movimiento_inscripcion();


--
-- TOC entry 5194 (class 2620 OID 33682)
-- Name: inscritos_catequesis trg_validar_catequista; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_validar_catequista BEFORE INSERT OR UPDATE ON public.inscritos_catequesis FOR EACH ROW EXECUTE FUNCTION public.fn_validar_catequista();


--
-- TOC entry 5199 (class 2620 OID 33683)
-- Name: solicitudes_sacramento trg_validar_solicitud_duplicada; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_validar_solicitud_duplicada BEFORE INSERT ON public.solicitudes_sacramento FOR EACH ROW EXECUTE FUNCTION public.fn_validar_solicitud_duplicada();


--
-- TOC entry 5150 (class 2606 OID 33684)
-- Name: actas actas_creado_por_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.actas
    ADD CONSTRAINT actas_creado_por_fkey FOREIGN KEY (creado_por) REFERENCES public.usuarios(id_usuario);


--
-- TOC entry 5151 (class 2606 OID 33689)
-- Name: actas actas_id_capilla_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.actas
    ADD CONSTRAINT actas_id_capilla_fkey FOREIGN KEY (id_capilla) REFERENCES public.capillas(id_capilla);


--
-- TOC entry 5188 (class 2606 OID 33694)
-- Name: auditoria auditoria_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.auditoria
    ADD CONSTRAINT auditoria_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuarios(id_usuario);


--
-- TOC entry 5180 (class 2606 OID 33699)
-- Name: beneficiarios_solicitud beneficiarios_solicitud_id_persona_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.beneficiarios_solicitud
    ADD CONSTRAINT beneficiarios_solicitud_id_persona_fkey FOREIGN KEY (id_persona) REFERENCES public.persona(id_persona);


--
-- TOC entry 5181 (class 2606 OID 33704)
-- Name: beneficiarios_solicitud beneficiarios_solicitud_id_solicitud_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.beneficiarios_solicitud
    ADD CONSTRAINT beneficiarios_solicitud_id_solicitud_fkey FOREIGN KEY (id_solicitud) REFERENCES public.solicitudes_sacramento(id_solicitud);


--
-- TOC entry 5182 (class 2606 OID 33709)
-- Name: certificados certificados_id_capilla_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.certificados
    ADD CONSTRAINT certificados_id_capilla_fkey FOREIGN KEY (id_capilla) REFERENCES public.capillas(id_capilla);


--
-- TOC entry 5183 (class 2606 OID 33714)
-- Name: certificados certificados_id_persona_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.certificados
    ADD CONSTRAINT certificados_id_persona_fkey FOREIGN KEY (id_persona) REFERENCES public.persona(id_persona);


--
-- TOC entry 5184 (class 2606 OID 33719)
-- Name: cierres_mes cierres_mes_generado_por_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cierres_mes
    ADD CONSTRAINT cierres_mes_generado_por_fkey FOREIGN KEY (generado_por) REFERENCES public.usuarios(id_usuario);


--
-- TOC entry 5185 (class 2606 OID 33724)
-- Name: cierres_mes cierres_mes_id_capilla_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cierres_mes
    ADD CONSTRAINT cierres_mes_id_capilla_fkey FOREIGN KEY (id_capilla) REFERENCES public.capillas(id_capilla);


--
-- TOC entry 5152 (class 2606 OID 33729)
-- Name: comunicados comunicados_creado_por_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.comunicados
    ADD CONSTRAINT comunicados_creado_por_fkey FOREIGN KEY (creado_por) REFERENCES public.usuarios(id_usuario);


--
-- TOC entry 5153 (class 2606 OID 33734)
-- Name: comunicados comunicados_id_capilla_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.comunicados
    ADD CONSTRAINT comunicados_id_capilla_fkey FOREIGN KEY (id_capilla) REFERENCES public.capillas(id_capilla);


--
-- TOC entry 5166 (class 2606 OID 33739)
-- Name: documentos documentos_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.documentos
    ADD CONSTRAINT documentos_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuarios(id_usuario);


--
-- TOC entry 5172 (class 2606 OID 33744)
-- Name: donaciones donaciones_id_capilla_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.donaciones
    ADD CONSTRAINT donaciones_id_capilla_fkey FOREIGN KEY (id_capilla) REFERENCES public.capillas(id_capilla);


--
-- TOC entry 5173 (class 2606 OID 33749)
-- Name: donaciones donaciones_id_documento_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.donaciones
    ADD CONSTRAINT donaciones_id_documento_fkey FOREIGN KEY (id_documento) REFERENCES public.documentos(id_documento);


--
-- TOC entry 5174 (class 2606 OID 33754)
-- Name: donaciones donaciones_id_fondo_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.donaciones
    ADD CONSTRAINT donaciones_id_fondo_fkey FOREIGN KEY (id_fondo) REFERENCES public.fondos(id_fondo);


--
-- TOC entry 5175 (class 2606 OID 33759)
-- Name: donaciones donaciones_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.donaciones
    ADD CONSTRAINT donaciones_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuarios(id_usuario);


--
-- TOC entry 5154 (class 2606 OID 33764)
-- Name: eucaristias eucaristias_id_capilla_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.eucaristias
    ADD CONSTRAINT eucaristias_id_capilla_fkey FOREIGN KEY (id_capilla) REFERENCES public.capillas(id_capilla);


--
-- TOC entry 5155 (class 2606 OID 33769)
-- Name: eucaristias eucaristias_id_evento_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.eucaristias
    ADD CONSTRAINT eucaristias_id_evento_fkey FOREIGN KEY (id_evento) REFERENCES public.eventos(id_evento) ON DELETE CASCADE;


--
-- TOC entry 5156 (class 2606 OID 33774)
-- Name: eucaristias eucaristias_id_sacerdote_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.eucaristias
    ADD CONSTRAINT eucaristias_id_sacerdote_fkey FOREIGN KEY (id_sacerdote) REFERENCES public.usuarios(id_usuario);


--
-- TOC entry 5157 (class 2606 OID 33779)
-- Name: eucaristias eucaristias_id_solicitud_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.eucaristias
    ADD CONSTRAINT eucaristias_id_solicitud_fkey FOREIGN KEY (id_solicitud) REFERENCES public.solicitudes_sacramento(id_solicitud) ON DELETE CASCADE;


--
-- TOC entry 5158 (class 2606 OID 33784)
-- Name: eventos eventos_creado_por_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.eventos
    ADD CONSTRAINT eventos_creado_por_fkey FOREIGN KEY (creado_por) REFERENCES public.usuarios(id_usuario);


--
-- TOC entry 5159 (class 2606 OID 33789)
-- Name: eventos eventos_id_capilla_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.eventos
    ADD CONSTRAINT eventos_id_capilla_fkey FOREIGN KEY (id_capilla) REFERENCES public.capillas(id_capilla);


--
-- TOC entry 5160 (class 2606 OID 33794)
-- Name: fondos fondos_id_capilla_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fondos
    ADD CONSTRAINT fondos_id_capilla_fkey FOREIGN KEY (id_capilla) REFERENCES public.capillas(id_capilla);


--
-- TOC entry 5186 (class 2606 OID 33799)
-- Name: historial_inscrito historial_inscrito_id_inscrito_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.historial_inscrito
    ADD CONSTRAINT historial_inscrito_id_inscrito_fkey FOREIGN KEY (id_inscrito) REFERENCES public.inscritos_catequesis(id_inscrito) ON DELETE CASCADE;


--
-- TOC entry 5176 (class 2606 OID 33804)
-- Name: inscripciones_catequesis inscripciones_catequesis_id_capilla_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inscripciones_catequesis
    ADD CONSTRAINT inscripciones_catequesis_id_capilla_fkey FOREIGN KEY (id_capilla) REFERENCES public.capillas(id_capilla);


--
-- TOC entry 5177 (class 2606 OID 33809)
-- Name: inscripciones_catequesis inscripciones_catequesis_id_documento_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inscripciones_catequesis
    ADD CONSTRAINT inscripciones_catequesis_id_documento_fkey FOREIGN KEY (id_documento) REFERENCES public.documentos(id_documento);


--
-- TOC entry 5178 (class 2606 OID 33814)
-- Name: inscripciones_catequesis inscripciones_catequesis_id_laico_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inscripciones_catequesis
    ADD CONSTRAINT inscripciones_catequesis_id_laico_fkey FOREIGN KEY (id_laico) REFERENCES public.usuarios(id_usuario);


--
-- TOC entry 5179 (class 2606 OID 33819)
-- Name: inscripciones_catequesis inscripciones_catequesis_id_revisor_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inscripciones_catequesis
    ADD CONSTRAINT inscripciones_catequesis_id_revisor_fkey FOREIGN KEY (id_revisor) REFERENCES public.usuarios(id_usuario);


--
-- TOC entry 5161 (class 2606 OID 33824)
-- Name: inscritos_catequesis inscritos_catequesis_id_capilla_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inscritos_catequesis
    ADD CONSTRAINT inscritos_catequesis_id_capilla_fkey FOREIGN KEY (id_capilla) REFERENCES public.capillas(id_capilla);


--
-- TOC entry 5162 (class 2606 OID 33829)
-- Name: inscritos_catequesis inscritos_catequesis_id_catequista_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inscritos_catequesis
    ADD CONSTRAINT inscritos_catequesis_id_catequista_fkey FOREIGN KEY (id_catequista) REFERENCES public.usuarios(id_usuario);


--
-- TOC entry 5163 (class 2606 OID 33834)
-- Name: inscritos_catequesis inscritos_catequesis_id_inscripcion_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inscritos_catequesis
    ADD CONSTRAINT inscritos_catequesis_id_inscripcion_fkey FOREIGN KEY (id_inscripcion) REFERENCES public.inscripciones_catequesis(id_inscripcion);


--
-- TOC entry 5170 (class 2606 OID 33839)
-- Name: intenciones_misa intenciones_misa_id_eucaristia_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.intenciones_misa
    ADD CONSTRAINT intenciones_misa_id_eucaristia_fkey FOREIGN KEY (id_eucaristia) REFERENCES public.eucaristias(id_eucaristia);


--
-- TOC entry 5171 (class 2606 OID 33844)
-- Name: intenciones_misa intenciones_misa_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.intenciones_misa
    ADD CONSTRAINT intenciones_misa_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuarios(id_usuario);


--
-- TOC entry 5164 (class 2606 OID 33849)
-- Name: movimientos_financieros movimientos_financieros_id_fondo_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos_financieros
    ADD CONSTRAINT movimientos_financieros_id_fondo_fkey FOREIGN KEY (id_fondo) REFERENCES public.fondos(id_fondo);


--
-- TOC entry 5165 (class 2606 OID 33854)
-- Name: movimientos_financieros movimientos_financieros_registrado_por_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.movimientos_financieros
    ADD CONSTRAINT movimientos_financieros_registrado_por_fkey FOREIGN KEY (registrado_por) REFERENCES public.usuarios(id_usuario);


--
-- TOC entry 5187 (class 2606 OID 33859)
-- Name: notificaciones notificaciones_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notificaciones
    ADD CONSTRAINT notificaciones_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuarios(id_usuario) ON DELETE CASCADE;


--
-- TOC entry 5167 (class 2606 OID 33864)
-- Name: solicitudes_sacramento solicitudes_sacramento_id_capilla_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solicitudes_sacramento
    ADD CONSTRAINT solicitudes_sacramento_id_capilla_fkey FOREIGN KEY (id_capilla) REFERENCES public.capillas(id_capilla);


--
-- TOC entry 5168 (class 2606 OID 33869)
-- Name: solicitudes_sacramento solicitudes_sacramento_id_documento_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solicitudes_sacramento
    ADD CONSTRAINT solicitudes_sacramento_id_documento_fkey FOREIGN KEY (id_documento) REFERENCES public.documentos(id_documento);


--
-- TOC entry 5169 (class 2606 OID 33874)
-- Name: solicitudes_sacramento solicitudes_sacramento_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solicitudes_sacramento
    ADD CONSTRAINT solicitudes_sacramento_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuarios(id_usuario);


--
-- TOC entry 5189 (class 2606 OID 33879)
-- Name: usuarios usuarios_id_capilla_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_id_capilla_fkey FOREIGN KEY (id_capilla) REFERENCES public.capillas(id_capilla);


--
-- TOC entry 5190 (class 2606 OID 33884)
-- Name: usuarios usuarios_id_persona_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_id_persona_fkey FOREIGN KEY (id_persona) REFERENCES public.persona(id_persona);


-- Completed on 2026-10-24 23:06:40

--
-- PostgreSQL database dump complete
--

\unrestrict uGanvvTd90UWxFVzpo8uyrarfFOhOqT4Ca4hDpuUNuq7jUsnYEc6KJBd85bcIO9

