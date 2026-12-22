#if Dependency
    import Dependency
    import Testing

    import Effect
    import Effect_Dependency

    private struct CounterKey: Effect_Dependency::Effect.Context.Key {
    }

    extension CounterKey {
        typealias Value = Int
        static var liveValue: Int { 0 }
        static var testValue: Int { 999 }
    }

    private struct StringKey: Effect_Dependency::Effect.Context.Key {
    }

    extension StringKey {
        typealias Value = String
        static var liveValue: String { "live" }
        static var testValue: String { "test" }
    }

    private struct NoTestValueKey: Effect_Dependency::Effect.Context.Key {

    }

    extension NoTestValueKey {
        typealias Value = String
        static var liveValue: String { "default-live" }
    }

    extension Effect_Dependency::Effect.Context {
        @Suite
        struct Test {

            @Test(.timeLimit(.minutes(1)))
            func `default handler returns liveValue`() {
                let value = Effect_Dependency::Effect.Context.current[CounterKey.self]
                #expect(value == 0)
            }

            @Test(.timeLimit(.minutes(1)))
            func `with scope sets handler value`() {
                let result = Effect_Dependency::Effect.Context.with { handlers in
                    handlers[CounterKey.self] = 42
                } operation: {
                    Effect_Dependency::Effect.Context.current[CounterKey.self]
                }

                #expect(result == 42)
            }

            @Test(.timeLimit(.minutes(1)))
            func `nested scopes override correctly`() {
                var values: [Int] = []

                Effect_Dependency::Effect.Context.with { handlers in
                    handlers[CounterKey.self] = 1
                } operation: {
                    values.append(Effect_Dependency::Effect.Context.current[CounterKey.self])

                    Effect_Dependency::Effect.Context.with { handlers in
                        handlers[CounterKey.self] = 2
                    } operation: {
                        values.append(Effect_Dependency::Effect.Context.current[CounterKey.self])
                    }

                    values.append(Effect_Dependency::Effect.Context.current[CounterKey.self])
                }

                #expect(values == [1, 2, 1])
            }

            @Test(.timeLimit(.minutes(1)))
            func `multiple keys in same scope`() {
                let result = Effect_Dependency::Effect.Context.with { handlers in
                    handlers[CounterKey.self] = 100
                    handlers[StringKey.self] = "custom"
                } operation: {
                    (
                        counter: Effect_Dependency::Effect.Context.current[CounterKey.self],
                        string: Effect_Dependency::Effect.Context.current[StringKey.self]
                    )
                }

                #expect(result.counter == 100)
                #expect(result.string == "custom")
            }

            @Test(.timeLimit(.minutes(1)))
            func `async with scope works`() async {
                let result = await Effect_Dependency::Effect.Context.with { handlers in
                    handlers[CounterKey.self] = 50
                } operation: {
                    await Task {}.value
                    return Effect_Dependency::Effect.Context.current[CounterKey.self]
                }

                #expect(result == 50)
            }

            @Test(.timeLimit(.minutes(1)))
            func `throwing operation propagates error`() {
                struct Failure: Swift::Error, Equatable {}

                do throws(Failure) {
                    try Effect_Dependency::Effect.Context.with { _ in
                    } operation: { () throws(Failure) in
                        throw Failure()
                    }
                    Issue.record("Expected error to be thrown")
                } catch {
                    #expect(error == Failure())
                }
            }

            @Test(.timeLimit(.minutes(1)))
            func `handlers storage subscript get/set`() {
                var handlers = Dependency::Dependency<Never>.Values()

                #expect(handlers[CounterKey.self] == 0)

                handlers[CounterKey.self] = 123
                #expect(handlers[CounterKey.self] == 123)

                handlers[CounterKey.self] = 456
                #expect(handlers[CounterKey.self] == 456)
            }
        }
    }

    extension Effect_Dependency::Effect.Context.Test {
        @Suite
        struct Values {

            @Test(.timeLimit(.minutes(1)))
            func `isTestContext returns testValue when true`() {
                var handlers = Dependency::Dependency<Never>.Values()
                handlers.isTestContext = true

                #expect(handlers[CounterKey.self] == 999)
                #expect(handlers[StringKey.self] == "test")
            }

            @Test(.timeLimit(.minutes(1)))
            func `isTestContext false returns liveValue`() {
                var handlers = Dependency::Dependency<Never>.Values()
                handlers.isTestContext = false

                #expect(handlers[CounterKey.self] == 0)
                #expect(handlers[StringKey.self] == "live")
            }

            @Test(.timeLimit(.minutes(1)))
            func `forTesting factory sets isTestContext`() {
                let handlers = Dependency::Dependency<Never>.Values.test

                #expect(handlers[CounterKey.self] == 999)
                #expect(handlers.isTestContext)
            }

            @Test(.timeLimit(.minutes(1)))
            func `explicit value overrides test/live defaults`() {
                var handlers = Dependency::Dependency<Never>.Values.test
                handlers[CounterKey.self] = 42

                #expect(handlers[CounterKey.self] == 42)
            }

            @Test(.timeLimit(.minutes(1)))
            func `testValue defaults to liveValue when not overridden`() {
                let handlers = Dependency::Dependency<Never>.Values.test

                #expect(handlers[NoTestValueKey.self] == "default-live")
            }
        }
    }

#endif
