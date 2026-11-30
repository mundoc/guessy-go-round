import CoreHaptics
import AudioToolbox

/// Plays navigator.vibrate() patterns (a number, or [on, off, on, ...] in ms)
/// with Core Haptics, falling back to the plain system vibration.
final class Haptics {
    private var engine: CHHapticEngine?

    init() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        engine = try? CHHapticEngine()
        engine?.isAutoShutdownEnabled = true
        engine?.resetHandler = { [weak self] in try? self?.engine?.start() }
        engine?.playsHapticsOnly = true
    }

    func play(pattern raw: Any) {
        let ms: [Double]
        if let n = raw as? NSNumber { ms = [n.doubleValue] }
        else if let a = raw as? [NSNumber] { ms = a.map(\.doubleValue) }
        else { return }
        guard ms.contains(where: { $0 > 0 }) else { return }  // vibrate(0) / [] = cancel

        guard let engine else {
            AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
            return
        }

        var events: [CHHapticEvent] = []
        var t = 0.0
        for (i, value) in ms.prefix(20).enumerated() {
            let seconds = max(0, min(value, 5000)) / 1000
            if i % 2 == 0, seconds > 0 {
                events.append(CHHapticEvent(
                    eventType: .hapticContinuous,
                    parameters: [
                        CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
                        CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.4),
                    ],
                    relativeTime: t, duration: seconds))
            }
            t += seconds
        }

        do {
            try engine.start()
            let player = try engine.makePlayer(with: CHHapticPattern(events: events, parameters: []))
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
        }
    }
}
