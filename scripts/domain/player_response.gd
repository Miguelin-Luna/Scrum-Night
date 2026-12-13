class_name PlayerResponse
extends RefCounted
## Registro de una decisión confirmada por el jugador.

## Identificador único de la respuesta.
var id_respuesta: String = ""
## Identificador de la partida a la que pertenece.
var id_partida: String = ""
## Identificador del caso respondido.
var id_caso: String = ""
## Identificador de la alternativa elegida, que debe pertenecer al caso.
var id_alternativa: String = ""
## Momento de confirmación en formato ISO 8601.
var momento_confirmacion: String = ""
## Justificación libre; su obligatoriedad depende de etapa y regla validada.
var justificacion: String = ""

## Devuelve los campos serializables de esta decisión.
func a_diccionario() -> Dictionary:
	return {"id_respuesta": id_respuesta, "id_partida": id_partida, "id_caso": id_caso,
		"id_alternativa": id_alternativa, "momento_confirmacion": momento_confirmacion,
		"justificacion": justificacion}

## Reconstruye una respuesta desde un objeto JSON.
static func desde_diccionario(datos: Dictionary) -> PlayerResponse:
	var respuesta := PlayerResponse.new()
	respuesta.id_respuesta = str(datos.get("id_respuesta", ""))
	respuesta.id_partida = str(datos.get("id_partida", ""))
	respuesta.id_caso = str(datos.get("id_caso", ""))
	respuesta.id_alternativa = str(datos.get("id_alternativa", ""))
	respuesta.momento_confirmacion = str(datos.get("momento_confirmacion", ""))
	respuesta.justificacion = str(datos.get("justificacion", ""))
	return respuesta
