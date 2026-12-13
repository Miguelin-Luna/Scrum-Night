extends Node
## Controla la partida, el orden del contenido y el guardado de respuestas.

signal caso_presentado(caso: CaseResource, indice: int, total: int)
signal partida_completada(resultado: AssessmentResult)
signal error_de_flujo(mensaje: String)

const PANEL_DECISION: PackedScene = preload("res://scenes/ui/decision_panel.tscn")
const CARPETA_SITUACIONES: String = "res://resources/situations"

var almacenamiento: SessionStorage = SessionStorage.new()
var partida: MatchSession
var situaciones: Array[SituationResource] = []
var casos_ordenados: Array[CaseResource] = []
var indice_caso: int = 0
var _panel: DecisionPanel

func _ready() -> void:
	conectar_panel(get_node("../Interfaz/DecisionPanel") as DecisionPanel)
	var error := iniciar_partida()
	if error != OK:
		error_de_flujo.emit("No se pudo iniciar la partida (%s)." % error)

## Descubre los JSON de situaciones, valida y ordena sus casos antes de iniciar.
func iniciar_partida() -> Error:
	var error_carga := _cargar_situaciones()
	if error_carga != OK:
		return error_carga
	if situaciones.size() != 3:
		error_de_flujo.emit("Se requieren exactamente tres situaciones; se encontraron %d." % situaciones.size())
		return ERR_INVALID_DATA
	casos_ordenados.clear()
	for situacion in situaciones:
		var casos := situacion.casos.duplicate()
		casos.sort_custom(func(a: CaseResource, b: CaseResource) -> bool: return a.orden < b.orden)
		casos_ordenados.append_array(casos)
	if casos_ordenados.is_empty():
		return ERR_INVALID_DATA
	partida = MatchSession.crear_nueva()
	partida.estado = "en_progreso"
	var error_guardado := almacenamiento.guardar_partida(partida)
	if error_guardado != OK:
		error_de_flujo.emit("No se pudo crear el archivo de partida (%s)." % error_guardado)
		return error_guardado
	indice_caso = 0
	if _panel != null:
		_presentar_caso_actual()
	return OK

## Conecta el panel de decisión de la escena a este controlador.
func conectar_panel(panel: DecisionPanel) -> void:
	_panel = panel
	_panel.eleccion_confirmada.connect(_registrar_respuesta)
	_panel.caso_confirmado.connect(_avanzar_caso)
	if partida != null and partida.estado == "en_progreso":
		_presentar_caso_actual()

func _cargar_situaciones() -> Error:
	situaciones.clear()
	var dir := DirAccess.open(CARPETA_SITUACIONES)
	if dir == null:
		error_de_flujo.emit("No se pudo abrir %s." % CARPETA_SITUACIONES)
		return ERR_CANT_OPEN
	var nombres := PackedStringArray()
	dir.list_dir_begin()
	var nombre := dir.get_next()
	while not nombre.is_empty():
		if not dir.current_is_dir() and nombre.ends_with(".json"):
			nombres.append(nombre)
		nombre = dir.get_next()
	dir.list_dir_end()
	nombres.sort()
	for nombre_archivo in nombres:
		var parser := JSON.new()
		var archivo := FileAccess.open(CARPETA_SITUACIONES.path_join(nombre_archivo), FileAccess.READ)
		if archivo == null:
			return FileAccess.get_open_error()
		var parse_error := parser.parse(archivo.get_as_text())
		archivo.close()
		if parse_error != OK or not parser.data is Dictionary:
			error_de_flujo.emit("JSON inválido en %s." % nombre_archivo)
			return ERR_PARSE_ERROR
		var situacion := _situacion_desde_diccionario(parser.data)
		var errores := situacion.validar()
		if not errores.is_empty():
			error_de_flujo.emit("%s: %s" % [nombre_archivo, "; ".join(errores)])
			return ERR_INVALID_DATA
		situaciones.append(situacion)
	situaciones.sort_custom(func(a: SituationResource, b: SituationResource) -> bool: return a.orden < b.orden)
	return OK

func _situacion_desde_diccionario(datos: Dictionary) -> SituationResource:
	var situacion := SituationResource.new()
	situacion.schema_version = str(datos.get("schema_version", ""))
	situacion.id_situacion = str(datos.get("id_situacion", ""))
	situacion.nombre = str(datos.get("nombre", ""))
	situacion.descripcion = str(datos.get("descripcion", ""))
	situacion.orden = int(datos.get("orden", 0))
	var escenario: Variant = datos.get("escenario")
	if escenario is Dictionary:
		situacion.escenario = escenario
	var lista: Variant = datos.get("casos", [])
	if lista is Array:
		for caso_datos in lista:
			if caso_datos is Dictionary:
				situacion.casos.append(_caso_desde_diccionario(caso_datos))
	return situacion

