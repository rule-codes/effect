#if Dependency
    import Synchronization

    extension Effect.Perform {

        @usableFromInline
        final class Transfer<Value>: Sendable {
            // SAFETY: the effect moves once from the caller to the handler's task; a lock makes that move one step, and no await happens under it.
            private let storage: Mutex<Value?>

            @usableFromInline
            init(_ value: sending Value) {
                self.storage = Mutex(value)
            }
        }
    }

    extension Effect.Perform.Transfer {

        @usableFromInline
        func take() -> sending Value {
            storage.withLock { current in
                guard let value = current.take() else {
                    preconditionFailure("The effect moves once.")
                }
                return value
            }
        }
    }
#endif
