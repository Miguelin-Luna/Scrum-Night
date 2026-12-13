# Diseño: carga, decisión, feedback y persistencia de práctica

## Propósito y estado

Este artefacto describe diseño y evidencia estática existente para el cambio OpenSpec `cargar-situacion-y-alternativa`. Los artefactos de planificación están completos según OpenSpec 2.2.0; el cambio sigue activo. Se ha implementado la identificación y trazabilidad de responsabilidades del Scrum Master (dimensión e id_responsabilidad en CaseResource) sin almacenar redundancia en PlayerResponse. El cambio no está validado ni archivado como cambio integral porque requiere ejecución en Godot 4.7.

## Flujo actual inspeccionado

```text
GameManager._ready
  -> _cargar_situaciones (todos los JSON de resources/situations)
  -> validar y ordenar situaciones/casos; exigir 3 situaciones
  -> crear y guardar MatchSession
  -> DecisionPanel muestra caso y botones
  -> jugador selecciona y confirma
  -> GameManager comprueba que la alternativa pertenezca al caso
  -> SessionStorage guarda PlayerResponse en user://sessions
  -> DecisionPanel muestra consecuencia y explicación como texto
  -> Continuar presenta caso siguiente
```

## Evidencia por componente

- `scripts/gameplay/game_manager.gd`: abre `res://resources/situations`, enumera `.json` en lote, parsea raíz objeto, convierte recursos de dominio, valida, ordena situaciones por `orden` y casos por su orden, y rechaza si el número de situaciones no es exactamente tres. La validación de duplicados/global y tipos JSON estrictos es incompleta.
- `scenes/ui/decision_panel.gd`: genera un botón por alternativa del caso activo, guarda selección en `_seleccion`, requiere justificación solo si el caso lo indica, deshabilita Confirmar al emitir elección y muestra los campos de consecuencia/explicación. El panel no produce una transformación ambiental del mundo.
- `GameManager._registrar_respuesta`: vuelve a comprobar que la alternativa pertenezca al caso activo, crea `PlayerResponse`, persiste y solo entonces pide al panel mostrar feedback. Si guardar falla, informa error pero el panel ya quedó deshabilitado; no hay política de reintento/reselección definida.
- `scripts/persistence/session_storage.gd`: guarda partida y respuestas en JSON bajo `user://sessions`; rechaza respuesta duplicada por `id_respuesta`, carga/serializa partidas. Existe método de carga, no integración de reanudación en el recorrido.
- `scenes/scenarios/office_base.tscn`: instancia gestor y panel, pero `PuntosInteraccion` no contiene puntos/objetos de exploración.
- Recursos: `resources/situations`, `resources/assessments` y `resources/feedback` existen sin archivos. Por tanto, el flujo del gestor no puede completar su carga en el estado inspeccionado.
- Proyecto: `project.godot` declara Godot 4.7, pero no declara `run/main_scene`.
- Prueba: `tests/verificar_partida.gd` comprueba tres JSON, presencia/estructura básica de alternativas y feedback, y una ruta de guardar/cargar. No instancia escena ni verifica decisión, feedback visual, avance o cierre. No se ejecutó durante esta documentación.

## Contrato y decisiones técnicas

### Carga: lote o por identificador

El comportamiento actual es por lote de carpeta, en coherencia con el recorrido secuencial fijo y la exigencia de tres situaciones de la versión actual. Se conserva en esta propuesta. La selección por ID no tiene consumidor definido ni está implementada; no se añade como requisito. El catálogo queda ordenado por `orden`, no por ID.

### Relación situación–caso–alternativa–respuesta

La situación contiene casos; el caso contiene alternativas; `PlayerResponse` guarda `id_partida`, `id_caso`, `id_alternativa`, instante y justificación. El gestor conserva en memoria el caso activo para validar pertenencia antes de persistir. No existe `situation_id` ni `fase` en la respuesta persistida. No se agrega `situation_id` ahora: primero resolver si el ID de caso será globalmente único/versionado o si la respuesta debe guardar además situación para recuperar su contexto de manera estable. La necesidad de fase se aborda en evaluación/sesión; esta base no soporta todavía esos instrumentos.

### Clasificación de responsabilidades del Scrum Master

Cada `CaseResource` declara dos campos de clasificación:
- `dimension`: "D1", "D2" o "D3" (responsabilidades hacia el Scrum Team, Product Owner u Organización).
- `id_responsabilidad`: identificador específico con formato `D[1-3].[1-4]` (ej. D1.1, D2.2, D3.3), consistente con la dimensión declarada.

