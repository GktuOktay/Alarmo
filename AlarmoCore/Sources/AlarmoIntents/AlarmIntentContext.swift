import Foundation
import SwiftData

public actor AlarmIntentContext {
    public static let shared = AlarmIntentContext()
    private var container: ModelContainer?

    private init() {}

    public func register(_ container: ModelContainer) {
        self.container = container
    }

    public var current: ModelContainer? { container }
}
