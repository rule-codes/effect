#if Dependency
    public import Effect
    import Synchronization

    extension Effect.Perform {

        @usableFromInline
        final class Dispatch<Value>: Sendable {
            // SAFETY: the cancellation handler runs synchronously, on any thread, and can race the store of the task. The lock makes store and cancel one step each, and no await happens under it.
            private let state: Mutex<State>

            // SAFETY: the effect moves once from the caller to the handler's task; a lock makes that move one step, and no await happens under it.
            private let effect: Mutex<Value?>

            @usableFromInline
            init(_ effect: sending Value) {
                self.state = Mutex(.pending)
                self.effect = Mutex(effect)
            }
        }
    }

    extension Effect.Perform.Dispatch {

        @usableFromInline
        func take() -> sending Value {
            effect.withLock { current in
                guard let value = current.take() else {
                    preconditionFailure("The effect moves once.")
                }
                return value
            }
        }

        @usableFromInline
        func store(_ task: Task<Void, Never>) {
            let cancelImmediately = state.withLock { current -> Bool in
                switch current {
                case .pending:
                    current = .stored(task)
                    return false

                case .cancelledBeforeStore:
                    return true

                case .stored:

                    return false
                }
            }
            if cancelImmediately {
                task.cancel()
            }
        }

        @usableFromInline
        func cancel() {
            let taskToCancel = state.withLock { current -> Task<Void, Never>? in
                switch current {
                case .pending:
                    current = .cancelledBeforeStore
                    return nil

                case .stored(let task):
                    return task

                case .cancelledBeforeStore:
                    return nil
                }
            }
            taskToCancel?.cancel()
        }
    }
#endif
