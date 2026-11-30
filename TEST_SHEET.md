# RigCraft 3D — Master Verification & Test Sheet

**Executed On:** 2026-11-30  
**Environment:** Windows 11 • Python 3.12.6 (`backend/.venv`) • Flutter SDK (`C:\flutter\bin\flutter.bat`)  
**Summary:**
- **Backend (`pytest -v`):** **21 / 21 PASSED** (`18.72s`)
- **Frontend (`flutter test`):** **6 / 6 PASSED** (`2s`)
- **Static Analysis (`flutter analyze`):** **0 errors**
- **Live Docker Stack (`postgres`, `redis`, `meilisearch`):** **UP & VERIFIED** (`alembic upgrade head`, `seed.py` 40 parts, Meilisearch `indexed_count: 40`)

---

## 1. Backend Test Results (`pytest -v`)

| Test ID | Module | Test Case (`app/tests/...`) | Expected Behavior | Actual Observed Result | Status |
|---|---|---|---|---|---|
| BE-01 | Health API | `test_health.py::test_root_endpoint` | `GET /` returns HTTP `200` with API name & `/api/v1/health` | HTTP `200`, `name == "RigCraft 3D API"` | **PASS** |
| BE-02 | Health API | `test_health.py::test_health_endpoint_all_up` | `GET /api/v1/health` returns `healthy` when all 4 deps are `up` | HTTP `200`, `status == "healthy"` | **PASS** |
| BE-03 | Health API | `test_health.py::test_health_endpoint_degraded_when_dependency_down` | Returns `degraded` when Redis is `down` | HTTP `200`, `status == "degraded"` | **PASS** |
| BE-04 | Compatibility Engine | `test_compatibility_engine.py::test_valid_build_passes` | Valid AM5 + RTX 4070S + 850W PSU + H5 Flow + Monitor returns `VALID`, 0 collisions, 425W est. | `status == VALID`, `estimated_wattage == 425` | **PASS** |
| BE-05 | Compatibility Engine | `test_compatibility_engine.py::test_cpu_mobo_socket_mismatch` | LGA1700 CPU + AM5 Motherboard emits `CPU_MOBO_SOCKET_MISMATCH` | `status == ERROR`, code present | **PASS** |
| BE-06 | Compatibility Engine | `test_compatibility_engine.py::test_ram_generation_and_slot_overflow` | DDR4 6-stick RAM on DDR5 4-slot board emits both `RAM_GENERATION_MISMATCH` & `RAM_SLOT_COUNT_EXCEEDED` | Both error codes present | **PASS** |
| BE-07 | Compatibility Engine | `test_compatibility_engine.py::test_gpu_and_cooler_physical_collisions_flag_ids` | 350mm GPU + 165mm Cooler in ITX case flags `gpu-huge`, `cooler-tall`, `case-itx` in `collision_part_ids` | All 3 IDs flagged in `collision_part_ids` | **PASS** |
| BE-08 | Compatibility Engine | `test_compatibility_engine.py::test_radiator_clearance_violation` | 360mm AIO in 280mm-max case emits `RADIATOR_CASE_CLEARANCE_COLLISION` & flags `aio-360` | Error emitted, `aio-360` flagged | **PASS** |
| BE-09 | Compatibility Engine | `test_compatibility_engine.py::test_psu_wattage_and_ups_and_headphone_checks` | 400W PSU, 300W UPS, 600Ω headphones trigger `PSU_WATTAGE_INSUFFICIENT`, `PSU_12VHPWR_CONNECTORS_INSUFFICIENT`, `UPS_CAPACITY_EXCEEDED`, `HEADPHONE_IMPEDANCE_HIGH` | All 3 errors + 1 warning emitted | **PASS** |
| BE-10 | Bottleneck Estimator | `test_catalog_and_validation.py::test_bottleneck_estimator_balanced_and_imbalanced` | Estimates 1080p/1440p/4K balance; flags CPU bottleneck for weak CPU + RTX 4090 | `Balanced` at 1440p; `CPU` limiting for weak CPU | **PASS** |
| BE-11 | Catalog Compare | `test_catalog_and_validation.py::test_compare_parts_rejects_more_than_four_ids` | `GET /api/v1/parts/compare` with 5 IDs returns HTTP `400` | HTTP `400` | **PASS** |
| BE-12 | Catalog Compare | `test_catalog_and_validation.py::test_compare_parts_returns_spec_matrix` | 2-part compare returns normalized spec-diff matrix | HTTP `200`, `socket` & `cores` matrix verified | **PASS** |
| BE-13 | Build Validation | `test_catalog_and_validation.py::test_validate_draft_build_returns_wattage_bottleneck_and_price` | `POST /api/v1/builds/validate` returns `VALID`, 375W, `$1207.0`, 3 resolutions | HTTP `200`, all fields verified | **PASS** |
| BE-14 | AI Budget Allocator | `test_ai_builder.py::test_budget_allocator_splits_core_and_accessories` | `tower_heavy` splits 80/20 (`$2000`/`$500`), GPU > CPU, includes UPS & Webcam | Exact split & category targets verified | **PASS** |
| BE-15 | AI Gatekeeper | `test_ai_builder.py::test_gatekeeper_auto_swaps_incompatible_motherboard` | Auto-swaps LGA1700 board for AM5 board when paired with AM5 CPU | Swapped to `mobo_am5` | **PASS** |
| BE-16 | AI Generate API | `test_ai_builder.py::test_ai_generate_endpoint_returns_three_valid_tiers` | `POST /api/v1/ai/generate` returns 3 non-error tiers + `anchor_map` | HTTP `200`, 3 valid tiers returned | **PASS** |
| BE-17 | Redis Rate Limiter | `test_rate_limit.py::test_ai_rate_limit_blocks_excess_guest_requests` | Blocks 2nd Guest AI request with HTTP `429` | HTTP `429`, `"rate limit exceeded"` | **PASS** |
| BE-18 | RBAC Security | `test_rbac_and_community.py::test_guest_cannot_save_build_or_create_admin_rule` | Unauthenticated Guest receives HTTP `403` on `/builds` & `/admin/rules` | HTTP `403` on both | **PASS** |
| BE-19 | RBAC Security | `test_rbac_and_community.py::test_builder_blocked_from_vendor_and_admin_endpoints` | `BUILDER` JWT receives HTTP `403` on `/vendor/parts/sync` & `/admin/rules` | HTTP `403` on both | **PASS** |
| BE-20 | Admin & BOM Export | `test_rbac_and_community.py::test_admin_can_create_rule_and_bom_exports_work` | `ADMIN` creates rule (`200`); BOM exports valid CSV, Reddit Markdown, & `%PDF-1.4` | All 4 assertions passed | **PASS** |

