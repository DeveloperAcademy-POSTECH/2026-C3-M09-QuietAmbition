//
//  StickerClassifier.swift
//  C3_QA
//
//  Created by Sunghyun Kim on 6/3/26.
//
//  Two-phase sticker classifier.
//  Phase A: per-sticker label assignment via iOS 18 ClassifyImageRequest with
//           tier-weighted aggregation, plus a drink-specific rule that combines
//           Vision's drink score with an optional custom CoreML model.
//  Phase B: rank by score and distribute main / sub / decoration slots based on N.
//
//  See: .omc/plans/sticker-classifier.md
//

import Vision
import CoreML
import SwiftUI
import CoreImage

// MARK: - Errors

enum ClassificationError: Error {
    case invalidImage
    case modelOutputUnreadable
}

// MARK: - Classifier

final class StickerClassifier {

    // MARK: Stored

    /// Optional custom CreateML drink model. When `nil`, `customDrinkScore`
    /// returns a fixed fallback of `missingModelDrinkScore` (0.2).
    private let model: VNCoreMLModel?

    // MARK: Tunables

    private static let majorWeight: Float = 1.4
    private static let middleWeight: Float = 0.7
    private static let minorWeight: Float = 0.5
    private static let tierCap: Float = 1.0
    private static let labelThreshold: Float = 1.0
    private static let drinkCombinedThreshold: Float = 1.2
    private static let missingModelDrinkScore: Float = 0.2

    // Main-suitability bonus tunables. Calibrated against measured sticker samples
    // (high group mean variance ≈ 1998, area ≈ 9.2M px; low group mean variance ≈ 1190,
    // area ≈ 333K px). Total max = 0.9, preserving the plan's "< 1.0" invariant.
    private static let bonusAreaReferencePx: Float = 8_000_000
    private static let bonusVarianceReference: Float = 2_500
    private static let bonusSizeWeight: Float = 0.5
    private static let bonusSharpnessWeight: Float = 0.4

    // Shared CIContext for converting ciImage-backed UIImages to CGImage during
    // the sharpness pass. Reused across all classify calls to avoid the per-call
    // init cost. CIContext is thread-safe per Apple docs.
    private static let renderContext = CIContext(options: nil)

    // MARK: Tier helper type

    private struct LabelTier {
        let major: Set<String>
        let middle: Set<String>
        let minor: Set<String>
    }

