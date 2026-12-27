# PizzaLab

Working repository for the PizzaLab iOS app.

## Structure

- App: application entry point and navigation
- Core: shared models, persistence and utilities
- Features/DoughCalculator: dough calculator and flour blends
- Features/Fermentation: fermentation schedule, curve and peak estimation
- Features/LiveActivity: Live Activities and Dynamic Island UI
- Features/Recipes: recipes, presets and notes
- Features/Inventory: ingredient stock and flour inventory
- Resources: assets and bundled data
- Tests: unit and UI tests
- Documentation: product and technical specifications
- Builds: build handoff notes (signed IPAs are excluded)

PizzaLab is offline-first and designed for professional pizza workflows. Fermentation estimates should use the actual recipe, temperatures and process stages, not a fixed default duration.
