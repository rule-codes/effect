# effect

Use this package when code should describe a request (an effect) and leave answering it to a handler chosen elsewhere: conform the request to Effect.Protocol, answer it with an Effect.Handler.Protocol, and deliver the answer through Effect.Continuation.One (exactly once) or Effect.Continuation.Multi (any number of times).

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/effect", branch: "main")`
- `.product(name: "Effect", package: "effect")`
- `.product(name: "Effect Dependency", package: "effect")`, which needs `traits: ["Dependency"]` on the `.package` line
- `.product(name: "Effect Test Support", package: "effect")`

## Products

- `Effect` (library)
- `Effect Dependency` (library)
- `Effect Test Support` (library)

## Traits

- `Dependency`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Effect

- `Effect` (enum)
- `Effect.Continuation` (enum)
- `Effect.Continuation.Multi` (struct)
- `Effect.Continuation.One` (struct)
- `Effect.Continuation.Protocol` (typealias)
- `Effect.Handler` (enum)
- `Effect.Handler.Protocol` (typealias)
- `Effect.Handler.Sync` (typealias)
- `Effect.Outcome` (enum)
- `Effect.Perform` (enum)
- `Effect.Protocol` (typealias)

### Effect_Dependency

- `Effect.Context` (enum)
- `Effect.Context.Key` (typealias)
- `Effect.Handled` (typealias)
- `Effect.Yield` (struct)
- `Effect.Yield.Failure` (typealias)
- `Effect.Yield.Handler` (struct)
- `Effect.Yield.Handler.Key` (enum)
- `Effect.Yield.HandlerKey` (typealias)
- `Effect.Yield.Value` (typealias)

### Effect_Test_Support

- `Effect.Laws` (enum)
- `Effect.Test` (enum)
- `Effect.Test.Handler` (struct)
- `Effect.Test.Recorder` (class)
- `Effect.Test.Recorder.Handler` (struct)
- `Effect.Test.Recorder.Invocation` (struct)
- `Effect.Test.Recorder.Invocation.Outcome` (enum)
- `Effect.Test.Spy` (class)
- `Effect.Test.Spy.Handled` (typealias)
- `Effect.Test.Spy.Invocation` (struct)

## Laws

- `Effect.Laws.resume(_:returning:finishesDeliveryBeforeReturning:)`
- `Effect.Laws.resume(_:throwing:finishesDeliveryBeforeReturning:)`
