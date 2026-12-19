public enum Effect {

    public typealias `Protocol` = __EffectProtocol
}

#if Dependency
    public import Dependency

    extension Effect {

        @inlinable

        public static func perform<E: Effect.`Protocol`>(
            _ effect: sending E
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
                            let effectContinuation = Self.Continuation.one(
                                onValue: { (value: consuming sending E.Value) async in
                                    swiftContinuation.resume(returning: .success(value))
                                },
                                onError: { (error: E.Failure) async in
                                    swiftContinuation.resume(returning: .failure(error))
                                }
                            )

                            await handler.handle(transfer.take(), continuation: effectContinuation)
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
            _ effect: sending E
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
                            let effectContinuation = Self.Continuation.one(
                                onValue: { (value: consuming sending E.Value) async in
                                    swiftContinuation.resume(returning: value)
                                },
                                onError: { (_: Never) async in }
                            )

                            await handler.handle(transfer.take(), continuation: effectContinuation)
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
