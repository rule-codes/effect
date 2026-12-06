public protocol __EffectProtocol: ~Copyable, SendableMetatype {

    associatedtype Arguments: ~Copyable = Void

    associatedtype Value: ~Copyable

    associatedtype Failure: Swift::Error = Never

    var arguments: Arguments { borrowing get }
}

extension __EffectProtocol where Self: ~Copyable, Arguments == Void {

    // TRACKING: rule-codes/toolchain-issues#25, rule-codes/.github#220. A read accessor of its own: the one Swift
    // 6.4.3 makes for a getter reaches a module that uses this default as a shared function without a body, and a
    // compiler with assertions (Windows) and a release build stop on it.
    public var arguments: Void {
        _read { yield Void() }
    }
}
