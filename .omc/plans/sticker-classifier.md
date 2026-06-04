# Sticker Classifier Implementation Plan

**Target file:** `ui_F/C3_QA/C3_QA/Features/Classification/StickerClassifier.swift`
**Date:** 2026-06-04
**Author:** Prometheus (planner)

---

## 1. Requirements Summary

`StickerClassifier` is a final class that classifies stickers in two phases and writes the result back to each `Sticker`'s `labels`, `score`, and `category` properties.

### Inputs
- A `[Sticker]` array (1-9 stickers in typical usage).
- An **optional** custom CreateML-trained `VNCoreMLModel?` injected via init (used only for drink-specific judgment). If `nil`, the drink judgment falls back to a fixed score of `0.2`.

### Outputs
- A `[Sticker]` array where every element has:
  - `labels: Set<StickerLabel>` — derived by running Vision's `ClassifyImageRequest` on `imageWithoutStroke` and aggregating tier-weighted confidences against a hand-curated label dictionary, plus a special-case drink check using the custom model.
  - `score: Float` — additive label-based score (people=8, animal=4, food=2, drink=1, other=0) plus a sub-1.0 "main suitability" bonus from image quality metrics.
  - `category: StickerCategory` — assigned by ranking on `score` and distributing main/sub/decoration slots based on total sticker count.

### Phases
1. **Phase A — `classifyLabels`** runs per sticker (potentially in parallel via `TaskGroup`). Uses iOS 18+ `ClassifyImageRequest` async API on the sticker's `imageWithoutStroke`. Aggregates Vision's top-10 results across three tiers (major × 1.4, middle × 0.7, minor × 0.5) with a per-tier 1.0 cap applied BEFORE the weight multiplier. A target label is added to `labels` if its total ≥ 1.0. Drink uses a stricter rule: `(vision drink score + custom model drink score) ≥ 1.2`.
2. **Phase B — `classifyCategory`** runs after all stickers have labels. Computes per-sticker score = sum(label weights) + main-suitability bonus(<1.0). Ranks descending. Distributes main/sub/decoration by count buckets (1-3, 4-6, 7-9).

---

## 2. Acceptance Criteria

The implementation is complete and correct when ALL of the following hold:

| # | Criterion |
|---|-----------|
| AC1 | The file builds clean under the project's Swift/iOS 18 toolchain with zero warnings or errors. |
| AC2 | `StickerClassifier` exposes exactly one public entry point: `func classify(_ stickers: [Sticker]) async throws -> [Sticker]`. |
| AC3 | `classifyLabels` and `classifyCategory` (or `classifyLabel` / `classifyCategory` per spec naming) are `private`. |
| AC4 | The custom model is stored as an immutable `let model: VNCoreMLModel?` (optional) property injected via init. When `nil`, `customDrinkScore` returns `0.2`. |
| AC5 | For each input sticker, `labels` is populated based on the tier-weighted aggregation rule (major 1.4, middle 0.7, minor 0.5; per-tier cap 1.0 BEFORE weighting; threshold 1.0). |
| AC6 | The drink label is added only when `(visionDrinkScore + customDrinkScore) >= 1.2`. |
| AC7 | If no target label meets its threshold, `labels` contains `.other` only (Set is never empty). |
| AC8 | After `classifyCategory`, for any input of N stickers (1 ≤ N ≤ 9), the counts match: N≤3 → 1 main + (N-1) sub + 0 decoration; 4≤N≤6 → 1 main + 2 sub + (N-3) decoration; 7≤N≤9 → 1 main + 3 sub + (N-4) decoration. |
| AC9 | Edge cases handled gracefully: N=0 returns `[]` immediately; if N=1, that sticker becomes main. |
| AC10 | All thrown errors from Vision/CoreML bubble up via `async throws` — no silent swallowing. |
| AC11 | `Sticker.swift`, `Background.swift`, and all UI files are not modified. |
| AC12 | A manual smoke test with mock stickers produces categorized output without crashes. |

---

## 3. Implementation Steps

### 3.1 File structure (single file)

