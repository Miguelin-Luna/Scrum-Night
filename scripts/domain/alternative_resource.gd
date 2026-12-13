class_name AlternativeResource
extends Resource
## Intervención predefinida que puede seleccionar el jugador en un caso.

## Identificador estable de esta alternativa dentro del caso.
@export var id_alternativa: String = ""
## Texto visible de la intervención.
@export_multiline var texto: String = ""
## Etiqueta opaca cuyo significado define la rúbrica configurada.
@export var adecuacion: String = ""
## Devolución asociada; obligatoria en los casos de práctica.
@export var retroalimentacion: FeedbackResource

## Comprueba identificador, texto, adecuación y retroalimentación.
func validar(ruta: String = "alternativa") -> PackedStringArray:
	var errores := PackedStringArray()
	if not _id_valido(id_alternativa):
		errores.append("%s.id_alternativa no cumple el patrón requerido." % ruta)
	if texto.strip_edges().is_empty() or texto.length() > 1000:
		errores.append("%s.texto debe tener entre 1 y 1000 caracteres." % ruta)
	if adecuacion.strip_edges().is_empty():
		errores.append("%s.adecuacion no puede estar vacía." % ruta)
	if retroalimentacion == null:
		errores.append("%s.retroalimentacion es obligatoria en práctica." % ruta)
	else:
		for error in retroalimentacion.validar():
			errores.append("%s.retroalimentacion.%s" % [ruta, error])
	return errores

## Produce la estructura JSON definida para una alternativa.
func a_diccionario() -> Dictionary:
	return {"id_alternativa": id_alternativa, "texto": texto, "adecuacion": adecuacion,
		"retroalimentacion": retroalimentacion.a_diccionario() if retroalimentacion != null else null}

func _id_valido(valor: String) -> bool:
	if valor.length() < 2 or valor.length() > 64:
		return false
	var regex := RegEx.new()
	regex.compile("^[a-z0-9][a-z0-9_-]{1,63}$")
	return regex.search(valor) != null
