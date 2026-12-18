public import IETF_RFC_6749

extension IETF.RFC.`8693` {

    public struct Token: Hashable, Sendable {

        public let value: String

        public let kind: Kind

        public init(_ value: String, kind: Kind) {
            self.value = value
            self.kind = kind
        }
    }
}

extension IETF.RFC.`8693`.Token {

    func check(_ parameter: String) throws(IETF.RFC.`6749`.Error) {
        guard !value.isEmpty else {
            throw .invalidParameter(parameter, reason: "must not be empty")
        }
    }

    func parameters(_ prefix: String) -> [IETF.RFC.`6749`.Parameter] {
        [
            .init(name: prefix, value: value),
            kind.parameter(prefix + "_type"),
        ]
    }
}
