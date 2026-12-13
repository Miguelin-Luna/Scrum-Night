# Flujo de sesión y persistencia

## Purpose

Definir el recorrido acordado y el registro local de decisiones, sin confundir requisitos con implementación existente.

## Requirements

### Requirement: Orden fijo de la sesión

Una sesión completa SHALL recorrer, en este orden: pretest; introducción y controles; S1, S2 y S3 con consecuencias y retroalimentación después de cada situación; postest; cierre narrativo.

#### Scenario: Avance del recorrido
- **GIVEN** una sesión nueva
- **WHEN** el estudiante completa cada etapa requerida
- **THEN** se habilita la etapa siguiente en el orden definido en `docs/decisions.md`
- **AND** el postest no se presenta antes de completar las tres situaciones.

### Requirement: Decisión confirmada e inmutable

Una decisión confirmada SHALL registrar una sola alternativa válida para el caso activo y no permitir su sustitución durante esa situación.

#### Scenario: Confirmar una intervención
- **WHEN** se confirma una alternativa ofrecida por el caso activo
- **THEN** se guarda partida, caso, alternativa y momento de confirmación antes de avanzar
- **AND** un error de guardado no se trata como una respuesta registrada.

### Requirement: Persistencia local

El sistema SHALL guardar localmente el estado de sesión y las respuestas bajo el espacio de usuario de Godot (`user://`). Las escenas de interfaz no escriben directamente el formato de persistencia.

#### Scenario: Recuperar una respuesta
- **WHEN** se carga una partida guardada válida
- **THEN** se reconstruyen su identidad, estado y respuestas previamente guardadas
- **AND** un registro ausente o inválido no se presenta como sesión completada.

### Requirement: Sesión incompleta

Una sesión interrumpida SHALL conservar las respuestas confirmadas disponibles y mantenerse diferenciada de una sesión completa. No se genera un resultado final completo por una salida anticipada.

#### Scenario: Interrupción
- **GIVEN** que no se completaron todas las etapas requeridas
- **WHEN** termina la ejecución de la sesión
- **THEN** la sesión queda identificable como incompleta
- **AND** no se presenta un resultado educativo completo.

### Requirement: Registro de etapas de evaluación y práctica

Las respuestas SHALL poder distinguir pretest, práctica y postest y conservar su vínculo con la sesión, caso y alternativa. La evaluación inicial y final utilizan casos diferentes con cobertura de las mismas dimensiones; sus instrumentos siguen sujetos a revisión y pilotaje.

#### Scenario: Completar el postest
- **WHEN** el estudiante termina el postest después de las tres situaciones
- **THEN** el sistema conserva sus respuestas separadas de las decisiones de práctica
- **AND** aplica únicamente criterios aprobados y versionados, si existen.

## Decisiones pendientes

La reanudación, abandono explícito, intentos repetidos, política de rectificación fuera de la decisión ya confirmada, tratamiento de archivos dañados, retención, borrado, exportación, protección, identificadores analíticos y duración de respuesta requieren definición. La disponibilidad de campos de resultado en el código no aprueba una puntuación.
