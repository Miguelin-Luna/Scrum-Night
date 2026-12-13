class_name FeedbackResource
extends Resource
## Contenido explicativo asociado a una alternativa de práctica.

## Consecuencia narrativa prevista al elegir la alternativa.
@export var consecuencia: String = ""
## Explicación educativa que acompaña la consecuencia.
@export var explicacion: String = ""

## Comprueba los campos obligatorios y sus límites según la plantilla.
func validar() -> PackedStringArray:
	var errores := PackedStringArray()
	if consecuencia.strip_edges().is_empty() or consecuencia.length() > 1500:
		errores.append("consecuencia debe tener entre 1 y 1500 caracteres.")
	if explicacion.strip_edges().is_empty() or explicacion.length() > 3000:
		errores.append("explicacion debe tener entre 1 y 3000 caracteres.")
	return errores

## Convierte el recurso a un diccionario serializable en JSON.
func a_diccionario() -> Dictionary:
	return {"consecuencia": consecuencia, "explicacion": explicacion}
