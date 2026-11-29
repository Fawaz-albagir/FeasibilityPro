# FEASIBILITY PRO
Offline feasibility-study system. Current state: **calculation engine only** (see docs/STATUS.md).

- `src/FeasibilityPro.Core` — financial engine (net10.0, no external packages)
- `tests/FeasibilityPro.Tests` — xUnit tests (restore requires NuGet)
- `tools/EngineVerify` — sandbox runner using an xUnit-compatible shim over the same test sources
- `reports/engine-verification.md` — last verification run
