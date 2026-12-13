extends PanelContainer
class_name DecisionPanel
## Presenta un caso, recoge una opción y muestra su retroalimentación.

signal eleccion_confirmada(alternativa: AlternativeResource, justificacion: String)
signal caso_confirmado

@onready var _enunciado: Label = %Enunciado
@onready var _lista: VBoxContainer = %ListaAlternativas
@onready var _justificacion: TextEdit = %Justificacion
@onready var _confirmar: Button = %Confirmar
@onready var _feedback: VBoxContainer = %PanelRetroalimentacion
@onready var _consecuencia: Label = %Consecuencia
@onready var _explicacion: Label = %Explicacion
@onready var _continuar: Button = %Continuar

var _caso: CaseResource
var _seleccion: AlternativeResource

func _ready() -> void:
	_confirmar.pressed.connect(_confirmar_eleccion)
	_continuar.pressed.connect(_continuar_caso)
	_feedback.hide()

## Actualiza el texto y las opciones para el caso proporcionado.
func mostrar_caso(caso: CaseResource) -> void:
	_caso = caso
	_seleccion = null
	_enunciado.text = "[%s - %s] %s" % [caso.dimension, caso.id_responsabilidad, caso.enunciado]
	_justificacion.visible = caso.justificacion_requerida
	_justificacion.text = ""
	_feedback.hide()
	_confirmar.disabled = false
	for hijo in _lista.get_children():
		hijo.queue_free()
	for alternativa in caso.alternativas:
		var boton := Button.new()
		boton.text = alternativa.texto
		boton.custom_minimum_size.y = 48
		boton.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		boton.pressed.connect(_seleccionar.bind(alternativa, boton))
		_lista.add_child(boton)

## Muestra consecuencia y explicación después de guardar la elección.
func mostrar_retroalimentacion(feedback: FeedbackResource) -> void:
	_confirmar.disabled = true
	_feedback.show()
	if feedback == null:
		_consecuencia.text = ""
		_explicacion.text = "No hay retroalimentación configurada."
	else:
		_consecuencia.text = feedback.consecuencia
		_explicacion.text = feedback.explicacion

func _seleccionar(alternativa: AlternativeResource, boton: Button) -> void:
	_seleccion = alternativa
	for hijo in _lista.get_children():
		if hijo is Button:
			hijo.button_pressed = hijo == boton

func _confirmar_eleccion() -> void:
	if _seleccion == null:
		return
	if _caso.justificacion_requerida and _justificacion.text.strip_edges().is_empty():
		return
	_confirmar.disabled = true
	eleccion_confirmada.emit(_seleccion, _justificacion.text.strip_edges())

func _continuar_caso() -> void:
	_feedback.hide()
	if _caso != null:
		caso_confirmado.emit()