La validación de integridad comprueba que `id_responsabilidad` tenga el formato correcto y que su prefijo (D1, D2 o D3) coincida con el campo `dimension`. Esta validación se ejecuta en `CaseResource.validar()` y se propaga desde `SituationResource.validar()` durante la carga del catálogo.

`PlayerResponse` no almacena `dimension` ni `id_responsabilidad` de forma redundante. La trazabilidad se recupera mediante la relación `PlayerResponse.id_caso` → `CaseResource` (cargado desde los paquetes de situación) → `dimension` e `id_responsabilidad`.

No se introducen los doce nombres ni descripciones de responsabilidades como datos de producción; son identificadores de clasificación cuya semántica educativa debe validarse por fuente académica separada.

### Inmutabilidad y fallos

D-01 requiere que una decisión confirmada no pueda cambiarse. La UI bloquea Confirmar tras emitir la elección. El guardado precede a mostrar feedback y a habilitar Continuar. Sin embargo, un error de guardado también deja bloqueado Confirmar, sin reintento. La tarea de prueba debe verificar el error y el requisito de error; la política de reintento es decisión pendiente y no se inventa en este diseño.

### Consecuencia y feedback

`FeedbackResource` contiene texto `consecuencia` y `explicacion`; ambos se presentan en el panel tras guardar. El alcance no requiere aún mutaciones de estado mundial para cada alternativa. D-02 indica consecuencias predefinidas y principalmente locales. El contenido concreto debe validarse en situaciones y contra la Guía Scrum 2020 antes de la integración.

### Exactamente tres situaciones

El requisito de producto define tres situaciones en orden fijo; el gestor exige exactamente tres paquetes. Se conserva para el prototipo definido. El límite no se convierte en regla de extensibilidad para futuras versiones.

## Estrategia de verificación

Separar en evidencia: (1) parseo y validación de cada paquete y catálogo ordenado; (2) rechazo de número distinto de tres para el alcance actual; (3) pertenencia de alternativa, decisión inmutable y error de guardado; (4) respuesta persistida antes del feedback; (5) muestra de consecuencia/explicación y avance solo tras continuar; (6) sesión/estado final y fallos. La prueba existente solo cubre parcialmente contenido y persistencia. Se requiere ejecución con Godot 4.7 y datos aprobados; no hay evidencia de ello todavía.

## Cambios de implementación realizados

- `scripts/domain/case_resource.gd`: añadidos campos `dimension` (String) e `id_responsabilidad` (String) con `@export`; añadida constante `DIMENSIONES_VALIDAS = ["D1", "D2", "D3"]`; método privado `_id_responsabilidad_valido(id_resp, dim)` que comprueba formato `^D[1-3]\.[1-4]$` y consistencia de prefijo con `dimension`; `validar()` rechaza dimensiones inválidas y responsabilidades inconsistentes; `a_diccionario()` serializa ambos campos.
- `scripts/gameplay/game_manager.gd`: `_caso_desde_diccionario()` lee `dimension` e `id_responsabilidad` del JSON.
- `scenes/ui/decision_panel.gd`: `mostrar_caso()` prefija el enunciado con `[dimension - id_responsabilidad]` para presentar la clasificación asociada al caso.
- `tests/verificar_partida.gd`: añadida validación de `dimension` (debe ser D1/D2/D3) y `id_responsabilidad` (formato y consistencia) para cada caso en los JSON cargados; añadida función helper `_id_responsabilidad_valido`.

## Riesgos y pendientes

- Recuperar y aprobar contenido educativo de S1–S3; los JSON actuales son datos de prueba, no contenido de producción.
- Godot 4.7 no está instalado en este entorno; no se ha podido ejecutar la prueba `verificar_partida.gd` ni verificar el flujo integrado.
- `project.godot` no declara escena principal (`run/main_scene` ausente).
- `resources/situations/` contiene solo datos de prueba; se requieren paquetes educativos revisados para producción.
- Definir reintento ante fallo de guardado sin violar D-01.
- Resolver cierre incorrecto actual: se marcan las prácticas como partida completa y se guarda resultado 0.0 con criterio `pendiente-validacion`; no es válido como cierre educativo ni forma parte de esta propuesta de carga sin una especificación explícita.
- Integrar entrada/escena principal e interacción ambiental en un cambio autorizado de implementación.
