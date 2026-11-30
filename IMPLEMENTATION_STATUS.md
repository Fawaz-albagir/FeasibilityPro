# IMPLEMENTATION_STATUS — FEASIBILITY PRO

Last update: 2026-11-29. Authoring environment: Linux sandbox, .NET 10 SDK 10.0.115 (apt), **no Windows, no NuGet access**.
Rule used throughout: nothing is listed as done unless it was built and run.

## DONE — built and executed (103/103 tests pass; see reports/engine-verification.md)
| Area | Where | Notes |
|---|---|---|
| Financial engine | src/FeasibilityPro.Core/Finance, Model | NPV, IRR (multi-root / no-IRR aware), payback, discounted payback, PI, depreciation (SL/DDB/SYD), loan (grace, zero rate), inflation, currency, tax (flat + loss carry-forward, progressive), break-even |
| Monthly + annual cash flow | Model/CashFlowEngine.cs | Accounting profit separated from cash flow; project (unlevered) and equity cash flows; working capital; balloon loan |
| Sensitivity / Scenarios / Monte Carlo | Analysis/ | seeded, reproducible |
| Study document (module data) | Study/ | market, technical, administrative (payroll feeds engine), risk register, versioning, JSON import/export with schema version |
| Six sector templates | Templates/ | commercial, industrial, agricultural, service, technology, construction. **Illustrative editable assumptions, flagged `IsIllustrative`; not market data.** Margins were calibrated so results are plausible (agricultural is marginally NPV-negative at 12% on purpose) |
| Report model + bilingual builder (13 sections) + RTL-aware HTML renderer | Reporting/ | Rule-based recommendations; same structure is to feed PDF/Excel renderers |

| Study repository | Storage/StudyRepository.cs | File-based, immutable versions (v0001.json…), atomic writes, corrupt-file detection; `IStudyRepository` is the seam for a later SQLite/EF implementation |
| Backup & restore | Storage/BackupService.cs | Zip + SHA-256 manifest; verify before restore; zip-slip rejected; staged swap, previous data kept side-by-side; failed restore leaves live data intact |
| Settings & currency management | Settings/AppSettings.cs | language/RTL, base currency, exchange-rate table -> CurrencyConverter, autosave interval; validated, atomic save |
| Excel export | Reporting/ExcelReportWriter.cs | Dependency-free .xlsx (one sheet per section, RTL for Arabic, real numeric cells). Independently opened with openpyxl (13 sheets, values equal engine output). **Not opened in Microsoft Excel itself.** ClosedXML is therefore no longer required |

| MVVM layer (no WPF dependency) | src/FeasibilityPro.ViewModels | Localizer (AR/EN, RTL flag), navigation for the 14 modules with study-lock, StudyEditor (validation, live recalculation, versioned save, autosave draft + crash recovery, analyses, export), ProjectList (filter/sort/create/delete), Dashboard, Settings, Backup |
| Technical documentation | docs/TECHNICAL.md | Conventions, file formats, module↔view-model map |

Verification quality: reference values for NPV/IRR/PMT/payback computed independently (Python/scipy); mutation checks
(injected engine and report bugs were detected; one coverage gap found and closed).

## NOT DONE — could not be built/tested in this environment
| Item | Blocker | Plan |
|---|---|---|
| WPF views (XAML) for the 14 modules, ScottPlot charts, UI timer | WPF needs Windows | New project src/FeasibilityPro.App (net10.0-windows) binding to the existing view models — see docs/TECHNICAL.md section 4 |
| EF Core + SQLite persistence and migrations | NuGet unreachable | src/FeasibilityPro.Data implementing IStudyRepository (StudyDocument JSON + indexed columns). Current file repository + backup already work; decide whether SQLite is still wanted. If kept, BackupService must be adapted |
| PDF (QuestPDF, Arabic shaping check) | NuGet unreachable; Arabic shaping cannot be verified without it | Renderer consuming ReportDocument; HTML renderer (printable to PDF from a browser) exists as interim |
| Real xUnit run | NuGet unreachable | tests/FeasibilityPro.Tests is written; package versions unverified until first restore |
| Self-contained publish, Inno Setup installer, Portable, Windows install/UI smoke tests | Needs Windows + Inno Setup | `dotnet publish -r win-x64 --self-contained`, then .iss |
| User guides (AR/EN), final test report | Depend on the UI existing | After UI is built (technical docs exist) |

## WPF app + CI (written, NEVER compiled)
`src/FeasibilityPro.App` (all 14 module views, code-built UI, simple built-in bar chart, RTL/LTR switch, Ctrl+S, autosave timer,
close-with-unsaved prompt) and `.github/workflows/release.yml` were written without a Windows toolchain. Expect possible
compile errors on the first CI run; fix from the CI log. PDF export is still missing (HTML/Excel only). ScottPlot is not used.
See GITHUB-RELEASE.md.

## Installer files (written, NOT run)
`installer/FeasibilityPro.iss` and `build-installer.ps1` were never executed (no Windows/Inno Setup here). No Setup.exe or Portable.exe has been produced yet.

## Resume instructions (Windows machine with internet and .NET 10 SDK)
1. `dotnet restore && dotnet build && dotnet test` — fix anything the real xUnit/NuGet restore reveals.
2. Do NOT rewrite Core; build Data → Report renderers → App → Installer on top of it.
3. Keep the invariants: decimal money, annual headline metrics, tax per year paid in last month, contingency not depreciated, payroll added as fixed opex.
