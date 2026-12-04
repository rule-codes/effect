import _Concurrency

extension Effect.Continuation {

    public struct Multi<Value, Failure: Swift::Error>: Effect.Continuation.`Protocol`, Sendable {
        @usableFromInline
        internal let _onValue: @Sendable (sending Value) async -> Void

        @usableFromInline
        internal let _onError: @Sendable (Failure) async -> Void

        @usableFromInline
        internal init(
            onValue: @escaping @Sendable (sending Value) async -> Void,
            onError: @escaping @Sendable (Failure) async -> Void
        ) {
            self._onValue = onValue
            self._onError = onError
        }
    }
}

extension Effect.Continuation.Multi {

    @inlinable
    public func resume(returning value: sending Value) async {
        await _onValue(value)
    }

    @inlinable
    public func resume(throwing error: Failure) async {
        await _onError(error)
    }

    @inlinable
    public func resume(with result: sending Result<Value, Failure>) async {
        switch result {
        case .success(let value): await _onValue(value)
        case .failure(let error): await _onError(error)
        }
    }
}

extension Effect.Continuation.Multi where Value == Void {

    @inlinable
    public func resume() async {
        await _onValue(())
    }
}

extension Effect.Continuation.Multi where Failure == Never {

    @inlinable
    public func resume(returning value: sending Value) async {
        await _onValue(value)
    }
}

extension Effect.Continuation.Multi where Value == Void, Failure == Never {

    @inlinable
    public func resume() async {
        await _onValue(())
    }
}
