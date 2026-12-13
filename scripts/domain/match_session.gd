class_name MatchSession
extends RefCounted
## Estado mutable de una partida individual de ScrumNight.

## Código estable que identifica la partida, sin datos personales.
var id_partida: String = ""
## Instante de creación en formato ISO 8601.
var fecha_inicio: String = ""
## Instante de cierre; vacío mientras la partida siga abierta.
var fecha_fin: String = ""
## Estado actual: iniciada, en_progreso, incompleta o completada.
var estado: String = "iniciada"
## Respuestas confirmadas de esta partida.
var respuestas: Array[PlayerResponse] = []
## Resultado completo cuando se completa la partida.
var resultado: AssessmentResult

## Crea una partida con identificador e instante generados localmente.
static func crear_nueva() -> MatchSession:
	var partida := MatchSession.new()
	partida.id_partida = "partida-%s" % str(Time.get_unix_time_from_system())
	partida.fecha_inicio = Time.get_datetime_string_from_system(true, true)
	return partida

## Representa partida y datos anidados para guardarlos en JSON.
func a_diccionario() -> Dictionary:
	var respuestas_json: Array[Dictionary] = []
	for respuesta in respuestas:
		if respuesta != null:
			respuestas_json.append(respuesta.a_diccionario())
	return {"id_partida": id_partida, "fecha_inicio": fecha_inicio, "fecha_fin": fecha_fin,
		"estado": estado, "respuestas": respuestas_json,
		"resultado": resultado.a_diccionario() if resultado != null else null}

## Reconstruye una partida desde el objeto JSON previamente guardado.
static func desde_diccionario(datos: Dictionary) -> MatchSession:
	var partida := MatchSession.new()
	partida.id_partida = str(datos.get("id_partida", ""))
	partida.fecha_inicio = str(datos.get("fecha_inicio", ""))
	partida.fecha_fin = str(datos.get("fecha_fin", ""))
	partida.estado = str(datos.get("estado", "iniciada"))
	var lista: Variant = datos.get("respuestas", [])
	if lista is Array:
		for entrada in lista:
			if entrada is Dictionary:
				partida.respuestas.append(PlayerResponse.desde_diccionario(entrada))
	var datos_resultado: Variant = datos.get("resultado")
	if datos_resultado is Dictionary:
		partida.resultado = AssessmentResult.desde_diccionario(datos_resultado)
	return partida