We keep everything in `StickerClassifier.swift`. The label dictionary is large but lives as `private static let` constants at the bottom of the file — extracting to a separate `LabelTaxonomy.swift` is optional but not required.

```
import Vision
import CoreML
import UIKit
import CoreImage

final class StickerClassifier {
    // MARK: - Stored
    private let model: VNCoreMLModel?   // optional — if nil, customDrinkScore returns fixed 0.2

    // MARK: - Tunables (private static let)
    private static let majorWeight: Float = 1.4
    private static let middleWeight: Float = 0.7
    private static let minorWeight: Float = 0.5
    private static let tierCap: Float = 1.0
    private static let labelThreshold: Float = 1.0
    private static let drinkCombinedThreshold: Float = 1.2
    private static let missingModelDrinkScore: Float = 0.2

    // MARK: - Label taxonomy (private static let)
    private static let taxonomy: [Sticker.StickerLabel: LabelTier] = [...]

    // MARK: - Tier helper type
    private struct LabelTier {
        let major: Set<String>
        let middle: Set<String>
        let minor: Set<String>
    }

    // MARK: - Public
    init(model: VNCoreMLModel?) { self.model = model }
    func classify(_ stickers: [Sticker]) async throws -> [Sticker]

    // MARK: - Private
    private func classifyLabels(for sticker: Sticker) async throws -> Sticker
    private func customDrinkScore(for image: UIImage) async throws -> Float
    private func classifyCategory(_ stickers: [Sticker]) -> [Sticker]
    private func labelScore(_ labels: Set<Sticker.StickerLabel>) -> Float
    private func mainSuitabilityBonus(for image: UIImage) -> Float
    private func ciImage(from uiImage: UIImage) throws -> CIImage
}
```

### 3.2 Label taxonomy (Swift data)

Use a `[Sticker.StickerLabel: LabelTier]` dictionary where each `LabelTier` holds three `Set<String>`. `Set` gives O(1) membership checks during aggregation.

Populate from the user spec. Decisions:

- **Drink ambiguity** — User text describes "one cluster immediately after the major label" as middle tier. For drink, there is exactly one cluster of subordinates (beer, bubble_tea, ...). We treat that cluster as **middle tier** (weight 0.7), giving drink max raw = 1.4 + 0.7 = 2.1. Drink's `minor` set is empty. This is documented inline as a comment in the source.
- For animal and food, the explicit middle list from the spec is used (mammal, marsupial, fruit, vegetable, etc.). The minor sets receive all remaining specific items (cat, dog, apple, bread, ...). The full minor lists must be transcribed from the official Vision iOS 18 label catalog used during model training; if the user spec's bullet list is incomplete, we include the named exemplars (cat, dog, fox, horse, eagle, apple, bread, sushi, etc.) and document a TODO comment in the source noting that a full transcription from Apple's documentation is pending.
- `Sticker.StickerLabel.other` is NOT in the taxonomy — it is a fallback when no target ≥ threshold.

Concrete shape:
```swift
private static let taxonomy: [Sticker.StickerLabel: LabelTier] = [
    .people: LabelTier(
        major: ["people"],
        middle: ["adult", "teen", "child", "baby"],
        minor: []
    ),
    .animal: LabelTier(
        major: ["animal"],
        middle: ["mammal", "marsupial", "ungulates", "canine", "feline",
                 "rodent", "reptile", "bird", "fish", "insect", "arachnid",
                 "arthropods", "cephalopod", "cetacean", "gastropod",
                 "mollusk", "shellfish"],
        minor: ["cat", "dog", "fox", "horse", "eagle", /* ... transcribe from Apple Vision label list ... */]
    ),
    .food: LabelTier(
        major: ["food"],
        middle: ["fruit", "vegetable", "dessert", "seafood", "meat",
                 "poultry", "baked_goods", "frozen_dessert"],
        minor: ["apple", "bread", "sushi", /* ... transcribe ... */]
    ),
    .drink: LabelTier(
        major: ["drink"],
        // Per plan decision: drink's single subordinate cluster is treated as middle tier.
        middle: ["beer", "bubble_tea", "cocktail", "coffee", "juice", "liquor",
                 "margarita", "martini", "milkshake", "mojito", "red_wine",
                 "sangria", "smoothie", "soda", "sparkling_wine", "tea_drink",
                 "tequila", "white_wine", "wine"],
        minor: []
    )
]
```

