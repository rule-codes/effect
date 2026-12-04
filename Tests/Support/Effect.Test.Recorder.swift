public import Effect
import Synchronization

extension Effect.Test {

    public final class Recorder: Sendable {
        private let _invocations: Mutex<[Invocation]> = Mutex([])

        public init() {}
    }
}

extension Effect.Test.Recorder {

    public var invocations: [Invocation] {
        _invocations.withLock { $0 }
    }

    public var count: Int {
        _invocations.withLock { $0.count }
    }

    internal func record<E: Effect.`Protocol`>(
        _ effect: E,
        outcome: Invocation.Outcome
    ) where E: Sendable {
        let invocation = Invocation(
            type: E.self,
            effect: effect,
            timestamp: ContinuousClock.now,
            outcome: outcome
        )
        _invocations.withLock { $0.append(invocation) }
    }

    public func reset() {
        _invocations.withLock { $0.removeAll() }
    }

    public func invocations<E: Effect.`Protocol`>(of type: E.Type) -> [E] {
        _invocations.withLock {
            $0.compactMap { $0.effect as? E }
        }
    }

    @available(*, deprecated, message: "rewrite: invocations(of: $0).count")
    public func count<E: Effect.`Protocol`>(of type: E.Type) -> Int {
        _invocations.withLock {
            $0.count { $0.effect is E }
        }
    }
}

extension Effect.Test.Recorder {

    public func handler<E: Effect.`Protocol`>(
        wrapping inner: Effect.Test.Handler<E>
    ) -> Handler<E> where E: Sendable, E.Value: Copyable & Sendable {
        Handler(recorder: self, inner: inner)
    }

    public func handler<E: Effect.`Protocol`>(
        returning value: E.Value
    ) -> Handler<E>
    where E: Sendable, E.Value: Copyable & Sendable, E.Failure == Never {
        Handler(recorder: self, inner: Effect.Test.Handler(returning: value))
    }
}
