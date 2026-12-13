# Propuesta: flujo de carga y decisión en las situaciones de práctica

## Motivo

Existe una base de código para leer contenido JSON, convertirlo a recursos, presentar alternativas, registrar una elección y mostrar un texto de consecuencia/explicación. Sin embargo, no hay paquetes JSON en `resources/situations/`, la escena no tiene interacciones ambientales y no se ha verificado el recorrido integrado. La documentación debe precisar qué se espera del flujo y su verificación antes de implementar cambios adicionales.

## Requisitos provisionales para esta propuesta

Los identificadores siguientes (`RF-01` a `RF-05`) son etiquetas de trabajo de este cambio, no requisitos históricos oficiales ni congelados. Se derivan de D-01/D-02/D-04/D-09, `situations-and-cases`, `session-flow-and-persistence` y la implementación actual.

| ID provisional | Resultado esperado | Evidencia/fuente |
|---|---|---|
| RF-01 | Cargar en lote los paquetes JSON de las tres situaciones de esta versión, validar el catálogo y ordenarlo por el campo de contenido. | Alcance de tres situaciones; `game_manager.gd` ya enumera toda la carpeta y exige tres. La carga selectiva por ID no está implementada ni es necesaria para el orden secuencial definido. |
| RF-02 | Presentar el caso activo y sus alternativas; cada opción pertenece a ese caso. | `DecisionPanel.mostrar_caso`; requisito vigente de alternativas del caso activo. |
| RF-03 | Permitir elegir y confirmar una única alternativa válida; tras confirmarla no se puede sustituir en esa situación. | D-01; el panel deshabilita confirmación tras emitir la elección y el gestor comprueba pertenencia. |
| RF-04 | Después de guardar la elección, presentar su consecuencia y explicación educativa; continuar solo después de la confirmación guardada. | D-01/D-02 y requisito vigente de feedback de práctica. El código presenta ambas como texto UI; efectos ambientales adicionales no están definidos. |
| RF-05 | Persistir la respuesta asociada al menos a partida, caso, alternativa y momento; preservar error de guardado sin tratarlo como confirmación. | `PlayerResponse`, `SessionStorage` y requisito vigente. La fase y `id_situacion` no forman parte del modelo actual. |

## Requisitos EARS de trazabilidad de responsabilidades (RF-TR-01 a RF-TR-05)

Los siguientes requisitos extenden los requisitos provisionales RF-01 a RF-05 con la identificación y trazabilidad de responsabilidades del Scrum Master. Son etiquetas de trabajo provisionales, PENDIENTE DE DEFINICIÓN.

| ID provisional | Requisito EARS | Origen |
|---|---|---|
| RF-TR-01 | WHEN el sistema carga un paquete de situación, EACH case SHALL declarar una dimensión válida (D1, D2 o D3) y un identificador de responsabilidad válido (D1.1 a D3.4) consistente con esa dimensión. | Clasificación funcional APE 006: D1 Scrum Team, D2 Product Owner, D3 Organización. |
| RF-TR-02 | IF un caso referencia una dimensión o responsabilidad inexistente o inconsistente, THE system SHALL rechazar el catálogo durante la carga con mensaje de error que identifique el archivo y el campo. | Validación de integridad del contrato de datos. |
| RF-TR-03 | WHEN el jugador confirma una alternativa en un caso, THE system SHALL registrar la decisión persistiendo `id_caso` en `PlayerResponse`, permitiendo recuperar dimensión y responsabilidad a través del caso. | `PlayerResponse.id_caso` vincula con `CaseResource`; no se almacena redundancia. |
| RF-TR-04 | WHEN se muestra un caso en el panel de decisión, THE system SHALL presentar la dimensión y responsabilidad asociadas al caso. | `decision_panel.gd.mostrar_caso`. |
| RF-TR-05 | WHEN se recupera una partida guardada, THE system SHALL reconstruir la dimensión y responsabilidad de cada respuesta registrada a través de `id_caso` y los paquetes de situación cargados. | `MatchSession.respuestas` contiene `PlayerResponse` con `id_caso`. |

## Estado de los identificadores RF-01 a RF-05

Los identificadores RF-01 a RF-05 son etiquetas de trabajo provisionales de este cambio OpenSpec. No representan requisitos formalmente aprobados ni tienen estado vigente en `docs/decisions.md` ni en `openspec/specs/`. Su estado es **PENDIENTE DE DEFINICIÓN** hasta que el cambio sea revisado, aprobado y sincronizado según el flujo OpenSpec. Ninguna implementación debe tratar a RF-01 a RF-05 como requisitos congelados.

## Cambios propuestos

- Precisar el contrato del catálogo y la secuencia de cargar, presentar, confirmar, persistir, mostrar feedback y avanzar.
- Documentar las decisiones existentes sin ampliar comportamiento técnico por inferencia.
- Definir una estrategia de prueba que separe validación de datos, persistencia y flujo de escena, y ejecutar la verificación en Godot cuando existan los paquetes requeridos.
- Mantener los cambios de evaluación fuera de este alcance; pretest/postest dependen del cambio `define-assessment-instruments` y de revisión académica.

## Límites y alternativas

La carga actual es en lote por carpeta; seleccionar un paquete por ID sería otra estrategia y requeriría requisito/uso concreto. Para el recorrido fijo de tres situaciones se propone conservar carga en lote y el orden por datos. El gestor rechaza catálogos que no contengan exactamente tres situaciones; esto coincide con el alcance aprobado de la versión actual, pero no define cuántas situaciones aceptaría una futura edición.

No agregar `situation_id` a `PlayerResponse` en este cambio sin demostrar la necesidad. Antes debe definirse si `id_caso` tendrá unicidad global estable y cómo se preservará relación con el contenido versionado. La ausencia de campo de fase sí debe quedar trazada como brecha respecto al registro de evaluación, que se aborda en su cambio propio.

Este cambio no redacta contenido educativo definitivo, no aprueba rúbricas/puntajes, no modifica escenas `.tscn` manualmente ni altera código. RF-01 a RF-05 se mantienen provisionales hasta que requisitos y diseño sean aceptados.

## Dependencias

Capacidades `situations-and-cases` y `session-flow-and-persistence`; tres paquetes educativos validados; Godot 4.7; prueba de contrato y flujo de escena. Se debe considerar la ausencia actual de recursos y de punto de entrada configurado.
