import Effect_Test_Support
import Testing

struct Echo: Effect.`Protocol` {
    let input: Int
}

extension Echo {
    typealias Value = String
    typealias Failure = Never
}

@Test(.timeLimit(.minutes(1)))
func `handler returns fixed value`() async {
    let handler = Effect.Test.Handler<Echo>(returning: "hello")

    let continuation = Effect.Continuation.one {
        @Sendable (resume: () throws(Never) -> String) async in
        let result = Result(catching: resume)
        switch result {
        case .success(let value):
            #expect(value == "hello")
        }
    }

    await handler.handle(Echo(input: 42), continuation: continuation)
}

@Test(.timeLimit(.minutes(1)))
func `handler returns computed value`() async {
    let handler = Effect.Test.Handler<Echo>(returning: { effect in
        "value: \(effect.input)"
    })

    let continuation = Effect.Continuation.one {
        @Sendable (resume: () throws(Never) -> String) async in
        let result = Result(catching: resume)
        switch result {
        case .success(let value):
            #expect(value == "value: 42")
        }
    }

    await handler.handle(Echo(input: 42), continuation: continuation)
}
