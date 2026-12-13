# Evaluación y retroalimentación

## Purpose

Delimitar la evaluación inicial, la práctica y la evaluación final con trazabilidad, sin convertir borradores de instrumentos en criterios aprobados.

## Requirements

### Requirement: Tres fases del recorrido

El prototipo SHALL contemplar pretest, práctica en las tres situaciones y postest en el orden definido en `session-flow-and-persistence`.

#### Scenario: Responder una fase
- **WHEN** el estudiante registra una respuesta en una fase
- **THEN** la respuesta puede relacionarse con su sesión, fase y caso
- **AND** no se infiere puntuación sin criterio aprobado para esa fase.

### Requirement: Cobertura paralela de evaluación

El pretest y el postest SHALL cubrir las mismas dimensiones seleccionadas mediante casos diferentes y revisados por equivalencia; no reutilizan literalmente escenas de práctica.

#### Scenario: Revisar formas paralelas
- **GIVEN** un ítem candidato de una forma
- **WHEN** se identifica su equivalente en la otra forma
- **THEN** ambos se vinculan a la misma dimensión y responsabilidad seleccionada
- **AND** su equivalencia queda sujeta a juicio académico y pilotaje.

Las dimensiones APE 006 son: delimitación de responsabilidades y autogestión; claridad y refinamiento de requisitos; transparencia y visibilidad del trabajo. El número de ítems, casos, justificaciones, rúbricas específicas, omisiones, ponderación y niveles permanecen pendientes de revisión/aprobación.

### Requirement: Respuestas de evaluación sin pistas

Durante pretest y postest el sistema SHALL ocultar claves, rúbricas, correcciones y retroalimentación hasta el momento aprobado para su devolución.

#### Scenario: Registrar respuesta de evaluación
- **WHEN** el estudiante confirma una respuesta de evaluación
- **THEN** se registra su selección sin revelar una respuesta esperada ni puntuación parcial.

### Requirement: Instrumento trazable

Cada ítem aprobado SHALL vincularse con su dimensión, responsabilidad, referencia verificable de la Guía Scrum 2020 y criterio de calificación versionado.

#### Scenario: Calcular un resultado
- **GIVEN** respuestas completas y criterios aprobados
- **WHEN** se calcula un resultado
- **THEN** el sistema utiliza únicamente esa versión de criterios
- **AND** en ausencia de rúbrica aprobada conserva respuestas sin asignar niveles arbitrarios.

### Requirement: Retroalimentación de práctica

Después de cada situación de práctica el sistema SHALL presentar retroalimentación vinculada a la intervención confirmada, tras mostrar sus consecuencias observables.

#### Scenario: Devolución formativa
- **WHEN** concluye la presentación de consecuencias de una decisión guardada
- **THEN** se explica la intervención con referencia al concepto pertinente de Scrum
- **AND** no se asigna una calificación no aprobada.

## Estado del instrumento

APE 006 requiere elaborar formas comparables, rúbrica específica por ítem (propuesta de 0–2), normalización por dimensión, fórmula global y niveles bajo/medio/alto, además de revisión académica. Estos son entregables pendientes: las escalas, ponderación, puntos de corte, interpretación, revisión y pilotaje no se consideran aprobados por esta mención. No implementar ni presentar resultados hasta contar con aprobación documentada.