### 3.3 `classify(_:)` — public orchestrator

```swift
func classify(_ stickers: [Sticker]) async throws -> [Sticker] {
    guard !stickers.isEmpty else { return [] }

    // Phase A — parallel per-sticker labeling.
    // Index preservation: build [Int: Sticker] then sort by index.
    let labeled = try await withThrowingTaskGroup(of: (Int, Sticker).self) { group -> [Sticker] in
        for (index, sticker) in stickers.enumerated() {
            group.addTask { [self] in
                let updated = try await classifyLabels(for: sticker)
                return (index, updated)
            }
        }
        var buffer = Array<Sticker?>(repeating: nil, count: stickers.count)
        for try await (index, sticker) in group {
            buffer[index] = sticker
        }
        return buffer.compactMap { $0 }
    }

    // Phase B — category assignment (sync, fast).
    return classifyCategory(labeled)
}
```

### 3.4 `classifyLabels(for:)` — Vision + custom-model rule

Algorithm:
```
1. Convert sticker.imageWithoutStroke -> CIImage.
2. var request = ClassifyImageRequest()      // iOS 18+ async API
3. let observations = try await request.perform(on: ciImage)
   // returns [ClassificationObservation] sorted by confidence desc by default;
   // explicitly take top 10:
4. let top10 = Array(observations.prefix(10))
5. For each target in taxonomy:
     tierMajorSum  = 0
     tierMiddleSum = 0
     tierMinorSum  = 0
     for obs in top10:
         let id = obs.identifier
         let conf = Float(obs.confidence)
         if tier.major.contains(id)  { tierMajorSum  += conf }
         else if tier.middle.contains(id) { tierMiddleSum += conf }
         else if tier.minor.contains(id)  { tierMinorSum  += conf }
     let cap = StickerClassifier.tierCap
     let capped = min(tierMajorSum, cap)  * majorWeight
                + min(tierMiddleSum, cap) * middleWeight
                + min(tierMinorSum, cap)  * minorWeight
     store capped in [target: Float] scores
6. Build resultLabels: Set<Sticker.StickerLabel>.
   For each target != .drink: if scores[target] >= labelThreshold, insert.
   For drink (with short-circuit optimization):
      let visionDrink = scores[.drink] ?? 0
      if visionDrink == 0 {
          // SHORT-CIRCUIT: drink target contributed nothing from Vision.
          // Even if customDrink were its maximum 1.0, combined would be 1.0 < 1.2.
          // Skip the custom-model call entirely.
      } else {
          let customDrink = try await customDrinkScore(for: sticker.imageWithoutStroke)
          if (visionDrink + customDrink) >= drinkCombinedThreshold { insert .drink }
      }
7. if resultLabels.isEmpty { resultLabels.insert(.other) }
8. Return mutated sticker copy with .labels = resultLabels.
```

Implementation notes:
- `ClassifyImageRequest` (iOS 18+) is a struct in the new Vision Swift API: `var request = ClassifyImageRequest()` then `try await request.perform(on: ciImage)`. Returns `[ClassificationObservation]`.
- `obs.identifier: String`, `obs.confidence: Float`.
- Identifier strings come from Apple's Vision label catalog (e.g., `"people"`, `"adult"`, `"cat"`). Case-sensitive match — we lowercase and compare. Add `.lowercased()` defensively.
- The `Sticker` struct is a value type. We do `var updated = sticker; updated.labels = resultLabels; return updated`.

### 3.5 `customDrinkScore(for:)` — custom model invocation (optional model)

Interpretation of user spec: "1점 만점의 drink 판정 점수" = a 0.0–1.0 Float drink score.

The model property is **optional**. Behavior:

- **If `model == nil`**: immediately return the fixed constant `0.2` (per `missingModelDrinkScore`). No Vision/CoreML work, no async hop. This is the documented "no model injected" fallback the user requested.
- **If `model != nil`**: run a `VNCoreMLRequest` and extract the confidence of the observation whose identifier is `"drink"`. If no such identifier exists in the results, return `0` (no fragile binary inversion — see below).

