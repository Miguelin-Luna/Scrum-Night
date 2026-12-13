## Purpose

Detallar los requisitos existentes de trazabilidad y cobertura, y proponer criterios de elaboración de instrumentos antes de implementarlos.

Este delta es una propuesta normativa del cambio, no evidencia de instrumento o puntuación disponible. La definición, revisión, aprobación y pilotaje siguen pendientes.

## MODIFIED Requirements

### Requirement: Cobertura paralela de evaluación

El pretest y el postest SHALL cubrir las mismas dimensiones seleccionadas mediante casos diferentes y revisados por equivalencia; no reutilizan literalmente escenas de práctica. El proyecto SHALL mantener un blueprint que vincule cada ítem con dimensión, responsabilidad, referencia verificable de la Guía Scrum 2020, rúbrica y forma paralela.

#### Scenario: Revisar formas paralelas
- **GIVEN** un ítem candidato de una forma
- **WHEN** se identifica su equivalente en la otra forma
- **THEN** ambos se vinculan a la misma dimensión y responsabilidad seleccionada
- **AND** su equivalencia queda sujeta a juicio académico y pilotaje.

#### Scenario: Revisar la trazabilidad de un ítem
- **GIVEN** un ítem candidato
- **WHEN** se revisa su fundamento
- **THEN** se identifican su dimensión, responsabilidad, fuente normativa, criterio de calificación y forma paralela.

### Requirement: Instrumento trazable

Cada ítem aprobado SHALL vincularse con su dimensión, responsabilidad, referencia verificable de la Guía Scrum 2020 y criterio de calificación versionado. El proyecto SHALL proponer una rúbrica de 0–2 por ítem con anclajes observables, incluida la valoración contextual de la no intervención. La clasificación bajo/medio/alto SHALL usar únicamente puntos de corte aprobados y versionados.

#### Scenario: Calcular un resultado
- **GIVEN** respuestas completas y criterios aprobados
- **WHEN** se calcula un resultado
- **THEN** el sistema utiliza únicamente esa versión de criterios
- **AND** en ausencia de rúbrica aprobada conserva respuestas sin asignar niveles arbitrarios.

#### Scenario: Autogestión sin confusión
- **GIVEN** que el equipo se autogestiona sin confusión que requiera facilitación
- **WHEN** una respuesta respeta esa autonomía y está justificada
- **THEN** la rúbrica permite distinguirla de una omisión de facilitación.

#### Scenario: Confusión que requiere facilitación
- **GIVEN** evidencia de confusión de responsabilidades
- **WHEN** una respuesta omite facilitar sin justificación pertinente
- **THEN** la rúbrica puede diferenciar esa respuesta de una intervención compatible con el rol.

## ADDED Requirements

### Requirement: Normalización documentada

El proyecto SHALL documentar la normalización por dimensión solicitada por APE 006 y justificar sus supuestos antes de aplicarla.

#### Scenario: Revisar la normalización
- **GIVEN** una propuesta de instrumento
- **WHEN** se revisa su puntuación por dimensión
- **THEN** se identifican puntos obtenidos, máximo posible y regla de conversión
- **AND** la regla permanece propuesta hasta aprobación académica.