---

## 2. Frontend Test Results (`flutter analyze` & `flutter test`)

| Test ID | Module | Test Case / Check | Expected Behavior | Actual Observed Result | Status |
|---|---|---|---|---|---|
| FE-01 | Codegen & Static Analysis | `dart run build_runner build` + `flutter analyze` | Freezed/JSON models generate cleanly; 0 analyzer errors | 9 outputs generated; `0` errors (2 `info` lints) | **PASS** |
| FE-02 | App Shell & Navigation | `widget_test.dart::RigCraftApp renders AI Mode wizard and 5-tab navigation shell` | Renders `AI Builder`, Pillar 1, and 5 bottom nav tabs | All 7 widget assertions matched | **PASS** |
| FE-03 | AI Mode Wizard | `ai_wizard_and_compatibility_test.dart::AI 5-pillar wizard flow submits and renders 3 Tiered Build Cards` | Advances across all 5 pillars, submits, renders `Best Value` tier | Wizard transitions + tier card verified | **PASS** |
| FE-04 | Manual Mode Workbench | `manual_mode_test.dart::ManualModeScreen shows Core PC, Accessories tabs, and summary bar` | Shows selected CPU `$449.00`, switches to `Accessories`, scrolls to `UPS` | Core PC, Accessories & summary bar verified | **PASS** |
| FE-05 | Compatibility Alert UI | `ai_wizard_and_compatibility_test.dart::ManualModeScreen shows compatibility ERROR pill and collision alert` | Renders `ERROR` pill; tapping opens dialog with clearance error | `ERROR` pill & dialog message verified | **PASS** |
| FE-06 | 3D Scene Bridge | `scene_bridge_test.dart::SceneController handles Two-Tier load_part, snap_to_anchor, and collisions` | Parses `anchors.json`, scales Tier-2 GPU, flags collision, logs all 6 JSON commands | All state & command log assertions passed | **PASS** |
| FE-07 | 3D `.glb` LRU Cache | `asset_cache_test.dart::AssetCacheService enforces LRU eviction under maxBytes` | Evicts oldest cached file when total exceeds `maxBytes` | Old file deleted, 7 bytes retained | **PASS** |

---

## 3. Defects Found & Fixed During Testing