```swift
private func customDrinkScore(for image: UIImage) async throws -> Float {
    // No model → fixed fallback per spec.
    guard let model = model else {
        return Self.missingModelDrinkScore   // 0.2
    }

    let ci = try ciImage(from: image)
    return try await withCheckedThrowingContinuation { cont in
        let request = VNCoreMLRequest(model: model) { request, error in
            if let error = error { cont.resume(throwing: error); return }
            let observations = (request.results as? [VNClassificationObservation]) ?? []
            // Happy path: look up the "drink" class confidence by identifier.
            // If absent (unexpected schema), return 0 — caller's combined-threshold
            // rule will simply fail to add .drink.
            if let drink = observations.first(where: { $0.identifier.lowercased() == "drink" }) {
                cont.resume(returning: Float(drink.confidence))
            } else {
                cont.resume(returning: 0)
            }
        }
        request.imageCropAndScaleOption = .centerCrop
        let handler = VNImageRequestHandler(ciImage: ci, options: [:])
        do { try handler.perform([request]) }
        catch { cont.resume(throwing: error) }
    }
}
```

Notes:
- The previously planned "binary inversion fallback" (`1 - first.confidence`) is intentionally removed. It was fragile because the highest-confidence observation could itself be the `"drink"` class, which would invert the score in the wrong direction. Now: identifier lookup succeeds → use it; fails → 0.
- A `TODO` comment must flag that the exact model output schema (i.e., that the drink class identifier is literally `"drink"`) needs confirmation from whoever trained the CreateML model.

### 3.6 `classifyCategory(_:)` — ranking & distribution

```swift
private func classifyCategory(_ stickers: [Sticker]) -> [Sticker] {
    let n = stickers.count
    guard n > 0 else { return [] }

    // 1) Compute per-sticker score and stash with original index.
    struct Scored { let index: Int; var sticker: Sticker; let score: Float }
    var scored: [Scored] = stickers.enumerated().map { (idx, s) in
        var copy = s
        let base = labelScore(s.labels)
        let bonus = mainSuitabilityBonus(for: s.imageWithoutStroke) // < 1.0
        let total = base + bonus
        copy.score = total
        return Scored(index: idx, sticker: copy, score: total)
    }

    // 2) Rank descending. Ties broken by original index (stable).
    scored.sort { lhs, rhs in
        if lhs.score != rhs.score { return lhs.score > rhs.score }
        return lhs.index < rhs.index
    }

    // 3) Distribute slots.
    let (mainCount, subCount): (Int, Int)
    switch n {
    case 1...3: (mainCount, subCount) = (1, max(0, n - 1))
    case 4...6: (mainCount, subCount) = (1, 2)
    case 7...9: (mainCount, subCount) = (1, 3)
    default:    (mainCount, subCount) = (1, 3) // >9 falls into largest bucket
    }

    for i in 0..<scored.count {
        if i < mainCount {
            scored[i].sticker.category = .main
        } else if i < mainCount + subCount {
            scored[i].sticker.category = .sub
        } else {
            scored[i].sticker.category = .decoration
        }
    }

    // 4) Restore original order.
    scored.sort { $0.index < $1.index }
    return scored.map(\.sticker)
}
```

### 3.7 `labelScore(_:)` — additive label weighting

```swift
private func labelScore(_ labels: Set<Sticker.StickerLabel>) -> Float {
    var s: Float = 0
    if labels.contains(.people) { s += 8 }
    if labels.contains(.animal) { s += 4 }
    if labels.contains(.food)   { s += 2 }
    if labels.contains(.drink)  { s += 1 }
    // .other contributes 0
    return s
}
```

### 3.8 `mainSuitabilityBonus(for:)` — sub-1.0 image-quality bonus

The user spec calls for a bonus strictly less than 1.0 derived from sticker image "size and sharpness." We compose two normalized metrics and weight them so the total is always in `[0, 1)`:

