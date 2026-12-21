import Effect_Test_Support
import Synchronization
import Testing

struct Refusal: Effect.`Protocol` {
    struct Refused: Swift::Error, Hashable {
        let code: Int
    }
}

extension Refusal {
    typealias Value = Int
    typealias Failure = Refused
}

private final class Gates: Sendable {
    let started: AsyncStream<Int>
    private let start: AsyncStream<Int>.Continuation
    // SAFETY: a Mutex, not an actor: it guards only short appends and reads of this record, none across an await; no atomic holds a collection.
    private let releases = Mutex<[Int: CheckedContinuation<Void, Never>]>([:])
    // SAFETY: a Mutex, not an actor: it guards only short appends and reads of this record, none across an await; no atomic holds a collection.
    private let opened = Mutex<Set<Int>>([])

    init() {
        (started, start) = AsyncStream<Int>.makeStream()
    }

    func pass(_ id: Int) async -> Int {
        start.yield(id)
        await withCheckedContinuation { (waiter: CheckedContinuation<Void, Never>) in
            let now = opened.withLock { $0.contains(id) }
            if now { waiter.resume() } else { releases.withLock { $0[id] = waiter } }
        }
        return id
    }

    func release(_ id: Int) {
        opened.withLock { _ = $0.insert(id) }
        releases.withLock { $0.removeValue(forKey: id) }?.resume()
    }
}

private func ignore<Failure>() -> Effect.Continuation.One<Int, Failure> {
    Effect.Continuation.one { @Sendable (_: () throws(Failure) -> Int) async in }
}

@Test(.timeLimit(.minutes(1)))
func `a spy records an invocation when the handler resumes, in that order and at that moment`() async {
    let gates = Gates()
    let spy = Effect.Test.Spy<Tally> { tally in .success(await gates.pass(tally.id)) }
    let first = Task { await spy.handle(Tally(id: 1), continuation: ignore()) }
    let second = Task { await spy.handle(Tally(id: 2), continuation: ignore()) }
    var started = Set<Int>()
    for await id in gates.started {
        started.insert(id)
        if started.count == 2 { break }
    }
    #expect(spy.count == 0)
    let secondReleased = ContinuousClock.now
    gates.release(2)
    await second.value
    let firstReleased = ContinuousClock.now
    gates.release(1)
    await first.value
    #expect(spy.invocations.map(\.effect.id) == [2, 1])
    #expect(spy.invocations.map(\.timestamp).first.map { $0 >= secondReleased && $0 <= firstReleased } == true)
    #expect(spy.invocations.map(\.timestamp).last.map { $0 >= firstReleased } == true)
}

@Test(.timeLimit(.minutes(1)))
func `a recorder records an invocation when the handler resumes, in that order and at that moment`() async {
    let gates = Gates()
    let recorder = Effect.Test.Recorder()
    let handler: Effect.Test.Recorder.Handler<Tally> = recorder.handler(
        wrapping: Effect.Test.Handler { tally in .success(await gates.pass(tally.id)) }
    )
    let first = Task { await handler.handle(Tally(id: 1), continuation: ignore()) }
    let second = Task { await handler.handle(Tally(id: 2), continuation: ignore()) }
    var started = Set<Int>()
    for await id in gates.started {
        started.insert(id)
        if started.count == 2 { break }
    }
    #expect(recorder.count == 0)
    let secondReleased = ContinuousClock.now
    gates.release(2)
    await second.value
    let firstReleased = ContinuousClock.now
    gates.release(1)
    await first.value
    #expect(recorder.invocations(of: Tally.self).map(\.id) == [2, 1])
    #expect(recorder.invocations.map(\.timestamp).first.map { $0 >= secondReleased && $0 <= firstReleased } == true)
    #expect(recorder.invocations.map(\.timestamp).last.map { $0 >= firstReleased } == true)
}

@Test(.timeLimit(.minutes(1)))
func `a recorder keeps only success or failure and a spy keeps the full outcome`() async {
    let refused = Refusal.Refused(code: 7)
    let spy = Effect.Test.Spy<Refusal>(throwing: refused)
    await spy.handle(Refusal(), continuation: ignore())
    #expect(spy.invocations.first?.outcome == Effect.Outcome(Result<Int, Refusal.Refused>.failure(refused)))

    let recorder = Effect.Test.Recorder()
    let handler: Effect.Test.Recorder.Handler<Refusal> = recorder.handler(
        wrapping: Effect.Test.Handler(throwing: refused)
    )
    await handler.handle(Refusal(), continuation: ignore())
    let outcome = recorder.invocations.first?.outcome
    switch outcome {
    case .failure: break
    case .success, nil: Issue.record("Expected a failure outcome")
    }
}
