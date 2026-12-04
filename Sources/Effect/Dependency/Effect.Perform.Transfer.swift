#if Dependency
    extension Effect.Perform {

        @usableFromInline
        // swift-linter:disable:next unchecked sendable without reason
        // REASON: `Effect.perform` moves the caller's effect into the handler's task and does not touch it again. `sending` cannot carry it there: region isolation reports a race when the effect is captured through the cancellation handler and the checked continuation.
        // swift-linter:disable:next unconditional unchecked sendable
        // REASON: the same move; `Value` is any effect, Sendable or not, and only the handler's task reads it after the move.
        struct Transfer<Value>: @unchecked Sendable {
            @usableFromInline
            let value: Value

            @usableFromInline
            init(_ value: Value) {
                self.value = value
            }
        }
    }
#endif