    // MARK: Label taxonomy
    //
    // Identifiers come from Apple's Vision iOS 18 classification label catalog
    // and are matched case-insensitively (we lowercase the observation identifier
    // before lookup). `.other` is intentionally not in the taxonomy — it is a
    // fallback label inserted when no target meets its threshold.
    //
    // Plan decision (R1, §3.2): drink's only subordinate cluster is treated as
    // middle tier (weight 0.7); drink's minor set is empty.
    //
    // TODO: transcribe full Apple Vision iOS 18 label catalog into the animal
    // and food minor sets. Current seeds are the named exemplars only; missing
    // minor entries reduce recall but never create false positives.
    private static let taxonomy: [Sticker.StickerLabel: LabelTier] = [
        .people: LabelTier(
            major: ["people"],
            middle: ["adult", "teen", "child", "baby"],
            minor: []
        ),
        .animal: LabelTier(
            major: ["animal"],
            middle: [
                "mammal", "marsupial", "ungulates", "canine", "feline",
                "rodent", "reptile", "bird", "fish", "insect", "arachnid",
                "arthropods", "cephalopod", "cetacean", "gastropod",
                "mollusk", "shellfish"
            ],
            minor: [
                "adult_cat", "cat", "kitten", "lion", "tiger", "leopard", "cheetah",
                "cougar", "lynx", "bobcat",
                
                "dog", "pomeranian", "corgi", "chihuahua", "collie",
                "australian_shepherd", "basenji", "basset", "beagle",
                "bernese_mountain", "bichon", "bulldog", "dachshund", "dalmatian",
                "doberman", "german_shepherd", "greyhound", "hound", "husky",
                "irish_wolfhound", "jack_russell_terrier", "malamute", "malinois",
                "mastiff", "newfoundland", "pitbull", "poodle", "pug", "retriever",
                "ridgeback", "rottweiler", "saint_bernard", "schnauzer", "setter",
                "sheepdog", "spaniel", "terrier", "vizsla", "weimaraner",
                
                "fox", "coyote_wolf", "hyena", "bear", "panda", "raccoon", "skunk",
                "otter", "ferret", "prairie_dog", "squirrel", "hamster", "gerbil",
                "rat", "chinchilla", "porcupine", "rabbit", "hedgehog",
                
                "horse", "donkey", "zebra", "cow", "bison", "boar", "pig", "goat",
                "sheep", "deer", "elk", "moose", "camel", "llama", "giraffe",
                "kangaroo", "koala", "lemur", "elephant", "hippopotamus",
                "rhinoceros",
                
                "seal", "sealion", "walrus", "whale", "dolphin",
                
                "alligator_crocodile", "chameleon", "gecko", "iguana", "lizard",
                "monitor_lizard", "python", "snake", "snake_other", "rattlesnake",
                "tortoise", "turtle", "frog", "toad", "dinosaur",
                
                "parrot", "parakeet", "cockatoo", "hummingbird", "eagle",
                "peregrine", "raptor", "owl", "ostrich", "penguin", "peacock",
                "pelican", "pigeon", "dove", "gull", "heron", "flamingo", "swan",
                "sparrow", "raven", "sandpiper", "stork", "toucan", "vulture",
                "puffin", "woodpecker",
                
                "anchovy", "angelfish", "barracuda", "clownfish", "goldfish",
                "guppy", "koi", "lionfish", "mackerel", "puffer_fish", "salmon",
                "sardine", "seabass", "seahorse", "shark", "snapper", "stingray",
                "sunfish", "swordfish", "trout", "tuna",
                
                "clam", "conch", "crab", "jellyfish", "lobster", "mussel",
                "oyster", "scallop", "starfish", "urchin", "barnacle",
                
                "ant", "bee", "butterfly", "caterpillar", "centipede", "dragonfly",
                "ladybug", "millipede", "moth", "scarab", "scorpion", "spider",
                "worm"
            ]
        ),
        .food: LabelTier(
            major: ["food"],
            middle: [
                "fruit", "vegetable", "dessert", "seafood", "meat",
                "poultry", "baked_goods", "frozen_dessert"
            ],
            minor: [
                "almond", "apple", "apricot", "artichoke", "arugula", "asparagus",
                "avocado", "banana", "bean", "beet", "bell_pepper", "berry",
                "blackberry", "blueberry", "broccoli", "cantaloupe", "carrot",
                "cashew", "cauliflower", "celery", "cherry", "chestnut", "chives",
                "citrus_fruit", "coconut", "corn", "cranberry", "cucumber", "daikon",
                "dill", "durian", "edamame", "eggplant", "fig", "garlic", "grain",
                "grape", "grapefruit", "green_beans", "guava", "habanero", "herb",
                "honeydew", "jalapeno", "kiwi", "kohlrabi", "leek", "lemon",
                "lemongrass", "lettuce", "lime", "lychee", "macadamia", "mandarine",
                "mango", "mangosteen", "melon", "mushroom", "nectarine", "nut",
                "onion", "oranges", "papaya", "passionfruit", "pea", "peach",
                "peanut", "pear", "pecan", "pepper_veggie", "persimmon", "pickle",
                "pineapple", "pistachio", "plum", "pomegranate", "potato",
                "pumpkin", "quinoa", "radish", "rambutan", "raspberry", "rhubarb",
                "rice", "seaweed", "sesame", "spinach", "starfruit",
                "sunflower_seeds", "taro", "tomato", "turmeric", "wasabi",
                "watermelon", "wheat", "zucchini",
                
                "anchovy", "bacon", "beef", "clam", "crab", "egg", "ham", "lobster",
                "mackerel", "mussel", "oyster", "pepperoni", "roe", "salami",
                "salmon", "sardine", "sausage", "scallop", "seabass", "shellfish",
                "shellfish_prepared", "spareribs", "steak", "tuna", "yolk",
                
                "antipasti", "bagel", "baklava", "biryani", "biscotti", "biscuit",
                "birthday_cake", "bread", "brownie", "bruschetta", "burrito",
                "cake", "cake_regular", "candy", "candy_cane", "candy_other",
                "caprese", "caramel", "casserole", "cereal", "cheese", "cheesecake",
                "chewing_gum", "chocolate", "chocolate_chip", "coleslaw", "cookie",
                "crepe", "croissant", "cupcake", "curry", "donut", "dumpling",
                "falafel", "flan", "fondue", "fried_chicken", "fried_egg", "fries",
                "fruitcake", "gingerbread", "grilled_chicken", "guacamole", "gyoza",
                "hamburger", "hotdog", "hummus", "ice_cream", "jello", "jelly",
                "kebab", "lollipop", "marshmallow", "matzo", "meatball", "muffin",
                "mustard", "naan", "nachos", "oatmeal", "omelet", "paella",
                "pancake", "pasta", "pastry", "pie", "pierogi", "pita", "pizza",
                "popcorn", "popsicle", "pretzel", "pudding", "quesadilla", "ramen",
                "risotto", "salad", "samosa", "sandwich", "satay", "sauerkraut",
                "scone", "scrambled_eggs", "shawarma", "souffle", "soup",
                "souvlaki", "spaghetti", "springroll", "stir_fry", "strudel",
                "sugar_cube", "sushi", "tabbouleh", "taco", "taffy",
                "tapioca_pearls", "tapas", "tempura", "teriyaki", "tiramisu",
                "tortilla", "waffle", "wedding_cake", "white_bread", "wonton",
                "yogurt",
                
                "seasonings", "spice", "condiment", "honey", "butter"
            ]
        ),
        .drink: LabelTier(
            major: ["drink"],
            // Plan decision: drink's single subordinate cluster is treated as
            // middle tier (weight 0.7). See .omc/plans/sticker-classifier.md §3.2.
            middle: [
                "beer", "bubble_tea", "cocktail", "coffee", "juice", "liquor",
                "margarita", "martini", "milkshake", "mojito", "red_wine",
                "sangria", "smoothie", "soda", "sparkling_wine", "tea_drink",
                "tequila", "white_wine", "wine"
            ],
            minor: []
        )
    ]

