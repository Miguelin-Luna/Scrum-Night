class_name AssessmentResult
extends RefCounted
## Resultado completo de una partida; no impone fórmula de puntuación.

## Identificador del resultado guardado.
var id_resultado: String = ""
## Instante de cálculo en formato ISO 8601.
var fecha_calculo: String = ""
## Puntaje resumido del pretest, definido por la rúbrica aprobada.
var puntaje_pretest: float = 0.0
## Puntaje resumido del postest, definido por la rúbrica aprobada.
var puntaje_postest: float = 0.0
## Versión del criterio aplicado para permitir trazabilidad.
var version_criterio: String = ""

## Devuelve los campos serializables del resultado.
func a_diccionario() -> Dictionary:
	return {"id_resultado": id_resultado, "fecha_calculo": fecha_calculo,
		"puntaje_pretest": puntaje_pretest, "puntaje_postest": puntaje_postest,
		"version_criterio": version_criterio}

## Reconstruye un resultado desde un objeto JSON.
static func desde_diccionario(datos: Dictionary) -> AssessmentResult:
	var resultado := AssessmentResult.new()
	resultado.id_resultado = str(datos.get("id_resultado", ""))
	resultado.fecha_calculo = str(datos.get("fecha_calculo", ""))
	resultado.puntaje_pretest = float(datos.get("puntaje_pretest", 0.0))
	resultado.puntaje_postest = float(datos.get("puntaje_postest", 0.0))
	resultado.version_criterio = str(datos.get("version_criterio", ""))
	return resultado
