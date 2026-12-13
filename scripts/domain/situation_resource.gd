class_name SituationResource
extends Resource
## Paquete de contenido para una situación educativa extensible.

## Versión del contrato de datos.
@export var schema_version: String = "1.0"
## Identificador estable y único de la situación.
@export var id_situacion: String = ""
## Nombre visible, de hasta 120 caracteres.
@export var nombre: String = ""
## Descripción de hasta 2000 caracteres.
@export_multiline var descripcion: String = ""
## Orden sugerido de presentación, mayor que cero.
@export var orden: int = 1
## Casos de práctica incluidos en la situación.
@export var casos: Array[CaseResource] = []
## Datos opcionales de escenario; usa las claves del esquema documentado.
@export var escenario: Dictionary = {}

## Valida contenido, orden e identificadores dentro de la situación.
func validar() -> PackedStringArray:
	var errores := PackedStringArray()
	if schema_version != "1.0":
		errores.append("schema_version debe ser 1.0.")
	if not _id_valido(id_situacion):
		errores.append("id_situacion no cumple el patrón requerido.")
	if nombre.strip_edges().is_empty() or nombre.length() > 120:
		errores.append("nombre debe tener entre 1 y 120 caracteres.")
	if descripcion.strip_edges().is_empty() or descripcion.length() > 2000:
		errores.append("descripcion debe tener entre 1 y 2000 caracteres.")
	if orden <= 0:
		errores.append("orden debe ser mayor que cero.")
	if casos.is_empty():
		errores.append("casos debe contener al menos un elemento.")
	var ids_casos := {}
	var ordenes := {}
	for i in casos.size():
		var caso := casos[i]
		if caso == null:
			errores.append("casos[%d] no puede ser null." % i)
			continue
		if ids_casos.has(caso.id_caso):
			errores.append("id_caso duplicado: %s." % caso.id_caso)
		ids_casos[caso.id_caso] = true
		if ordenes.has(caso.orden):
			errores.append("orden de caso duplicado: %d." % caso.orden)
		ordenes[caso.orden] = true
		for error in caso.validar("casos[%d]" % i):
			errores.append(error)
	if not escenario.is_empty():
		errores.append_array(_validar_escenario())
	return errores

## Convierte situación y objetos anidados al esquema JSON documentado.
func a_diccionario() -> Dictionary:
	var casos_json: Array[Dictionary] = []
	for caso in casos:
		if caso != null:
			casos_json.append(caso.a_diccionario())
	return {"schema_version": schema_version, "id_situacion": id_situacion, "nombre": nombre,
		"descripcion": descripcion, "orden": orden,
		"escenario": escenario if not escenario.is_empty() else null, "casos": casos_json}

func _validar_escenario() -> PackedStringArray:
	var errores := PackedStringArray()
	var campos := ["id_escenario", "descripcion", "definicion_de_terminado", "personajes", "trabajos"]
	for campo in campos:
		if not escenario.has(campo):
			errores.append("escenario.%s es obligatorio." % campo)
	if escenario.has("id_escenario") and (typeof(escenario["id_escenario"]) != TYPE_STRING or not _id_valido(str(escenario["id_escenario"]))):
		errores.append("escenario.id_escenario no es un identificador válido.")
	if escenario.has("descripcion") and (typeof(escenario["descripcion"]) != TYPE_STRING or str(escenario["descripcion"]).strip_edges().is_empty() or str(escenario["descripcion"]).length() > 2000):
		errores.append("escenario.descripcion no es válido.")
	if escenario.has("definicion_de_terminado") and (typeof(escenario["definicion_de_terminado"]) != TYPE_STRING or str(escenario["definicion_de_terminado"]).length() > 2000):
		errores.append("escenario.definicion_de_terminado no es válido.")
	for campo in ["personajes", "trabajos"]:
		if escenario.has(campo) and typeof(escenario[campo]) != TYPE_ARRAY:
			errores.append("escenario.%s debe ser un array." % campo)
	if escenario.has("personajes") and typeof(escenario["personajes"]) == TYPE_ARRAY:
		var ids_personajes := {}
		for i in escenario["personajes"].size():
			var personaje: Variant = escenario["personajes"][i]
			if typeof(personaje) != TYPE_DICTIONARY:
				errores.append("escenario.personajes[%d] debe ser objeto." % i)
				continue
			for clave in ["id_personaje", "rol_scrum", "mensaje"]:
				if not personaje.has(clave): errores.append("escenario.personajes[%d].%s es obligatorio." % [i, clave])
			if personaje.has("id_personaje"):
				var pid := str(personaje["id_personaje"])
				if not _id_valido(pid) or ids_personajes.has(pid): errores.append("id_personaje inválido o duplicado: %s." % pid)
				ids_personajes[pid] = true
			if personaje.has("rol_scrum") and not ["Product Owner", "Developers"].has(personaje["rol_scrum"]): errores.append("rol_scrum desconocido en personaje %d." % i)
	if escenario.has("trabajos") and typeof(escenario["trabajos"]) == TYPE_ARRAY:
		var ids_trabajos := {}
		for i in escenario["trabajos"].size():
			var trabajo: Variant = escenario["trabajos"][i]
			if typeof(trabajo) != TYPE_DICTIONARY:
				errores.append("escenario.trabajos[%d] debe ser objeto." % i)
				continue
			for clave in ["id_trabajo", "descripcion", "estado"]:
				if not trabajo.has(clave): errores.append("escenario.trabajos[%d].%s es obligatorio." % [i, clave])
			if trabajo.has("id_trabajo"):
				var tid := str(trabajo["id_trabajo"])
				if not _id_valido(tid) or ids_trabajos.has(tid): errores.append("id_trabajo inválido o duplicado: %s." % tid)
				ids_trabajos[tid] = true
			if trabajo.has("estado") and not ["pendiente", "en_progreso", "terminado"].has(trabajo["estado"]): errores.append("estado de trabajo desconocido en índice %d." % i)
	if escenario.has("id_escenario"):
		for caso in casos:
			if caso != null and not caso.escenario_id.is_empty() and caso.escenario_id != str(escenario["id_escenario"]):
				errores.append("El escenario_id de %s no coincide con la situación." % caso.id_caso)
	return errores

func _id_valido(valor: String) -> bool:
	return valor.length() >= 2 and valor.length() <= 64 and valor.to_lower().match("[a-z0-9]*") and not valor.begins_with("-") and not valor.begins_with("_")
