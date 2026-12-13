class_name SessionStorage
extends RefCounted
## Persistencia local de partidas y respuestas en archivos JSON bajo user://.

## Carpeta privada de datos guardados por Godot para este juego.
const DIRECTORIO_SESIONES: String = "user://sessions"

## Guarda una partida completa con sus respuestas usando escritura UTF-8.
func guardar_partida(partida: MatchSession) -> Error:
	if partida == null or partida.id_partida.strip_edges().is_empty():
		return ERR_INVALID_PARAMETER
	var error_dir := DirAccess.make_dir_recursive_absolute(DIRECTORIO_SESIONES)
	if error_dir != OK:
		return error_dir
	var ruta := _ruta_partida(partida.id_partida)
	var archivo := FileAccess.open(ruta, FileAccess.WRITE)
	if archivo == null:
		return FileAccess.get_open_error()
	archivo.store_string(JSON.stringify(partida.a_diccionario(), "\t"))
	var error_escritura := archivo.get_error()
	archivo.close()
	return error_escritura

## Carga una partida desde su archivo; retorna null si no existe o es inválido.
func cargar_partida(id_partida: String) -> MatchSession:
	if not _id_valido(id_partida):
		return null
	var ruta := _ruta_partida(id_partida)
	if not FileAccess.file_exists(ruta):
		return null
	var archivo := FileAccess.open(ruta, FileAccess.READ)
	if archivo == null:
		return null
	var parser := JSON.new()
	var error_json := parser.parse(archivo.get_as_text())
	archivo.close()
	if error_json != OK or not (parser.data is Dictionary):
		return null
	var partida := MatchSession.desde_diccionario(parser.data)
	if partida.id_partida != id_partida:
		return null
	return partida

## Guarda una respuesta y actualiza el archivo de su partida en una sola operación.
func guardar_respuesta(respuesta: PlayerResponse) -> Error:
	if respuesta == null or respuesta.id_partida.strip_edges().is_empty():
		return ERR_INVALID_PARAMETER
	var partida := cargar_partida(respuesta.id_partida)
	if partida == null:
		return ERR_FILE_NOT_FOUND
	if respuesta.id_respuesta.strip_edges().is_empty() or respuesta.id_caso.strip_edges().is_empty() or respuesta.id_alternativa.strip_edges().is_empty():
		return ERR_INVALID_DATA
	for existente in partida.respuestas:
		if existente.id_respuesta == respuesta.id_respuesta:
			return ERR_ALREADY_EXISTS
	partida.respuestas.append(respuesta)
	return guardar_partida(partida)

## Enumera identificadores de las partidas guardadas.
func listar_partidas() -> PackedStringArray:
	var resultado := PackedStringArray()
	var directorio := DirAccess.open(DIRECTORIO_SESIONES)
	if directorio == null:
		return resultado
	directorio.list_dir_begin()
	var nombre := directorio.get_next()
	while not nombre.is_empty():
		if not directorio.current_is_dir() and nombre.ends_with(".json"):
			resultado.append(nombre.trim_suffix(".json"))
		nombre = directorio.get_next()
	directorio.list_dir_end()
	return resultado

func _ruta_partida(id_partida: String) -> String:
	return "%s/%s.json" % [DIRECTORIO_SESIONES, id_partida]

func _id_valido(valor: String) -> bool:
	if valor.length() < 2 or valor.length() > 64:
		return false
	var regex := RegEx.new()
	regex.compile("^[a-z0-9][a-z0-9_-]{1,63}$")
	return regex.search(valor) != null
