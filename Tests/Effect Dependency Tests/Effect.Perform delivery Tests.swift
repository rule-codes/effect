#if Dependency
    import Dependency
    import Effect
    import Effect_Dependency
    import Effect_Test_Support
    import Synchronization
    import Testing

    enum `Effect.Perform delivery Tests` {}

    extension `Effect.Perform delivery Tests` {
        final class Gate: Sendable {
            // SAFETY: a Mutex, not an actor: these fields change together in one step with no await inside; no atomic holds them.
            private let state = Mutex<(open: Bool, waiters: [CheckedContinuation<Void, Never>])>((false, []))

            func wait() async {
                await withCheckedContinuation { (waiter: CheckedContinuation<Void, Never>) in
                    let now = state.withLock { state in
                        if state.open { return true }
                        state.waiters.append(waiter)
                        return false
                    }
                    if now { waiter.resume() }
                }
            }

            func open() {
                let waiters = state.withLock { state in
                    state.open = true
                    defer { state.waiters = [] }
                    return state.waiters
                }
                for waiter in waiters { waiter.resume() }
            }
        }

        final class Flag: Sendable {
            private let storage = Atomic<Bool>(false)

            var isSet: Bool { storage.load(ordering: .sequentiallyConsistent) }

            func set() { storage.store(true, ordering: .sequentiallyConsistent) }
        }

        struct Constant: Effect.`Protocol`, Effect.Handled {
            typealias Value = Int
            typealias HandlerKey = Key

            struct Key: Dependency.Key {
                static var liveValue: Effect.Test.Handler<Constant> { Effect.Test.Handler(returning: 0) }
                static var testValue: Effect.Test.Handler<Constant> { liveValue }
            }
        }

        struct Detached: Effect.`Protocol`, Effect.Handled {
            typealias Value = Int
            typealias HandlerKey = Key

            struct Key: Dependency.Key {
                static var liveValue: Lingering { Lingering(gate: Gate(), finished: Flag()) }
                static var testValue: Lingering { liveValue }
            }
        }

        struct Lingering: Effect.Handler.`Protocol`, Sendable {
            typealias Handled = Detached

            let gate: Gate
            let finished: Flag

            func handle(_ effect: borrowing Detached, continuation: consuming Effect.Continuation.One<Int, Never>) async {
                await continuation.resume(returning: 1)
                await gate.wait()
                finished.set()
            }
        }
    }

    extension `Effect.Perform delivery Tests` {
        @Suite struct `Perform reads, dispatches and waits` {
            @Test(.timeLimit(.minutes(1)))
            func `perform reads the handler of the innermost scope when it is called`() async {
                let values = await Effect.Context.with(
                    { $0[Constant.Key.self] = Effect.Test.Handler(returning: 1) },
                    operation: {
                        let before = await Effect.perform(Constant())
                        let inside = await Effect.Context.with(
                            { $0[Constant.Key.self] = Effect.Test.Handler(returning: 2) },
                            operation: { await Effect.perform(Constant()) }
                        )
                        let after = await Effect.perform(Constant())
                        return [before, inside, after]
                    }
                )
                #expect(values == [1, 2, 1])
            }

            @Test(.timeLimit(.minutes(1)))
            func `the handler runs in a new task and goes on after perform returns`() async {
                let handler = Lingering(gate: Gate(), finished: Flag())
                let value = await Effect.Context.with(
                    { $0[Detached.Key.self] = handler },
                    operation: { await Effect.perform(Detached()) }
                )
                #expect(value == 1)
                #expect(!handler.finished.isSet)
                handler.gate.open()
            }

            @Test(.timeLimit(.minutes(1)))
            func `cancellation before perform still cancels the handler task`() async {
                let ready = Gate()
                let task = Task {
                    await ready.wait()
                    return await Effect.Context.with(
                        {
                            $0[`Effect.Perform Tests`.Test.Probe.Infallible.Key.self] =
                                `Effect.Perform Tests`.Test.Probe.Infallible.Key.testValue
                        },
                        operation: { await Effect.perform(`Effect.Perform Tests`.Test.Probe.Infallible()) }
                    )
                }
                task.cancel()
                ready.open()
                #expect(await task.value == true)
            }

            @Test(.timeLimit(.minutes(1)))
            func `cancellation does not end a perform before the handler resumes`() async {
                let started = Gate()
                let release = Gate()
                let released = Flag()
                let task = Task {
                    let value = await Effect.Context.with(
                        {
                            $0[Constant.Key.self] = Effect.Test.Handler { _ in
                                started.open()
                                await release.wait()
                                return .success(7)
                            }
                        },
                        operation: { await Effect.perform(Constant()) }
                    )
                    return (value, released.isSet)
                }
                await started.wait()
                task.cancel()
                released.set()
                release.open()
                let (value, afterRelease) = await task.value
                #expect(value == 7)
                #expect(afterRelease)
            }
        }
    }
#endif
