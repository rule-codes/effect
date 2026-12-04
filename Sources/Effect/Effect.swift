public enum Effect {

    public typealias `Protocol` = __EffectProtocol
}

#if Dependency
    public import Dependency

    extension Effect {

        @inlinable

        public static func perform<E: Effect.`Protocol`>(
            _ effect: E
        ) async throws(E.Failure) -> E.Value
        where
            E: Effect.Handled,
            E.Value: Copyable,
            E.HandlerKey.Value: Copyable
        {
            let handler = Self.Context.current[E.HandlerKey.self]

            let transfer = Self.Perform.Transfer(effect)

            let dispatch = Self.Perform.Dispatch()

            let result: Result<E.Value, E.Failure> = await withTaskCancellationHandler(
                operation: {
                    await withCheckedContinuation {
                        (swiftContinuation: CheckedContinuation<Result<E.Value, E.Failure>, Never>) in

                        let task = Task {
                            let effectContinuation = Self.Continuation.one {
                                @Sendable (result: sending Result<E.Value, E.Failure>) async in
                                swiftContinuation.resume(returning: result)
                            }

                            await handler.handle(transfer.value, continuation: effectContinuation)
                        }

                        dispatch.store(task)
                    }
                },
                onCancel: {
                    dispatch.cancel()
                }
            )

            return try result.get()
        }
    }

    extension Effect {

        @inlinable

        public static func perform<E: Effect.`Protocol`>(
            _ effect: E
        ) async -> E.Value
        where
            E: Effect.Handled,
            E.Failure == Never,
            E.Value: Copyable,
            E.HandlerKey.Value: Copyable
        {
            let handler = Self.Context.current[E.HandlerKey.self]

            let transfer = Self.Perform.Transfer(effect)

            let dispatch = Self.Perform.Dispatch()

            return await withTaskCancellationHandler(
                operation: {
                    await withCheckedContinuation {
                        (swiftContinuation: CheckedContinuation<E.Value, Never>) in

                        let task = Task {
                            let effectContinuation = Self.Continuation.one {
                                @Sendable (result: sending Result<E.Value, Never>) async in
                                switch result {
                                case .success(let value):
                                    swiftContinuation.resume(returning: value)
                                }
                            }

                            await handler.handle(transfer.value, continuation: effectContinuation)
                        }

                        dispatch.store(task)
                    }
                },
                onCancel: {
                    dispatch.cancel()
                }
            )
        }
    }
#endif
