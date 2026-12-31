#if os(iOS)
import CoreGraphics

/// Small deterministic generator, so a drawing (a map glyph) always looks the same.
struct SeededRandom {
    private var state: UInt64

    init(seed: String) {
        state = seed.unicodeScalars.reduce(UInt64(1469598103934665603)) { ($0 ^ UInt64($1.value)) &* 1099511628211 }
    }

    mutating func next() -> CGFloat {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        z ^= z >> 31
        return CGFloat(z % 10_000) / 10_000
    }

    mutating func next(in range: ClosedRange<Double>) -> Double {
        range.lowerBound + Double(next()) * (range.upperBound - range.lowerBound)
    }
}
#endif