```swift
private func mainSuitabilityBonus(for image: UIImage) -> Float {
    // Metric 1 — relative size. Pixel area normalized against an upper bound
    //            (e.g., 1024x1024 = 1,048,576 px). Capped at 1.0 then scaled.
    let area = Float(image.size.width * image.size.height * image.scale * image.scale)
    let sizeNorm = min(area / 1_048_576, 1)              // 0...1

    // Metric 2 — sharpness via Laplacian variance on a downscaled CGImage.
    //            Larger variance = sharper edges.
    let sharpNorm = laplacianVarianceNormalized(image)   // 0...1

    // Weight: size 0.4, sharpness 0.5 → max 0.9, strictly < 1.0.
    let bonus = 0.4 * sizeNorm + 0.5 * sharpNorm
    return min(bonus, 0.99)
}
```

`laplacianVarianceNormalized(_:)` implementation (helper):
1. Downscale to 128×128 grayscale via CoreImage (`CIFilter.colorControls` saturation 0, `CIFilter.lanczosScaleTransform`).
2. Apply `CIFilter.convolution3X3` with a Laplacian kernel `[0,1,0, 1,-4,1, 0,1,0]`.
3. Render to a `CGImage`, read pixel buffer, compute variance of grayscale values.
4. Normalize against an empirical reference (e.g., `variance / 5000`, clamped to 1.0). Tunable constant documented inline.

If sharpness is too expensive or complex for a first cut, ship a stub that returns `0.5` and leave a `// TODO: implement Laplacian variance` comment — the spec only requires "size and sharpness" combine into a sub-1.0 bonus, and tests AC8 do not require a specific bonus formula.

### 3.9 `ciImage(from:)` helper

```swift
private func ciImage(from uiImage: UIImage) throws -> CIImage {
    if let ci = uiImage.ciImage { return ci }
    if let cg = uiImage.cgImage { return CIImage(cgImage: cg) }
    throw ClassificationError.invalidImage
}

enum ClassificationError: Error {
    case invalidImage
    case modelOutputUnreadable
}
```

### 3.10 Error handling

- All Vision/CoreML throwables propagate via `async throws`.
- `classify(_:)` does NOT catch errors — if any sticker fails, the whole call throws. This is the conservative default; if the product wants partial results, switch to per-sticker `Result` (out of scope for this plan).
- `withCheckedThrowingContinuation` is used for the legacy `VNCoreMLRequest` path. Continuation must be resumed exactly once on all branches — covered by the success/error/empty fallbacks above.

### 3.11 Concurrency

- Phase A uses `withThrowingTaskGroup` to run up to N=9 Vision requests in parallel.
- Vision/CoreML are thread-safe for distinct requests. The shared `VNCoreMLModel` is read-only and safe to share across tasks.
- Phase B is synchronous and fast (< 1 ms for 9 stickers; the heavy work is the sharpness CIFilter — acceptable on main if called from `Task`, but we keep it inside the `async` chain).

---

## 4. File References

| Action | Path | Notes |
|---|---|---|
| **Modify** | `ui_F/C3_QA/C3_QA/Features/Classification/StickerClassifier.swift` | Replace contents per Section 3. |
| Keep as-is | `ui_F/C3_QA/C3_QA/Features/PhotoSelection/Models/Sticker.swift` | Read-only dependency. |
| Keep as-is | `ui_F/C3_QA/C3_QA/Features/PhotoSelection/Models/Background.swift` | Not relevant to classifier. |
| Keep as-is | `ui_F/C3_QA/C3_QA/Features/Home/HomeView.swift` | Not relevant. |
| (Optional) | `ui_F/C3_QA/C3_QA/Features/Classification/LabelTaxonomy.swift` | Only if the taxonomy literal makes the main file unreadable (> ~400 lines). Default: keep inline. |

---

