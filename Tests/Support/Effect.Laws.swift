public import Effect

extension Effect {
    public enum Laws {}
}

extension Effect.Laws {
    public static func resume<C: Effect.Continuation.`Protocol` & ~Copyable>(
        _ continuation: consuming C,
        returning value: consuming sending C.Value,
        finishesDeliveryBeforeReturning delivered: () -> Bool
    ) async -> Bool where C.Value: ~Copyable {
        await continuation.resume(returning: value)
        return delivered()
    }

    public static func resume<C: Effect.Continuation.`Protocol` & ~Copyable>(
        _ continuation: consuming C,
        throwing error: C.Failure,
        finishesDeliveryBeforeReturning delivered: () -> Bool
    ) async -> Bool where C.Value: ~Copyable {
        await continuation.resume(throwing: error)
        return delivered()
    }
}
