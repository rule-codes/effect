#if Dependency
    public import Dependency

    extension Effect.Yield {

        public struct Handler: Effect.Handler.`Protocol`, Sendable, Witness.`Protocol` {
            private let _handle: @Sendable () async -> Void

            public init(_ handle: @escaping @Sendable () async -> Void) {
                self._handle = handle
            }
        }
    }

    extension Effect.Yield.Handler {

        public func handle(
            _ effect: borrowing Effect.Yield,
            continuation: consuming Effect.Continuation.One<Void, Never>
        ) async {
            await _handle()
            await continuation.resume()
        }
    }

    extension Effect.Yield.Handler {

        public static let live = Effect.Yield.Handler {
            // swift-linter:disable:next task sleep
            // REASON: the yield effect is a cooperative suspension point; its live handler is exactly `Task.yield()`.
            await Task.yield()
        }
    }
#endif
