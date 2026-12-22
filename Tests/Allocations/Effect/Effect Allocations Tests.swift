#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Dependency
    import Effect
    import Effect_Dependency
    import Testing

    extension Allocations {
        static let outcome = Effect.Outcome<Int, Never>.resumed(1)

        struct Failed: Swift.Error {}

        @Test(.timeLimit(.minutes(1)))
        func `outcomes`() {
            Self.record("Effect.Outcome.==(_:_:)", expected: 0) {
                Benchmark.consume(Self.outcome == Effect.Outcome<Int, Never>.resumed(2))
            }
            Self.record("Effect.Outcome.hash(into:)", expected: 0) {
                var hasher = Hasher()
                Self.outcome.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `continuations`() {
            Self.record("Effect.Continuation.one(_:)", expected: 2) {
                let one: Effect.Continuation.One<Int, Never> = Effect.Continuation.one { _ in }
                _ = one
            }
            Self.record("Effect.Continuation.one(onValue:onError:)", expected: 0) {
                let one: Effect.Continuation.One<Int, Never> = Effect.Continuation.one(onValue: { _ in }, onError: { _ in })
                _ = one
            }
            Self.record("Effect.Continuation.multi(_:)", expected: 3) {
                let multi: Effect.Continuation.Multi<Int, Never> = Effect.Continuation.multi { _ in }
                Benchmark.consume(multi)
            }
            Self.record("Effect.Continuation.multi(onValue:onError:)", expected: 0) {
                let multi: Effect.Continuation.Multi<Int, Never> = Effect.Continuation.multi(onValue: { _ in }, onError: { _ in })
                Benchmark.consume(multi)
            }
            Self.record("Effect.Continuation.One.on(resume:)", expected: 0) {
                let one: Effect.Continuation.One<Int, Never> = Effect.Continuation.one(onValue: { _ in }, onError: { _ in })
                _ = one.on { _ in }
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `resuming one`() {
            Self.record("Effect.Continuation.One.resume()", expected: 1) {
                let one: Effect.Continuation.One<Void, Never> = Effect.Continuation.one(onValue: { _ in }, onError: { _ in })
                await one.resume()
            }
            Self.record("Effect.Continuation.One.resume(returning:)", expected: 1) {
                let one: Effect.Continuation.One<Int, Never> = Effect.Continuation.one(onValue: { _ in }, onError: { _ in })
                await one.resume(returning: 1)
            }
            Self.record("Effect.Continuation.One.resume(throwing:)", expected: 1) {
                let one: Effect.Continuation.One<Int, Failed> = Effect.Continuation.one(onValue: { _ in }, onError: { _ in })
                await one.resume(throwing: Failed())
            }
            Self.record("Effect.Continuation.One.resume(with:)", expected: 1) {
                let one: Effect.Continuation.One<Int, Never> = Effect.Continuation.one(onValue: { _ in }, onError: { _ in })
                await one.resume(with: .success(1))
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `resuming multi`() {
            Self.record("Effect.Continuation.Multi.resume()", expected: 1) {
                let multi: Effect.Continuation.Multi<Void, Never> = Effect.Continuation.multi(onValue: { _ in }, onError: { _ in })
                await multi.resume()
            }
            Self.record("Effect.Continuation.Multi.resume(returning:)", expected: 1) {
                let multi: Effect.Continuation.Multi<Int, Never> = Effect.Continuation.multi(onValue: { _ in }, onError: { _ in })
                await multi.resume(returning: 1)
            }
            Self.record("Effect.Continuation.Multi.resume(throwing:)", expected: 1) {
                let multi: Effect.Continuation.Multi<Int, Failed> = Effect.Continuation.multi(onValue: { _ in }, onError: { _ in })
                await multi.resume(throwing: Failed())
            }
            Self.record("Effect.Continuation.Multi.resume(with:)", expected: 1) {
                let multi: Effect.Continuation.Multi<Int, Never> = Effect.Continuation.multi(onValue: { _ in }, onError: { _ in })
                await multi.resume(with: .success(1))
            }
        }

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
            Self.record("__EffectProtocol.arguments", expected: 0) {
                Benchmark.consume(Effect.Yield().arguments)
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
            Self.record("Effect.Yield.Handler.handle(_:continuation:)", expected: 1) {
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