    // MARK: Init

    init(model: VNCoreMLModel?) {
        self.model = model
    }

    // MARK: - Public entry

    /// Classifies an array of stickers in two phases:
    /// Phase A — assign `labels` (and pre-set defaults) per sticker, in parallel.
    /// Phase B — compute `score` and assign `category` based on ranking + N-bucket distribution.
    ///
    /// Returns the stickers in their original input order, mutated with new
    /// `labels`, `score`, and `category` values.
    func classify(_ stickers: [Sticker]) async throws -> [Sticker] {
        guard !stickers.isEmpty else { return [] }

        // Phase A — parallel per-sticker labeling. We preserve original input
        // order by tagging each task with its input index.
        let labeled: [Sticker] = try await withThrowingTaskGroup(
            of: (Int, Sticker).self
        ) { group -> [Sticker] in
            for (index, sticker) in stickers.enumerated() {
                group.addTask { [self] in
                    let updated = try await self.classifyLabels(for: sticker)
                    return (index, updated)
                }
            }
            var buffer: [Sticker?] = Array(repeating: nil, count: stickers.count)
            for try await (index, sticker) in group {
                buffer[index] = sticker
            }
            return buffer.compactMap { $0 }
        }

        // Phase B — synchronous category assignment.
        return classifyCategory(labeled)
    }

    // MARK: - Phase A: per-sticker labeling

    /// Runs Vision's ClassifyImageRequest on the sticker image and aggregates
    /// tier-weighted confidences against the taxonomy. The drink label uses an
    /// additional combined-threshold rule that mixes Vision's drink score with
    /// the custom CoreML model output.
    private func classifyLabels(for sticker: Sticker) async throws -> Sticker {
        let ci = try ciImage(from: sticker.imageWithoutStroke)

        // iOS 18+ Vision Swift API.
        let request = ClassifyImageRequest()
        let observations = try await request.perform(on: ci)
        let top10 = Array(observations.prefix(10))

        // Per-target tier sums.
        var scores: [Sticker.StickerLabel: Float] = [:]
        for (target, tier) in Self.taxonomy {
            var majorSum: Float = 0
            var middleSum: Float = 0
            var minorSum: Float = 0
            for obs in top10 {
                let id = obs.identifier.lowercased()
                let conf = Float(obs.confidence)
                if tier.major.contains(id) {
                    majorSum += conf
                } else if tier.middle.contains(id) {
                    middleSum += conf
                } else if tier.minor.contains(id) {
                    minorSum += conf
                }
            }
            let cap = Self.tierCap
            if target == .animal {
                let capped =
                min(majorSum,  cap) * Self.majorWeight * 2 +
                min(middleSum, cap) * Self.middleWeight * 1.5 +
                min(minorSum,  cap) * Self.minorWeight
                scores[target] = capped
            } else {
                let capped =
                min(majorSum,  cap) * Self.majorWeight +
                min(middleSum, cap) * Self.middleWeight +
                min(minorSum,  cap) * Self.minorWeight
                scores[target] = capped
            }
        }

        // Build the result label set.
        // labels is a Set — order is intentionally not preserved.
        var resultLabels: Set<Sticker.StickerLabel> = []

        // Non-drink targets — straight threshold check.
        for target in scores.keys where target != .drink {
            if (scores[target] ?? 0) >= Self.labelThreshold {
                resultLabels.insert(target)
            }
        }

        // Drink — combined-threshold rule with custom-model short-circuit.
        let visionDrink = scores[.drink] ?? 0
        if visionDrink > 0 {
            // Even if customDrink were its maximum (1.0), combined with a
            // Vision drink of 0 would still be 1.0 < 1.2. So when Vision drink
            // contributed nothing, skip the custom-model call entirely.
            let customDrink = try await customDrinkScore(for: sticker.imageWithoutStroke)
            if (visionDrink + customDrink) >= Self.drinkCombinedThreshold {
                resultLabels.insert(.drink)
            }
        }

        // Fallback so labels is never empty.
        if resultLabels.isEmpty {
            resultLabels.insert(.other)
        }

        // Sticker is a value-type struct — mutate a copy and return it.
        var updated = sticker
        updated.labels = resultLabels
        return updated
    }

