#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Effect
    import Testing

    extension Allocations {
        static let outcome = Effect.Outcome<Int, Never>.resumed(1)

        struct Failed: Swift.Error {}

        struct Ask: Effect.`Protocol` {
            typealias Value = Void
        }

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
        func `arguments`() {
            Self.record("__EffectProtocol.arguments", expected: 0) {
                Benchmark.consume(Ask().arguments)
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
            Self.record("Effect.Continuation.One.resume() where Failure == Never, Value == Void", expected: 0) {
                let one: Effect.Continuation.One<Void, Never> = Effect.Continuation.one(onValue: { _ in }, onError: { _ in })
                await one.resume()
            }
            Self.record("Effect.Continuation.One.resume(returning: Value) where Failure == Never, Value: Copyable", expected: 0) {
                let one: Effect.Continuation.One<Int, Never> = Effect.Continuation.one(onValue: { _ in }, onError: { _ in })
                await one.resume(returning: 1)
            }
            Self.record("Effect.Continuation.One.resume() where Value == Void", expected: 0) {
                let one: Effect.Continuation.One<Void, Failed> = Effect.Continuation.one(onValue: { _ in }, onError: { _ in })
                await one.resume()
            }
            Self.record("Effect.Continuation.One.resume(returning: Value)", expected: 0) {
                let one: Effect.Continuation.One<Int, Failed> = Effect.Continuation.one(onValue: { _ in }, onError: { _ in })
                await one.resume(returning: 1)
            }
            Self.record("Effect.Continuation.One.resume(throwing:)", expected: 0) {
                let one: Effect.Continuation.One<Int, Failed> = Effect.Continuation.one(onValue: { _ in }, onError: { _ in })
                await one.resume(throwing: Failed())
            }
            Self.record("Effect.Continuation.One.resume(with:)", expected: 0) {
                let one: Effect.Continuation.One<Int, Never> = Effect.Continuation.one(onValue: { _ in }, onError: { _ in })
                await one.resume(with: .success(1))
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `resuming multi`() {
            Self.record("Effect.Continuation.Multi.resume() where Failure == Never, Value == Void", expected: 0) {
                let multi: Effect.Continuation.Multi<Void, Never> = Effect.Continuation.multi(onValue: { _ in }, onError: { _ in })
                await multi.resume()
            }
            Self.record("Effect.Continuation.Multi.resume(returning: Value) where Failure == Never", expected: 0) {
                let multi: Effect.Continuation.Multi<Int, Never> = Effect.Continuation.multi(onValue: { _ in }, onError: { _ in })
                await multi.resume(returning: 1)
            }
            Self.record("Effect.Continuation.Multi.resume() where Value == Void", expected: 0) {
                let multi: Effect.Continuation.Multi<Void, Failed> = Effect.Continuation.multi(onValue: { _ in }, onError: { _ in })
                await multi.resume()
            }
            Self.record("Effect.Continuation.Multi.resume(returning: Value)", expected: 0) {
                let multi: Effect.Continuation.Multi<Int, Failed> = Effect.Continuation.multi(onValue: { _ in }, onError: { _ in })
                await multi.resume(returning: 1)
            }
            Self.record("Effect.Continuation.Multi.resume(throwing:)", expected: 0) {
                let multi: Effect.Continuation.Multi<Int, Failed> = Effect.Continuation.multi(onValue: { _ in }, onError: { _ in })
                await multi.resume(throwing: Failed())
            }
            Self.record("Effect.Continuation.Multi.resume(with:)", expected: 0) {
                let multi: Effect.Continuation.Multi<Int, Never> = Effect.Continuation.multi(onValue: { _ in }, onError: { _ in })
                await multi.resume(with: .success(1))
            }
        }
    }
#endif
