#if Dependency
    import Synchronization

    extension Effect.Perform {

        @usableFromInline
        final class Dispatch: Sendable {
            // swift-linter:disable:next lock without reason
            // REASON: the cancellation handler runs synchronously, on any thread, and can race the store of the
            // task; the lock makes store and cancel one step each, and no await happens under it.
            private let state: Mutex<State>

            @usableFromInline
            init() {
                self.state = Mutex(.pending)
            }
        }
    }

    extension Effect.Perform.Dispatch {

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
