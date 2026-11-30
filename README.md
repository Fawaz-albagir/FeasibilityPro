# FEASIBILITY PRO
Offline feasibility-study system. **Current state: engine, study model, templates and report model only — see IMPLEMENTATION_STATUS.md.**

- `src/FeasibilityPro.Core` — engine, study model, templates, report builder (net10.0, no external packages)
- `src/FeasibilityPro.ViewModels` — MVVM layer (no WPF reference)
- `docs/TECHNICAL.md` — conventions, formats, module map
- `tests/FeasibilityPro.Tests` — xUnit tests (restore needs NuGet)
- `tools/EngineVerify` — sandbox runner: xUnit-compatible shim over the same test sources
- `reports/engine-verification.md` — last verification run
