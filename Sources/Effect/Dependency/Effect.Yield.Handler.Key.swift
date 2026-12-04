#if Dependency
    public import Dependency

    extension Effect.Yield.Handler {

        public struct Key: Dependency.Key {}
    }

    extension Effect.Yield.Handler.Key {

        // swift-linter:disable:next compound identifier
        // REASON: `Dependency.Key` requires `liveValue` and `testValue` by these names.
        public static var liveValue: Effect.Yield.Handler { .live }
        // swift-linter:disable:next compound identifier
        // REASON: `Dependency.Key` requires `liveValue` and `testValue` by these names.
        public static var testValue: Effect.Yield.Handler { .live }
    }
#endif
