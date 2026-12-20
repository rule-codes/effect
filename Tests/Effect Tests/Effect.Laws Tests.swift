import Effect
import Effect_Test_Support
import Testing

extension `Effect Tests`.`Continuations deliver results` {
    static func delivery(
        to recorder: Recorder<Result<Int, Failure>>,
        then delivered: Counter
    ) -> @Sendable (() throws(Failure) -> Int) async -> Void {
        { resume in
            await recorder.append(Result(catching: resume))
            delivered.increment()
        }
    }

    @Test(.timeLimit(.minutes(1)))
    func `Every resume finishes delivery before it returns`() async {
        let recorder = Self.Recorder<Result<Int, Self.Failure>>()
        let one = Self.Counter()
        #expect(
            await Effect.Laws.resume(
                Effect.Continuation.one(Self.delivery(to: recorder, then: one)),
                returning: 1,
                finishesDeliveryBeforeReturning: { one.value == 1 }
            )
        )
        let failed = Self.Counter()
        #expect(
            await Effect.Laws.resume(
                Effect.Continuation.one(Self.delivery(to: recorder, then: failed)),
                throwing: .rejected(2),
                finishesDeliveryBeforeReturning: { failed.value == 1 }
            )
        )
        let multi = Self.Counter()
        let continuation = Effect.Continuation.multi(Self.delivery(to: recorder, then: multi))
        #expect(
            await Effect.Laws.resume(continuation, returning: 3, finishesDeliveryBeforeReturning: { multi.value == 1 })
        )
        #expect(
            await Effect.Laws.resume(
                continuation,
                throwing: .rejected(4),
                finishesDeliveryBeforeReturning: { multi.value == 2 }
            )
        )
    }
}