    // MARK: - Custom CoreML drink probe

    /// Returns a 0.0–1.0 drink confidence from the custom CreateML model.
    ///
    /// Behavior:
    /// - If `model == nil` → returns the fixed `missingModelDrinkScore` (0.2).
    /// - Else → runs a `VNCoreMLRequest`, looks up the observation whose
    ///   identifier is literally `"drink"` (case-insensitive). If absent, returns 0.
    ///
    /// TODO: confirm with CreateML model author that the drink class identifier
    /// is literally "drink". If the model uses a different label, update the
    /// identifier filter below.
    private func customDrinkScore(for image: UIImage) async throws -> Float {
        guard let model = model else {
            return Self.missingModelDrinkScore
        }

        let ci = try ciImage(from: image)
        return try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Float, Error>) in
            let request = VNCoreMLRequest(model: model) { request, error in
                if let error = error {
                    cont.resume(throwing: error)
                    return
                }
                let observations = (request.results as? [VNClassificationObservation]) ?? []
                if let drink = observations.first(where: { $0.identifier.lowercased() == "drink" }) {
                    cont.resume(returning: Float(drink.confidence))
                    return
                }
                cont.resume(returning: 0)
            }
            request.imageCropAndScaleOption = .centerCrop

            let handler = VNImageRequestHandler(ciImage: ci)
            do {
                try handler.perform([request])
            } catch {
                cont.resume(throwing: error)
            }
        }
    }

    // MARK: - Phase B: category distribution

    /// Computes per-sticker scores and assigns `.main` / `.sub` / `.decoration`
    /// categories based on rank and N-bucket distribution. Returns stickers in
    /// the original input order with mutated `score` and `category`.
    private func classifyCategory(_ stickers: [Sticker]) -> [Sticker] {
        let n = stickers.count
        guard n > 0 else { return [] }

        struct Scored {
            let index: Int
            var sticker: Sticker
            let score: Float
        }

        // 1) Compute per-sticker score; write it onto the sticker copy.
        var scored: [Scored] = stickers.enumerated().map { (idx, s) in
            var copy = s
            let base = labelScore(s.labels)
            let bonus = mainSuitabilityBonus(for: s.imageWithoutStroke) // strictly < 1.0
            let total = base + bonus
            copy.score = total
            return Scored(index: idx, sticker: copy, score: total)
        }

        // 2) Rank descending. Stable tie-breaker by original index.
        scored.sort { lhs, rhs in
            if lhs.score != rhs.score { return lhs.score > rhs.score }
            return lhs.index < rhs.index
        }

        // 3) Distribute slots by count bucket.
        let mainCount: Int
        let subCount: Int
        switch n {
        case 1...3:
            mainCount = 1
            subCount = max(0, n - 1)
        case 4...6:
            mainCount = 1
            subCount = 2
        case 7...9:
            mainCount = 1
            subCount = 3
        default:
            // N > 9: defensive — fall into the largest bucket; excess become decoration.
            mainCount = 1
            subCount = 3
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

        // 4) Restore original input order.
        scored.sort { $0.index < $1.index }
        return scored.map { $0.sticker }
    }

    // MARK: - Scoring helpers

    /// Additive label weighting per spec.
    /// people=8, animal=4, food=2, drink=1, other=0.
    private func labelScore(_ labels: Set<Sticker.StickerLabel>) -> Float {
        var s: Float = 0
        if labels.contains(.people) { s += 8 }
        if labels.contains(.animal) { s += 4 }
        if labels.contains(.food)   { s += 2 }
        if labels.contains(.drink)  { s += 1 }
        // .other contributes 0.
        return s
    }

    /// Sub-1.0 "main suitability" bonus. Combines two metrics:
    ///   1. Relative pixel area — `min(pxArea / 8_000_000, 1.0)`
    ///   2. Sharpness — Laplacian variance on a 128×128 grayscale render,
    ///      normalized as `min(variance / 2500, 1.0)`.
    /// Weights: size 0.5 + sharpness 0.4 → strictly bounded above by 0.9.
    ///
    /// Empirical calibration (HEIF samples, n=5+5):
    ///   HIGH stickers → score 0.68–0.90
    ///   LOW stickers  → score 0.08–0.48
    /// The non-overlapping ranges let `classifyCategory` rank same-label stickers
    /// reliably by image quality.
    private func mainSuitabilityBonus(for image: UIImage) -> Float {
        let pxArea = pixelArea(of: image)
        let sizeNorm = min(pxArea / Self.bonusAreaReferencePx, 1.0)

        let variance = laplacianVariance(for: image)
        let sharpNorm = min(variance / Self.bonusVarianceReference, 1.0)

        return Self.bonusSizeWeight * sizeNorm
             + Self.bonusSharpnessWeight * sharpNorm
    }

    /// Pixel-space area of the UIImage. Prefers the underlying `cgImage` dimensions
    /// when available; falls back to `size * scale` for ciImage-backed UIImages.
    private func pixelArea(of image: UIImage) -> Float {
        if let cg = image.cgImage {
            return Float(cg.width) * Float(cg.height)
        }
        let w = Float(image.size.width) * Float(image.scale)
        let h = Float(image.size.height) * Float(image.scale)
        return w * h
    }

    /// Computes the variance of a 3×3 Laplacian response over a 128×128 grayscale
    /// render of `image`. Uses CoreGraphics to draw into a single-channel buffer,
    /// then applies the kernel [0,1,0, 1,-4,1, 0,1,0] over the inner 126×126 region.
    /// Returns 0 when the image cannot be rendered.
    private func laplacianVariance(for image: UIImage) -> Float {
        // 1) Obtain a CGImage. For ciImage-backed UIImages, render via the shared CIContext.
        let cg: CGImage
        if let direct = image.cgImage {
            cg = direct
        } else if let ci = image.ciImage,
                  let rendered = Self.renderContext.createCGImage(ci, from: ci.extent) {
            cg = rendered
        } else {
            return 0
        }

        // 2) Draw into a 128×128 grayscale 8-bit buffer.
        let side = 128
        let byteCount = side * side
        let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: byteCount)
        buffer.initialize(repeating: 0, count: byteCount)
        defer {
            buffer.deinitialize(count: byteCount)
            buffer.deallocate()
        }

        let colorSpace = CGColorSpaceCreateDeviceGray()
        guard let ctx = CGContext(
            data: buffer,
            width: side,
            height: side,
            bitsPerComponent: 8,
            bytesPerRow: side,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.none.rawValue
        ) else { return 0 }

        ctx.interpolationQuality = .high
        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: side, height: side))

        // 3) Apply Laplacian kernel and accumulate variance over the inner 126×126.
        var sum: Float = 0
        var sumSq: Float = 0
        var count = 0
        for y in 1..<(side - 1) {
            let row = y * side
            for x in 1..<(side - 1) {
                let i = row + x
                let center = Float(buffer[i])
                let response =
                    Float(buffer[i - side]) +
                    Float(buffer[i + side]) +
                    Float(buffer[i - 1]) +
                    Float(buffer[i + 1]) -
                    4 * center
                sum += response
                sumSq += response * response
                count += 1
            }
        }
        let n = Float(count)
        let mean = sum / n
        let variance = sumSq / n - mean * mean
        return max(0, variance)
    }

    // MARK: - Image helpers

    /// Converts a `UIImage` to a `CIImage`, preferring an existing CIImage view
    /// and falling back to constructing one from the CGImage. Throws if the
    /// UIImage has neither backing representation.
    private func ciImage(from uiImage: UIImage) throws -> CIImage {
        if let ci = uiImage.ciImage { return ci }
        if let cg = uiImage.cgImage { return CIImage(cgImage: cg) }
        throw ClassificationError.invalidImage
    }
}
