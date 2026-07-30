---
name: dart-green
description: Verification gate for any Dart/Flutter repo. Use after editing any .dart file and BEFORE claiming a change works — detects the repo's codegen stack from pubspec, decides whether build_runner must run, triages analyzer errors (stale codegen vs real), and picks the narrowest test to run. Also use when flutter analyze or a test run shows errors mentioning _$Foo, copyWith, fromJson, .g.dart, .freezed.dart, or GetIt/Riverpod "not registered / no provider found".
---

# dart-green — make the change actually green

Dart is compiled, and codegen-heavy repos contain code that does not exist until `build_runner` runs. Code that "looks right" is not evidence. A change is done only when the ladder below is green. Never report completion on the strength of reading the diff.

## Step 0 — orient once per session

Before the first verification, spend 30 seconds learning this repo's shape (skip if already known from context or an earlier run):

- **Tooling:** pure Dart package (`dart test`, no `flutter:` in pubspec) or Flutter (`flutter test`)? Mono-repo with `melos.yaml` or workspace `pubspec.yaml`? If so, run commands from the affected package's directory, not the repo root.
- **Codegen stack:** check `pubspec.yaml` dev_dependencies for `build_runner` and which generators exist (`freezed`, `json_serializable`, `injectable_generator`, `auto_route_generator`, `riverpod_generator`, `drift_dev`, `retrofit_generator`, `mockito`/`build` for `@GenerateMocks`, …). No `build_runner` → skip step 2 forever in this repo.
- **Version majors:** note generator majors from `pubspec.lock` (e.g. freezed 2 vs 3 differ in required syntax — `sealed`/`abstract` class requirement, private constructors). Follow the installed major, not memory.
- **Test layout:** find the existing convention (usually `test/` mirroring `lib/`); place and locate tests the way the repo already does.
- **Repo scripts first:** if a `Makefile`, `melos.yaml`, `justfile`, or CI workflow defines format/analyze/test/codegen commands, use those instead of the raw commands below.

## The ladder

Run in order. Skip a rung only when its rule says you may.

1. **Format** — `dart format <files you touched>`.

2. **Codegen gate** — did any touched file use a generator annotation (`@freezed`, `@JsonSerializable`, `@injectable`/`@lazySingleton`/`@module`, `@RoutePage`, `@riverpod`, drift tables/`@DriftDatabase`, `@RestApi`, `@GenerateMocks`, …)? Did you add/rename/delete such a class or change its constructor/fields?
   - Yes → `dart run build_runner build --delete-conflicting-outputs`
   - No → skip to step 3.
   - Only prepend `dart run build_runner clean` if the build itself reports conflicting/stale asset errors — `clean` is slow; don't run it by default.

3. **Analyze** — `flutter analyze` (or `dart analyze` for pure Dart). Must be **zero issues**. Triage with the table below before touching any source file.

4. **Narrow tests** — run the test file(s) covering what you changed, using the repo's mirror convention found in Step 0. `flutter test test/<mirrored path>_test.dart`.

5. **Full suite** — `flutter test` (scoped to the affected package in a mono-repo) once, before declaring the task complete. Docs/comment-only change → you may stop after step 3 and say so.

Report actual output honestly: if a rung fails and you can't fix it, name the rung, quote the error, and do not claim success.

## Analyzer-error triage

Read the error *names* before deciding anything. Most post-edit analyzer explosions in codegen repos are stale generated files, not real bugs.

| Symptom | Diagnosis | Action |
|---|---|---|
| `_$Foo` / `_$$FooImpl` isn't defined; `copyWith`, `fromJson`, `toJson`, `when`, `map` undefined on an annotated class | Stale `*.freezed.dart` / `*.g.dart` | Step 2. Do NOT "fix" the source to silence these. |
| Errors located **inside** a generated file (`*.g.dart`, `*.freezed.dart`, `*.gr.dart`, `*.config.dart`, `*.mocks.dart`, …) | Generated file out of sync with its source | Regenerate. Never hand-edit generated files — edits are silently overwritten. |
| Generated route/provider/mock class isn't defined (`FooRoute`, `fooProvider`, `MockFoo`) | Stale codegen for router/riverpod/mockito | Regenerate, then check the source annotation and any manual registration list. |
| Errors naming symbols **you wrote** (typos, wrong types, missing imports) | Real | Fix the source. |
| build_runner itself fails, pointing at your file | Real — annotation/class shape invalid for the **installed** generator major | Fix the source per that major's syntax; re-run step 2. |

## Runtime failures the analyzer can't catch

- `GetIt: Object/factory with type X is not registered` → DI config file not regenerated, or annotation missing. Regenerate; don't hand-register in the config unless the repo does that by convention.
- Riverpod `ProviderNotFoundException` / no ancestor `ProviderScope` → wiring, not codegen; check the widget tree and overrides.
- Navigation to a new page does nothing / route not found → router codegen stale, or route not added to the router's route list.

## Hard rules

- **Never edit generated files** (`*.g.dart`, `*.freezed.dart`, `*.gr.dart`, `*.config.dart`, `*.mocks.dart`). Fix the annotated source and regenerate.
- **Never** run `flutter test --update-goldens` without first stating what visually changed and why the new rendering is correct.
- **Never** delete, `skip:`, or loosen a failing test to get green. Say the test fails and why.
- Widget test hangs in `pumpAndSettle` → suspect an infinite animation/spinner; use `pump(duration)` instead of loosening the assertion.
