#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Dependency
    import Effect
    import Effect_Dependency
    import Testing

    extension Allocations {
        @Test(.timeLimit(.minutes(1)))
        func `context and yield`() {
            Self.record("Effect.Context.current", expected: 0) {
                Benchmark.consume(Effect.Context.current)
            }
            Self.record("Effect.Context.with(_:operation:)", expected: 0) {
                Benchmark.consume(Effect.Context.with({ _ in }, operation: { 1 }))
            }
            Self.record("Effect.Yield.init()", expected: 0) {
                Benchmark.consume(Effect.Yield())
            }
            Self.record("Effect.Yield.Handler.init(_:)", expected: 0) {
                Benchmark.consume(Effect.Yield.Handler {})
            }
            Self.record("Effect.Yield.Handler.Key.liveValue", expected: 0) {
                Benchmark.consume(Effect.Yield.Handler.Key.liveValue)
            }
            Self.record("Effect.Yield.Handler.Key.testValue", expected: 0) {
                Benchmark.consume(Effect.Yield.Handler.Key.testValue)
            }
            Self.record("Effect.Yield.Handler.handle(_:continuation:)", expected: 0) {
                await Effect.Yield.Handler {}.handle(
                    Effect.Yield(),
                    continuation: Effect.Continuation.one(onValue: { _ in }, onError: { _ in })
                )
            }
            // CEILING: the dispatch, the continuation, and the handler's task with its closures, stack and place in the queue
            // make 8; the live yield handler awaits a task of its own, which makes 4.
            Self.record("Effect.Yield.perform()", expected: 12) {
                await Effect.Yield.perform()
            }
            Self.record("Effect.perform(_:)", expected: 12) {
                await Effect.perform(Effect.Yield())
            }
        }
    }
#endif
