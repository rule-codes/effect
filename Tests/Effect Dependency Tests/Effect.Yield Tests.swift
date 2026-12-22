#if Dependency
    import Dependency
    import Effect
    import Effect_Dependency
    import Synchronization
    import Testing

    @Test(.timeLimit(.minutes(1)))
    func `yield performs without error`() async {
        let yieldCount = Atomic<Int>(0)

        let handler = Effect.Yield.Handler {
            yieldCount.add(1, ordering: .sequentiallyConsistent)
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

        #expect(yieldCount.load(ordering: .sequentiallyConsistent) == 2)
    }

    @Test(.timeLimit(.minutes(1)))
    func `The yield handler is the same live handler in a test context`() async {
        let resumed = Atomic<Int>(0)
        let handlers = [
            Effect.Yield.Handler.Key.liveValue,
            Effect.Yield.Handler.Key.testValue,
            Dependency::Dependency<Never>.Values.test[Effect.Yield.Handler.Key.self],
        ]

        for handler in handlers {
            await handler.handle(
                Effect.Yield(),
                continuation: Effect.Continuation.one { (_: () throws(Never) -> Void) async in
                    resumed.add(1, ordering: .sequentiallyConsistent)
                }
            )
        }

        #expect(resumed.load(ordering: .sequentiallyConsistent) == 3)
    }
#endif