func _caso_desde_diccionario(datos: Dictionary) -> CaseResource:
	var caso := CaseResource.new()
	caso.id_caso = str(datos.get("id_caso", ""))
	caso.etapa = str(datos.get("etapa", ""))
	caso.orden = int(datos.get("orden", 0))
	caso.enunciado = str(datos.get("enunciado", ""))
	caso.dimension = str(datos.get("dimension", ""))
	caso.id_responsabilidad = str(datos.get("id_responsabilidad", ""))
	caso.responsabilidad_evaluada = str(datos.get("responsabilidad_evaluada", ""))
	caso.escenario_id = str(datos.get("escenario_id", "")) if datos.get("escenario_id") != null else ""
	caso.justificacion_requerida = bool(datos.get("justificacion_requerida", false))
	var alternativas: Variant = datos.get("alternativas", [])
	if alternativas is Array:
		for alternativa_datos in alternativas:
			if alternativa_datos is Dictionary:
				caso.alternativas.append(_alternativa_desde_diccionario(alternativa_datos))
	return caso

func _alternativa_desde_diccionario(datos: Dictionary) -> AlternativeResource:
	var alternativa := AlternativeResource.new()
	alternativa.id_alternativa = str(datos.get("id_alternativa", ""))
	alternativa.texto = str(datos.get("texto", ""))
	alternativa.adecuacion = str(datos.get("adecuacion", ""))
	var feedback: Variant = datos.get("retroalimentacion")
	if feedback is Dictionary:
		var recurso := FeedbackResource.new()
		recurso.consecuencia = str(feedback.get("consecuencia", ""))
		recurso.explicacion = str(feedback.get("explicacion", ""))
		alternativa.retroalimentacion = recurso
	return alternativa

func _presentar_caso_actual() -> void:
	if _panel == null or indice_caso >= casos_ordenados.size():
		return
	var caso := casos_ordenados[indice_caso]
	_panel.mostrar_caso(caso)
	caso_presentado.emit(caso, indice_caso + 1, casos_ordenados.size())

func _registrar_respuesta(alternativa: AlternativeResource, justificacion: String) -> void:
	if partida == null or indice_caso >= casos_ordenados.size():
		return
	var caso := casos_ordenados[indice_caso]
	if not caso.alternativas.has(alternativa):
		error_de_flujo.emit("La alternativa no pertenece al caso actual.")
		return
	var respuesta := PlayerResponse.new()
	respuesta.id_respuesta = "%s-r%d" % [partida.id_partida, partida.respuestas.size() + 1]
	respuesta.id_partida = partida.id_partida
	respuesta.id_caso = caso.id_caso
	respuesta.id_alternativa = alternativa.id_alternativa
	respuesta.momento_confirmacion = Time.get_datetime_string_from_system(true, true)
	respuesta.justificacion = justificacion
	var error := almacenamiento.guardar_respuesta(respuesta)
	if error != OK:
		error_de_flujo.emit("No se pudo guardar la respuesta (%s)." % error)
		return
	partida.respuestas.append(respuesta)
	if _panel != null:
		_panel.mostrar_retroalimentacion(alternativa.retroalimentacion)

func _avanzar_caso() -> void:
	indice_caso += 1
	if indice_caso >= casos_ordenados.size():
		_finalizar_partida()
	else:
		_presentar_caso_actual()

func _finalizar_partida() -> void:
	var resultado := AssessmentResult.new()
	resultado.id_resultado = "%s-resultado" % partida.id_partida
	resultado.fecha_calculo = Time.get_datetime_string_from_system(true, true)
	resultado.version_criterio = "pendiente-validacion"
	# No existe una rúbrica aprobada: el prototipo no calcula puntuaciones educativas.
	resultado.puntaje_pretest = 0.0
	resultado.puntaje_postest = 0.0
	partida.resultado = resultado
	partida.estado = "completada"
	partida.fecha_fin = resultado.fecha_calculo
	var error := almacenamiento.guardar_partida(partida)
	if error != OK:
		error_de_flujo.emit("No se pudo guardar el cierre de la partida (%s)." % error)
		return
	partida_completada.emit(resultado)
