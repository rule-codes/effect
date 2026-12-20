#if Dependency
    import Dependency
    import Effect
    import Synchronization
    import Testing

    @Test(.timeLimit(.minutes(1)))
    func `yield performs without error`() async {
        let yieldCount = Mutex<Int>(0)

        let handler = Effect.Yield.Handler {
            yieldCount.withLock { $0 += 1 }
        }

        await Effect.Context.with(
            { handlers in
                handlers[Effect.Yield.Handler.Key.self] = handler
            },
            operation: {
                await Effect.Yield.perform()
                await Effect.Yield.perform()
            }
        )

        #expect(yieldCount.withLock { $0 } == 2)
    }

    @Test(.timeLimit(.minutes(1)))
    func `The yield handler is the same live handler in a test context`() async {
        let resumed = Mutex<Int>(0)
        let handlers = [
            Effect.Yield.Handler.Key.liveValue,
            Effect.Yield.Handler.Key.testValue,
            Dependency::Dependency<Never>.Values.test[Effect.Yield.Handler.Key.self],
        ]

        for handler in handlers {
            await handler.handle(
                Effect.Yield(),
                continuation: Effect.Continuation.one { (_: () throws(Never) -> Void) async in
                    resumed.withLock { $0 += 1 }
                }
            )
        }

        #expect(resumed.withLock { $0 } == 3)
    }
#endif