## 5. Risks & Mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| **R1 — Drink tier ambiguity** | User spec doesn't clearly distinguish middle vs minor under drink. Wrong assignment changes max raw score (2.1 vs 2.6) and could miss the 1.2 combined threshold. | **Decision logged:** drink's only subordinate cluster is treated as middle tier (weight 0.7), minor is empty. Documented inline in source as `// Plan decision: see sticker-classifier.md §3.2`. |
| **R2 — `Set<StickerLabel>` loses insertion order** | Downstream consumers can't know which label "won." | Acceptable: spec models `labels` as a Set, implying order is not meaningful. If callers need ordering, the `score` field can be split per label in a future change. Flag in code as `// labels is Set — order intentionally not preserved`. |
| **R3 — UIImage → CIImage conversion failures** | A sticker with only a `cgImage` view but no `ciImage` could fall through; one without either crashes. | `ciImage(from:)` helper checks both, throws `ClassificationError.invalidImage` if neither. Caller sees `async throws`. |
| **R4 — Custom CreateML model output schema unknown** | If the model emits regression or uses a different label than `"drink"`, our extractor returns 0 silently. | Implementation does happy-path lookup by `"drink"` identifier, then returns 0 (no binary inversion — intentionally removed for predictability). A `// TODO: confirm with model author` comment must accompany this code. Verification step V4 below explicitly checks this. |
| **R4b — Model is nil at construction** | Callers may build a classifier before the CreateML model is loaded (e.g., during app launch or on simulator). Without a fallback, drink judgment would crash or be undefined. | `model` is declared `VNCoreMLModel?`. When `nil`, `customDrinkScore` returns the fixed constant `missingModelDrinkScore = 0.2` synchronously. Documented in §3.5 and AC4. |
| **R4c — Wasted CoreML calls on non-drink stickers** | Original plan called `customDrinkScore` for every sticker, even when Vision's drink score was 0 (where drink can never meet the 1.2 threshold). | §3.4 step 6 adds a short-circuit: if `visionDrink == 0`, skip `customDrinkScore` entirely. Saves up to ~9 CoreML invocations per `classify` call. |
| **R5 — "Main suitability" is subjective** | Spec only constrains the bonus to < 1.0. Picking metrics is up to us. | Plan §3.8 defines two metrics (relative pixel area, Laplacian-variance sharpness) with explicit weights (0.4 + 0.5 = 0.9 max). Tunable constants live as `private static let`. A stub returning 0.5 is acceptable for first cut. |
| **R6 — Sequential Vision calls would be slow** | 9 stickers × ~200 ms ≈ 1.8 s blocking. | Phase A uses `withThrowingTaskGroup` for parallel execution. Index is captured per task so original order is preserved on output. |
| **R7 — iOS 18+ `ClassifyImageRequest` is new API** | If toolchain or deployment target is below iOS 18, build fails. | Project file dated 2026; spec explicitly says iOS 18+. If the build target is lower, fallback is the older `VNClassifyImageRequest` + `VNImageRequestHandler`. Verification V1 catches this. |
| **R8 — Empty results / no label crosses threshold** | `labels` Set could be empty, violating downstream assumptions that it has ≥ 1 element. | Always insert `.other` if Set is empty after Phase A. Covered in AC7. |
| **R9 — N=0 input** | `withThrowingTaskGroup` over empty range still works, but `classifyCategory` divides by counts. | `classify(_:)` returns `[]` immediately if input is empty. |
| **R10 — N > 9 input** | Out of spec, but defensive. | Distribution switch falls through to `(1, 3)`, so excess become decoration. |
| **R11 — Label taxonomy minor lists incomplete** | The user spec abbreviates animal/food minor lists with "etc." — our hand-transcribed list will likely miss exemplars. | Plan section 3.2 explicitly calls out that minor sets are seeded with the named exemplars; a code comment `// TODO: transcribe full label catalog from Apple Vision iOS 18 docs` must accompany them. Missing minor entries reduce recall but never produce false positives (they default to 0 contribution). |

---

## 6. Verification Steps

