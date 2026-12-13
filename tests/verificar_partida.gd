extends SceneTree
## Verificación automatizada headless de contenido y persistencia local.

const SITUACIONES: String = "res://resources/situations"
const SituationResourceGDScript: GDScript = preload("res://scripts/domain/situation_resource.gd")
const CaseResourceGDScript: GDScript = preload("res://scripts/domain/case_resource.gd")
const AlternativeResourceGDScript: GDScript = preload("res://scripts/domain/alternative_resource.gd")
const FeedbackResourceGDScript: GDScript = preload("res://scripts/domain/feedback_resource.gd")
const MatchSessionGDScript: GDScript = preload("res://scripts/domain/match_session.gd")
const PlayerResponseGDScript: GDScript = preload("res://scripts/domain/player_response.gd")
const AssessmentResultGDScript: GDScript = preload("res://scripts/domain/assessment_result.gd")
const SessionStorageGDScript: GDScript = preload("res://scripts/persistence/session_storage.gd")

func _initialize() -> void:
	call_deferred("_ejecutar")

func _ejecutar() -> void:
	var errores := PackedStringArray()
	var archivos := _archivos_json()
	if archivos.size() != 3:
		errores.append("Se esperaban 3 situaciones JSON y se encontraron %d." % archivos.size())
	for ruta in archivos:
		var datos := _leer_json(ruta, errores)
		if datos.is_empty():
			continue
		if str(datos.get("schema_version", "")) != "1.0":
			errores.append("%s: schema_version debe ser 1.0." % ruta)
		var casos: Variant = datos.get("casos", [])
		if not casos is Array or casos.is_empty():
			errores.append("%s: se requiere al menos un caso." % ruta)
			continue
		for caso in casos:
			if not caso is Dictionary:
				errores.append("%s: entrada de caso inválida." % ruta)
				continue
			var dimension: Variant = caso.get("dimension", "")
			if not ["D1", "D2", "D3"].has(dimension):
				errores.append("%s/%s: dimension inválida (debe ser D1, D2 o D3)." % [ruta, str(caso.get("id_caso", "?"))])
			var id_resp: Variant = caso.get("id_responsabilidad", "")
			if not _id_responsabilidad_valido(id_resp, dimension):
				errores.append("%s/%s: id_responsabilidad inválida para la dimensión %s." % [ruta, str(caso.get("id_caso", "?")), str(dimension)])
			var alternativas: Variant = caso.get("alternativas", [])
			if not alternativas is Array or alternativas.size() < 2:
				errores.append("%s/%s: requiere al menos dos alternativas." % [ruta, str(caso.get("id_caso", "?"))])
				continue
			for alternativa in alternativas:
				if not alternativa is Dictionary or not alternativa.get("retroalimentacion") is Dictionary:
					errores.append("%s: alternativa sin retroalimentación." % ruta)
					continue
				var feedback: Dictionary = alternativa["retroalimentacion"]
				if str(feedback.get("consecuencia", "")).strip_edges().is_empty() or str(feedback.get("explicacion", "")).strip_edges().is_empty():
					errores.append("%s: retroalimentación incompleta." % ruta)
	_verificar_persistencia(errores)
	if errores.is_empty():
		print("OK: tres situaciones, alternativas con retroalimentación y persistencia verificados.")
		quit(0)
	for error in errores:
		push_error(error)
	quit(1)

func _archivos_json() -> PackedStringArray:
	var salida := PackedStringArray()
	var dir := DirAccess.open(SITUACIONES)
	if dir == null:
		return salida
	dir.list_dir_begin()
	var nombre := dir.get_next()
	while not nombre.is_empty():
		if not dir.current_is_dir() and nombre.ends_with(".json"):
			salida.append(SITUACIONES.path_join(nombre))
		nombre = dir.get_next()
	dir.list_dir_end()
	salida.sort()
	return salida

func _leer_json(ruta: String, errores: PackedStringArray) -> Dictionary:
	var archivo := FileAccess.open(ruta, FileAccess.READ)
	if archivo == null:
		errores.append("No se pudo abrir %s." % ruta)
		return {}
	var parser := JSON.new()
	var error := parser.parse(archivo.get_as_text())
	archivo.close()
	if error != OK or not parser.data is Dictionary:
		errores.append("JSON inválido: %s." % ruta)
		return {}
	return parser.data

func _verificar_persistencia(errores: PackedStringArray) -> void:
	var almacenamiento: Variant = SessionStorage.new()
	var partida: Variant = MatchSession.new()
	partida.id_partida = "verificacion-%d" % int(Time.get_unix_time_from_system())
	partida.fecha_inicio = Time.get_datetime_string_from_system(true, true)
	partida.estado = "en_progreso"
	var error_guardado: Variant = almacenamiento.guardar_partida(partida)
	if error_guardado != OK:
		errores.append("No se pudo crear la partida de verificación (%s)." % error_guardado)
		return
	var respuesta: Variant = PlayerResponse.new()
	respuesta.id_respuesta = "%s-r1" % partida.id_partida
	respuesta.id_partida = partida.id_partida
	respuesta.id_caso = "caso-prueba"
	respuesta.id_alternativa = "alternativa-prueba"
	respuesta.momento_confirmacion = Time.get_datetime_string_from_system(true, true)
	var error_respuesta: Variant = almacenamiento.guardar_respuesta(respuesta)
	if error_respuesta != OK:
		errores.append("No se pudo guardar la respuesta de prueba (%s)." % error_respuesta)
		return
	var recuperada: Variant = almacenamiento.cargar_partida(partida.id_partida)
	if recuperada == null or recuperada.respuestas.size() != 1:
		errores.append("La respuesta guardada no se recuperó correctamente.")
	elif recuperada.respuestas[0].id_alternativa != respuesta.id_alternativa:
		errores.append("La alternativa recuperada no coincide con la guardada.")

## Comprueba que id_responsabilidad tenga formato D[1-3].[1-4] y sea consistente con dimension.
func _id_responsabilidad_valido(id_resp: Variant, dim: Variant) -> bool:
	if id_resp == null or dim == null:
		return false
	var id_str := str(id_resp)
	var dim_str := str(dim)
	if id_str.strip_edges().is_empty():
		return false
	var regex := RegEx.new()
	regex.compile("^D[1-3]\\.[1-4]$")
	if not regex.search(id_str):
		return false
	var prefijo := id_str.get_slice(".", 0)
	return prefijo == dim_str
