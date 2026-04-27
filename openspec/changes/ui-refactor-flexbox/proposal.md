# Proposal: UI Refactor Flexbox

## Intent

Refactorizar la interfaz principal (`main.gd`) y sus componentes (`QuizUI`, `StreakBar`) para utilizar un layout basado en contenedores (`HBoxContainer`). El objetivo es eliminar el posicionamiento absoluto y los márgenes manuales, mejorando la mantenibilidad y adaptabilidad del HUD, sin perder la alineación quirúrgica de las fichas sobre el fondo del juego.

## Scope

### In Scope
- Refactorización de `main.gd` para usar un `HBoxContainer` como raíz del HUD.
- Ajuste de `StreakBar.gd` para ocupar el panel lateral izquierdo (300px).
- Ajuste de `QuizUI.gd` para ocupar el panel lateral derecho (300px).
- Coordinación del `BoardView2D` con el contenedor central (600px).

### Out of Scope
- Lógica de juego (`GameManager`, `Board`).
- Rediseño de assets visuales.
- Modificaciones al `MainMenu`.

## Capabilities

### New Capabilities
- `responsive-hud`: Sistema de disposición de interfaz basado en contenedores de Godot para una organización responsiva de los paneles de juego.

### Modified Capabilities
- None

## Approach

1. **Estructura HUD**: En `main.gd`, se reemplazará la adición directa de nodos al `HUDLayer` por un `HBoxContainer` con tres contenedores hijos (`Left`, `Center`, `Right`).
2. **Dimensionamiento**:
   - `LeftPanel`: `custom_minimum_size.x = 300`. Contendrá la `StreakBar`.
   - `CenterPanel`: `custom_minimum_size.x = 600`. Servirá de ancla para `BoardView2D`.
   - `RightPanel`: `custom_minimum_size.x = 300`. Contendrá la `QuizUI`.
3. **Alineación del Tablero**: Se utilizará la posición global del `CenterPanel` para posicionar el `BoardView2D` (Node2D), asegurando que los offsets coincidan con la cuadrícula de `game_bg.png`.
4. **Limpieza de Componentes**: Se eliminarán los `MarginContainer` con márgenes hardcodeados en `QuizUI.gd` y `StreakBar.gd`, permitiendo que los contenedores padres gestionen el espacio.

## Affected Areas

| Area | Impact | Description |
|------|--------|-------------|
| `src/main.gd` | Modified | Reemplazo de lógica de HUD por `HBoxContainer`. |
| `src/Presentation/StreakBar.gd` | Modified | Eliminación de márgenes manuales y ajuste de tamaño. |
| `src/Presentation/QuizUI.gd` | Modified | Eliminación de márgenes manuales y ajuste de tamaño. |
| `src/Presentation/BoardView2D.gd` | Modified | Ajuste opcional de `OFFSET_X/Y` para coordinar con el layout. |

## Risks

| Risk | Likelihood | Mitigation |
|------|------------|------------|
| Desalineación de fichas | Medium | Usar el `CenterPanel` como referencia absoluta y verificar coordenadas `CELL_SIZE`. |
| Superposición de UI | Low | El `HBoxContainer` garantiza la separación de los tres paneles. |

## Rollback Plan

Ejecutar `git reset --hard 32ec9db` para revertir al último estado estable conocido.

## Dependencies

- Ninguna dependencia externa.

## Success Criteria

- [ ] El HUD utiliza un `HBoxContainer` dividido en 300px/600px/300px.
- [ ] La `StreakBar` aparece correctamente alineada a la izquierda.
- [ ] La `QuizUI` aparece correctamente alineada a la derecha.
- [ ] Las fichas del juego caen exactamente en los orbes del cristal (CELL_SIZE_X=84.8, CELL_SIZE_Y=83.5).