| # | Step | Pass condition |
|---|---|---|
| **V1 — Build** | Build the Xcode project (cmd-B or `xcodebuild -scheme C3_QA build`). | 0 errors, 0 warnings in `StickerClassifier.swift`. |
| **V2 — Static review** | Read the final source against AC1–AC11. | Every AC checkbox satisfied. |
| **V3 — Mock unit test (manual)** | In a Swift Playground or temporary test target, construct 3 mock `Sticker` values with synthesized `UIImage`s (solid colors → likely classify as `.other`), build a stub `VNCoreMLModel` from any bundled `.mlmodelc`, call `await classifier.classify(stickers)`. | Returns 3 stickers, exactly 1 has `category == .main`, exactly 2 have `category == .sub`, none have `.decoration`, no crash. |
| **V4 — Custom model probe** | Print `request.results` types in `customDrinkScore` once during dev. | Confirm `[VNClassificationObservation]` with identifier `"drink"` (or document actual schema and adjust extractor). |
| **V5 — Boundary distribution** | Run V3-style test with N = 1, 3, 4, 6, 7, 9. | Counts match AC8 for every N. |
| **V6 — Drink threshold** | Construct a sticker whose vision drink score is ~0.9 and stub custom model returns 0.4 → combined 1.3 → drink should be in `labels`. Then stub custom returns 0.1 → 1.0 < 1.2 → drink should NOT be in `labels`. | Both cases observed correctly. |
| **V6b — Nil model fallback** | Instantiate `StickerClassifier(model: nil)` and probe `customDrinkScore` via a sticker whose Vision drink score is ~1.05. Combined = 1.05 + 0.2 = 1.25 ≥ 1.2 → drink should be in `labels`. Then probe a sticker with Vision drink ~0.95 → 0.95 + 0.2 = 1.15 < 1.2 → drink should NOT be in `labels`. | Both cases observed; no CoreML calls occur. |
| **V6c — Short-circuit verification** | Run with a sticker whose Vision drink score is exactly 0. Instrument `customDrinkScore` with a counter or `print`. | The CoreML invocation path is NOT entered for that sticker; `.drink` is NOT in `labels`. |
| **V7 — Empty labels fallback** | Stub Vision to return observations whose identifiers are not in any taxonomy set. | `labels == [.other]`. |
| **V8 — Concurrency safety** | Run V3 with N=9 multiple times in succession (loop 20×). | No crashes, no data races (run under Thread Sanitizer). |
| **V9 — Architect review** | Hand off to `architect-medium` after implementation. | Architect confirms tier math, drink rule, distribution, and concurrency model match this plan. |

---

## 7. Implementation Order (TODOs for executor)

1. Replace `StickerClassifier.swift` body with the structure in §3.1.
2. Add `LabelTier` struct and `taxonomy` static dictionary per §3.2.
3. Add tunable constants and `ClassificationError` enum (§3.10).
4. Implement `ciImage(from:)` helper (§3.9).
5. Implement `customDrinkScore(for:)` (§3.5).
6. Implement `classifyLabels(for:)` (§3.4).
7. Implement `labelScore(_:)` (§3.7).
8. Implement `mainSuitabilityBonus(for:)` — start with stub `return 0.5`, leave TODO for Laplacian metric (§3.8).
9. Implement `classifyCategory(_:)` (§3.6).
10. Implement public `classify(_:)` orchestrator with `TaskGroup` (§3.3).
11. Run V1 (build) and V2 (static review).
12. Hand off to architect-medium for verification (V9).

---

## 8. Commit Strategy

Single feature commit on `feature/classification-logic`:

```
feat(classification): implement two-phase StickerClassifier

- Tier-weighted Vision ClassifyImageRequest aggregation (major 1.4 / middle 0.7 / minor 0.5, per-tier cap 1.0)
- Drink rule with combined custom-model threshold (1.2)
- Count-based main/sub/decoration distribution (1-3, 4-6, 7-9)
- Parallel per-sticker labeling via TaskGroup
```

No changes to `Sticker.swift`, `Background.swift`, or any view.

---

## 9. Out of Scope

- Unit test target additions (manual verification only per V3).
- Full transcription of Apple's Vision iOS 18 label catalog into minor lists — seeded with exemplars + TODO.
- A real Laplacian-variance sharpness metric — stub returning 0.5 is acceptable; can be tightened in a follow-up.
- Partial-result tolerance (one failing sticker currently fails the whole call).
- UI integration / call-site changes in `HomeView` or elsewhere.

---

PLAN_READY: .omc/plans/sticker-classifier.md
