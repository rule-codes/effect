#if Dependency
    public import Dependency
    public import Effect

    extension Effect.Yield.Handler {

        public struct Key {}
    }

    extension Effect.Yield.Handler.Key: Dependency.Key {

        public static var liveValue: Effect.Yield.Handler { .live }

        public static var testValue: Effect.Yield.Handler { .live }
    }
#endif