1. **Redis Timeout Hang on Unreachable Localhost (`clients.py` / `rate_limit.py`):** Added `socket_connect_timeout=0.5`, `socket_timeout=0.5`, and `asyncio.wait_for(..., timeout=0.5)` so AI Mode fails open cleanly if Redis is offline.
2. **`flutter_scene_importer` Native Asset Build Failure (`pubspec.yaml`):** `flutter_scene` required `cmake` on Windows during `flutter test`. Removed `flutter_scene` in favor of our pure Dart `SceneViewport` + `model_viewer_plus` so `flutter analyze` and `flutter test` run cleanly without C++ build tools.
3. **Stale Phase 1 `widget_test.dart` & Unscrolled `UPS` Finder (`manual_mode_test.dart`):** Updated `widget_test.dart` to match the Phase 4 AI Wizard shell and used `scrollUntilVisible` in `manual_mode_test.dart`.

---

## 4. Live Infrastructure Tests

| Test ID | Scope | Command Executed | Actual Observed Result | Status |
|---|---|---|---|---|
| INFRA-01 | PostgreSQL 16 + TimescaleDB migration | `docker compose up -d postgres redis meilisearch && alembic upgrade head` | Upgraded to `20261130_0001`, hypertable created | **PASS** |
| INFRA-02 | 40-part seed script | `python -m app.seed` | `Seeded 40 parts, 4 rules, and admin user.` | **PASS** |
| INFRA-03 | Meilisearch indexing & live health | `POST /api/v1/parts/sync-search` & `GET /api/v1/health` | `indexed_count: 40`; Postgres, Redis, Meilisearch `up` | **PASS** |


---

## 5. E2E Usability Walkthrough & Live API Integration Audit

| Test ID | Scope | Command / Action | Actual Observed Result | Status |
|---|---|---|---|---|
| FE-08 | Full E2E button-click & navigation walkthrough (Auth Sign Up -> Home News & Build Modal -> AI 5-Pillar Wizard -> Reasoning & Save -> Manual Mode Swap & Edit -> Compatibility Pill -> Part Picker -> Core PC & Accessories Tabs -> Community -> Settings AMOLED & Clear 3D Cache) | `flutter test --reporter expanded` (`test/e2e_usability_walkthrough_test.dart`) | All 8/8 Flutter tests passed (`00:13 +8: All tests passed!`) | **PASS** |
| FE-09 | 3D Viewer HUD & Interactive Controls (`Chassis`/`Desk`, `Glass`, `X-Ray`, `Daylight`, RGB Effect) | `flutter test --reporter expanded` (`test/e2e_usability_walkthrough_test.dart`) | Controls toggle cleanly without errors | **PASS** |
| API-01 | Live Health Check (`GET /api/v1/health`) | `e2e_api_probe.py` against `http://127.0.0.1:8000/api/v1` | `200` (PostgreSQL, Redis, Meilisearch `up`; Neo4j optional/disabled) | **PASS** |
| API-02 | Live Auth Signup & Login (`POST /auth/signup`, `POST /auth/login`) | `e2e_api_probe.py` | `201` on signup, `200` on login | **PASS** |
| API-03 | Live Parts Catalog & Comparison (`GET /parts?category=CPU`, `GET /parts/compare`) | `e2e_api_probe.py` | `200` (`count=4` CPUs; `rows=16` comparison attributes) | **PASS** |
| API-04 | Live Build Validation (`POST /builds/validate`) | `e2e_api_probe.py` | `200` (`VALID`) | **PASS** |
| API-05 | Live AI 3-Tier Build Generation (`POST /ai/generate-builds`) | `e2e_api_probe.py` | `200` (`tiers=3`) | **PASS** |
| API-06 | Live Build Save, Community Feed & Upvote (`POST /builds`, `GET /community/builds`, `POST /community/builds/{id}/upvote`) | `e2e_api_probe.py` | `201` on save, `200` (`count=1`), `200` (`likes=1`) | **PASS** |
| API-07 | Live Build PDF Export & PC News (`GET /builds/{id}/export-pdf`, `GET /news`) | `e2e_api_probe.py` | `200` (`b'%PDF-1.4'` header), `200` (`articles=8`) | **PASS** |

---

## 6. Defects Found & Fixed During Usability Audit

1. **Auth Sign Up Role Dropdown Overflow (`frontend/lib/features/auth/presentation/auth_screen.dart`):** `DropdownButtonFormField` threw `RenderFlex overflowed by 42 pixels` in narrow/test viewports. Fixed by setting `isExpanded: true`.
2. **Duplicate "Build a PC" Modal on Home Screen (`frontend/lib/features/home/presentation/home_screen.dart`):** Wrapping `FilledButton.icon` in `BouncyTap(onTap: ...)` caused both handlers to fire, opening two mode-selector sheets. Fixed by removing the duplicate `onTap` from `BouncyTap`.
3. **Community Build Save FK 500 (`backend/app/routers/community.py`):** Saving a build with a valid JWT whose `sub` user did not exist in the `users` table triggered a PostgreSQL foreign-key `500` error. Fixed by verifying `User` existence before assigning `Build.user_id`.
