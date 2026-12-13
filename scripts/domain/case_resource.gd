class_name CaseResource
extends Resource
## Caso educativo independiente del diseño de las escenas.

## Identificador estable del caso.
@export var id_caso: String = ""
## Etapa para la que se presenta; esta plantilla cubre practica.
@export_enum("pretest", "practica", "postest") var etapa: String = "practica"
## Orden sugerido dentro de la situación.
@export var orden: int = 1
## Enunciado contextualizado que presenta el caso.
@export_multiline var enunciado: String = ""
## Dimensión de responsabilidad del Scrum Master: D1, D2 o D3.
@export var dimension: String = ""
## Identificador de responsabilidad específica: D1.1 a D3.4.
@export var id_responsabilidad: String = ""
## Identificador de la responsabilidad observada, sujeto a validación académica.
@export var responsabilidad_evaluada: String = ""
## Referencia al escenario de la situación, o vacío si no corresponde.
@export var escenario_id: String = ""
## Indica si se solicita justificación; en práctica su valor predeterminado es falso.
@export var justificacion_requerida: bool = false
## Alternativas disponibles para responder este caso.
@export var alternativas: Array[AlternativeResource] = []

## Dimensiones válidas según la clasificación funcional del proyecto.
const DIMENSIONES_VALIDAS: Array[String] = ["D1", "D2", "D3"]

## Valida los campos y las reglas mínimas de la plantilla.
func validar(ruta: String = "caso") -> PackedStringArray:
	var errores := PackedStringArray()
	if not _id_valido(id_caso):
		errores.append("%s.id_caso no cumple el patrón requerido." % ruta)
	if etapa != "practica":
		errores.append("%s.etapa debe ser practica para esta plantilla." % ruta)
	if orden <= 0:
		errores.append("%s.orden debe ser mayor que cero." % ruta)
	if enunciado.strip_edges().is_empty() or enunciado.length() > 4000:
		errores.append("%s.enunciado debe tener entre 1 y 4000 caracteres." % ruta)
	if not DIMENSIONES_VALIDAS.has(dimension):
		errores.append("%s.dimension debe ser una de: D1, D2, D3." % ruta)
	if not _id_responsabilidad_valido(id_responsabilidad, dimension):
		errores.append("%s.id_responsabilidad no es válida para la dimensión %s." % [ruta, dimension])
	if responsabilidad_evaluada.strip_edges().is_empty() or responsabilidad_evaluada.length() > 120:
		errores.append("%s.responsabilidad_evaluada debe tener entre 1 y 120 caracteres." % ruta)
	if alternativas.size() < 2:
		errores.append("%s.alternativas requiere al menos dos elementos." % ruta)
	var ids := {}
	for i in alternativas.size():
		var alternativa := alternativas[i]
		if alternativa == null:
			errores.append("%s.alternativas[%d] no puede ser null." % [ruta, i])
			continue
		if ids.has(alternativa.id_alternativa):
			errores.append("%s contiene id_alternativa duplicado: %s." % [ruta, alternativa.id_alternativa])
		ids[alternativa.id_alternativa] = true
		for error in alternativa.validar("%s.alternativas[%d]" % [ruta, i]):
			errores.append(error)
	return errores

## Serializa el caso en el formato documentado.
func a_diccionario() -> Dictionary:
	var alternativas_json: Array[Dictionary] = []
	for alternativa in alternativas:
		if alternativa != null:
			alternativas_json.append(alternativa.a_diccionario())
	return {"id_caso": id_caso, "etapa": etapa, "orden": orden, "enunciado": enunciado,
		"dimension": dimension, "id_responsabilidad": id_responsabilidad,
		"responsabilidad_evaluada": responsabilidad_evaluada,
		"escenario_id": escenario_id if not escenario_id.is_empty() else null,
		"justificacion_requerida": justificacion_requerida, "alternativas": alternativas_json}

## Comprueba que id_responsabilidad tenga formato D[1-3].[1-4] y sea consistente con dimension.
func _id_responsabilidad_valido(id_resp: String, dim: String) -> bool:
	if id_resp.strip_edges().is_empty():
		return false
	var regex := RegEx.new()
	regex.compile("^D[1-3]\\.[1-4]$")
	if not regex.search(id_resp):
		return false
	var prefijo := id_resp.get_slice(".", 0)
	return prefijo == dim

func _id_valido(valor: String) -> bool:
	if valor.length() < 2 or valor.length() > 64:
		return false
	var regex := RegEx.new()
	regex.compile("^[a-z0-9][a-z0-9_-]{1,63}$")
	return regex.search(valor) != null
