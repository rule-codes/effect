#if Dependency
    import _Concurrency
    public import Dependency

    extension Effect {

        public struct Context: Sendable {
            private init() {}
        }
    }

    extension Effect.Context {

        public typealias Key = Dependency::Dependency.Key

        @available(*, deprecated, renamed: "Dependency.Values")
        public typealias Handlers = Dependency::Dependency.Values
    }

    extension Effect.Context {

        public static var current: Dependency::Dependency.Values {
            Dependency::Dependency.Scope.current
        }
    }

    extension Effect.Context {

        public static func with<T, E: Swift::Error>(
            _ modify: (inout Dependency::Dependency.Values) -> Void,
            operation: () throws(E) -> T
        ) throws(E) -> T {
            try Dependency::Dependency.Scope.with(modify, operation: operation)
        }

        public static func with<T>(
            _ modify: (inout Dependency::Dependency.Values) -> Void,
            operation: () -> T
        ) -> T {
            Dependency::Dependency.Scope.with(modify, operation: operation)
        }
    }

    extension Effect.Context {

        nonisolated(nonsending)
            public static func with<T, E: Swift::Error>(
                _ modify: (inout Dependency::Dependency.Values) -> Void,
                operation: nonisolated(nonsending) () async throws(E) -> T
            ) async throws(E) -> T
        {
            try await Dependency::Dependency.Scope.with(modify, operation: operation)
        }

        nonisolated(nonsending)
            public static func with<T>(
                _ modify: (inout Dependency::Dependency.Values) -> Void,
                operation: nonisolated(nonsending) () async -> T
            ) async -> T
        {
            await Dependency::Dependency.Scope.with(modify, operation: operation)
        }
    }
#endif
