public protocol __EffectProtocol: ~Copyable, SendableMetatype {

    associatedtype Arguments: ~Copyable = Void

    associatedtype Value: ~Copyable

    associatedtype Failure: Swift::Error = Never

    var arguments: Arguments { borrowing get }
}

extension __EffectProtocol where Self: ~Copyable, Arguments == Void {

    // A read accessor of its own: the one Swift 6.4.3 makes for a getter is not serialized, and a release build
    // of a module that uses this default crashes the compiler (rule-codes/.github#220).
    public var arguments: Void {
        _read { yield Void() }
    }
}
