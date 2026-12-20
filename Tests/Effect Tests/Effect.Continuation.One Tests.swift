import Effect
import Testing

extension `Effect Tests`.`Continuations deliver results` {
    @Test(.timeLimit(.minutes(1)))
    func `One-shot value delivery awaits its callback`() async {
        let values = Self.Recorder<String>()
        let continuation = Effect.Continuation.one { (resume: () throws(Never) -> String) async in
            let result = Result(catching: resume)
            switch result {
            case .success(let value): await values.append(value)
            }
        }

        await continuation.resume(returning: "hello")

        #expect(await values.values == ["hello"])
    }

    @Test(.timeLimit(.minutes(1)), arguments: [Result<Int, Failure>.success(42), .failure(.rejected(7))])
    func `One-shot result delivery preserves either branch`(_ result: Result<Int, Failure>) async {
        let results = Self.Recorder<Result<Int, Self.Failure>>()
        let continuation = Effect.Continuation.one { (resume: () throws(Self.Failure) -> Int) async in
            let received = Result(catching: resume)
            await results.append(received)
        }

        await continuation.resume(with: result)

        #expect(await results.values == [result])
    }

    @Test(.timeLimit(.minutes(1)))
    func `One-shot void delivery invokes only the value callback`() async {
        let calls = Self.Counter()
        let continuation = Effect.Continuation.one(
            onValue: { (_: Void) async in calls.increment() },
            onError: { (_: Self.Failure) async in Issue.record("Unexpected failure callback") }
        )

        await continuation.resume()

        #expect(calls.value == 1)
    }

    @Test(.timeLimit(.minutes(1)))
    func `Infallible one-shot void delivery invokes its callback`() async {
        let calls = Self.Counter()
        let continuation = Effect.Continuation.one { (_: () throws(Never) -> Void) async in
            calls.increment()
        }

        await continuation.resume()

        #expect(calls.value == 1)
    }

    @Test(.timeLimit(.minutes(1)))
    func `One-shot delivery transfers a disconnected non-Sendable reference`() async {
        let values = Self.Recorder<Int>()
        let continuation = Effect.Continuation.one(
            onValue: { (value: consuming sending Self.Reference) async in
                value.value += 1
                await values.append(value.value)
            },
            onError: { (_: Never) async in }
        )

        await continuation.resume(returning: Self.Reference(41))

        #expect(await values.values == [42])
    }

    @Test(.timeLimit(.minutes(1)), arguments: [Result<Int, Failure>.success(42), .failure(.rejected(7))])
    func `Nested observers finish in order before forwarding the same result`(
        _ result: Result<Int, Failure>
    ) async {
        let order = Self.Recorder<String>()
        let results = Self.Recorder<Result<Int, Self.Failure>>()
        let original = Effect.Continuation.one { (resume: () throws(Self.Failure) -> Int) async in
            let received = Result(catching: resume)
            await order.append("delivery")
            await results.append(received)
        }
        let inner = original.on { resume in
            let received = Result(catching: resume)
            await order.append("inner start")
            await results.append(received)
            await order.append("inner finish")
        }
        let outer = inner.on { resume in
            let received = Result(catching: resume)
            await order.append("outer start")
            await results.append(received)
            await order.append("outer finish")
        }

        await outer.resume(with: result)

        #expect(await order.values == ["outer start", "outer finish", "inner start", "inner finish", "delivery"])
        #expect(await results.values == [result, result, result])
    }

    @Test(.timeLimit(.minutes(1)))
    func `Dropping a one-shot continuation releases its capture without invoking it`() {
        let calls = Self.Counter()
        let releases = Self.Counter()

        Self.discard(Self.retainingCapture(calls: calls, releases: releases))

        #expect(calls.value == 0)
        #expect(releases.value == 1)
    }

    @Test(.timeLimit(.minutes(1)))
    func `Resuming a one-shot continuation releases its capture after invocation`() async {
        let calls = Self.Counter()
        let releases = Self.Counter()
        let continuation = Self.retainingCapture(calls: calls, releases: releases)

        await continuation.resume(returning: 42)

        #expect(calls.value == 1)
        #expect(releases.value == 1)
    }

    @Test(.timeLimit(.minutes(1)))
    func `Dropping a decorated continuation invokes neither observer nor delivery`() {
        let calls = Self.Counter()
        let releases = Self.Counter()
        let original = Self.retainingCapture(calls: calls, releases: releases)
        let decorated = original.on { _ in calls.increment() }

        Self.discard(decorated)

        #expect(calls.value == 0)
        #expect(releases.value == 1)
    }
}
