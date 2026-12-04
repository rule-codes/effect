import _Concurrency

extension Effect {

    public enum Perform {}
}

extension Effect.Continuation {

    public static func one<Value, Failure: Swift::Error>(
        _ resume: @escaping @Sendable (() throws(Failure) -> Value) async -> Void
    ) -> One<Value, Failure> {
        One(
            onValue: { (value: consuming sending Value) in
                let value = value
                await resume { () throws(Failure) -> Value in value }
            },
            onError: { error in await resume { () throws(Failure) -> Value in throw error } }
        )
    }

    public static func one<Value: ~Copyable, Failure: Swift::Error>(
        onValue: @escaping @Sendable (consuming sending Value) async -> Void,
        onError: @escaping @Sendable (Failure) async -> Void
    ) -> One<Value, Failure> {
        One(onValue: onValue, onError: onError)
    }

    public static func multi<Value, Failure: Swift::Error>(
        _ resume: @escaping @Sendable (() throws(Failure) -> Value) async -> Void
    ) -> Multi<Value, Failure> {
        Multi(
            onValue: { value in await resume { () throws(Failure) -> Value in value } },
            onError: { error in await resume { () throws(Failure) -> Value in throw error } }
        )
    }

    public static func multi<Value, Failure: Swift::Error>(
        onValue: @escaping @Sendable (sending Value) async -> Void,
        onError: @escaping @Sendable (Failure) async -> Void
    ) -> Multi<Value, Failure> {
        Multi(onValue: onValue, onError: onError)
    }
}
