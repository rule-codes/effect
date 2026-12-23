#if Dependency
    public import Effect

    extension Effect {

        public struct Yield: Effect.`Protocol`, Effect.Handled, Swift.Hashable, Sendable {
            public init() {}
        }
    }

    extension Effect.Yield {
        public typealias Value = Void
        public typealias Failure = Never
        public typealias HandlerKey = Handler.Key
    }

    extension Effect.Yield {

        @inlinable
        public static func perform() async {
            await Effect.perform(Effect.Yield())
        }
    }
#endif
