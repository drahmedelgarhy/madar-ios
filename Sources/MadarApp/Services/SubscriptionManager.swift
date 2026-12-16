import Foundation
import StoreKit

@Observable
@MainActor
final class SubscriptionManager {
    static let monthlyProductID = "com.madarlife.pro.monthly"
    static let yearlyProductID = "com.madarlife.pro.yearly"
    static let allProductIDs = [monthlyProductID, yearlyProductID]

    var products: [Product] = []
    var purchasedProductIDs: Set<String> = []
    var isLoading: Bool = false
    var statusMessage: String?

    var isPro: Bool {
        !purchasedProductIDs.isEmpty
    }

    @ObservationIgnored nonisolated(unsafe) private var transactionListener: Task<Void, Never>?

    init() {
        transactionListener = listenForTransactions()
        Task {
            await loadProducts()
            await refreshEntitlements()
        }
    }

    deinit {
        transactionListener?.cancel()
    }

    func loadProducts() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let fetched = try await Product.products(for: Self.allProductIDs)
            self.products = fetched.sorted(by: { $0.price < $1.price })
        } catch {
            self.statusMessage = "تعذر تحميل تفاصيل الباقات حالياً. تحقق من الاتصال بمتجر App Store."
        }
    }

    func purchase(_ product: Product) async -> Bool {
        isLoading = true
        statusMessage = nil
        defer { isLoading = false }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await transaction.finish()
                await refreshEntitlements()
                statusMessage = "تم تفعيل اشتراك مدار برو بنجاح."
                return true
            case .userCancelled:
                return false
            case .pending:
                statusMessage = "عملية الشراء قيد الموافقة. سيتم التفعيل فور التأكيد."
                return false
            @unknown default:
                return false
            }
        } catch {
            statusMessage = "لم تكتمل عملية الشراء: \(error.localizedDescription)"
            return false
        }
    }

    func restorePurchases() async {
        isLoading = true
        statusMessage = nil
        defer { isLoading = false }

        do {
            try await AppStore.sync()
            await refreshEntitlements()
            statusMessage = isPro ? "تمت استعادة اشتراك مدار برو بنجاح." : "لا توجد مشتريات نشطة مرتبطة بهذا الحساب."
        } catch {
            statusMessage = "تعذرت استعادة المشتريات: \(error.localizedDescription)"
        }
    }

    func refreshEntitlements() async {
        var activeIDs: Set<String> = []
        for await result in Transaction.currentEntitlements {
            if let transaction = try? checkVerified(result),
               transaction.revocationDate == nil {
                activeIDs.insert(transaction.productID)
            }
        }
        self.purchasedProductIDs = activeIDs
    }

    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                if let transaction = try? self?.checkVerifiedNonisolated(result) {
                    await transaction.finish()
                    await self?.refreshEntitlements()
                }
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreKitError.notEntitled
        case .verified(let safe):
            return safe
        }
    }

    nonisolated private func checkVerifiedNonisolated<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreKitError.notEntitled
        case .verified(let safe):
            return safe
        }
    }
}
