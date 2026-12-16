import Foundation
import LocalAuthentication

@Observable
@MainActor
final class BiometricLockManager {
    private static let enabledKey = "madar.journal.faceid.enabled.v1"

    var isLockEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isLockEnabled, forKey: Self.enabledKey)
            if !isLockEnabled {
                isUnlocked = true
            }
        }
    }

    var isUnlocked: Bool = false
    var authErrorMessage: String?

    init() {
        let saved = UserDefaults.standard.bool(forKey: Self.enabledKey)
        self.isLockEnabled = saved
        self.isUnlocked = !saved
    }

    var biometricName: String {
        let ctx = LAContext()
        var error: NSError?
        _ = ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
        switch ctx.biometryType {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        default: return "رمز قفل الجهاز"
        }
    }

    func lockIfNeeded() {
        if isLockEnabled {
            isUnlocked = false
        }
    }

    func unlock() async {
        authErrorMessage = nil
        let ctx = LAContext()
        ctx.localizedCancelTitle = "إلغاء"
        var authError: NSError?

        guard ctx.canEvaluatePolicy(.deviceOwnerAuthentication, error: &authError) else {
            // Device without passcode/biometry falls back cleanly
            isUnlocked = true
            return
        }

        do {
            let success = try await ctx.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: "افتح مفكرتك الخاصة في مدار"
            )
            isUnlocked = success
        } catch {
            authErrorMessage = "تعذر التحقق من الهوية. يمكنك المحاولة مجدداً."
        }
    }
}
