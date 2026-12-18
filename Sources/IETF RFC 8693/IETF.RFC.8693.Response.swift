public import IETF_RFC_6749

extension IETF.RFC.`8693` {

    public struct Response: Hashable, Sendable {

        public let token: IETF.RFC.`6749`.Token.Response

        public let issuedTokenType: Token.Kind

        public init(
            token: IETF.RFC.`6749`.Token.Response,
            issuedTokenType: Token.Kind
        ) throws(IETF.RFC.`6749`.Error) {
            guard token.extensions[Self.issuedTokenType] == nil else {
                throw .repeatedParameter(Self.issuedTokenType)
            }
            self.token = token
            self.issuedTokenType = issuedTokenType
        }
    }
}

extension IETF.RFC.`8693`.Response {

    static let issuedTokenType = "issued_token_type"

    public static let contentType = IETF.RFC.`6749`.Token.Response.contentType

    public var json: IETF.RFC.`8259`.Object {
        var object = token.json
        object[Self.issuedTokenType] = issuedTokenType.json
        return object
    }

    public func encoded() -> [UInt8] {
        IETF.RFC.`8259`.Encode.encode(.object(json))
    }

    public init(json object: IETF.RFC.`8259`.Object) throws(IETF.RFC.`6749`.Error) {
        guard let value = object[Self.issuedTokenType], !value.isNull else {
            throw .missingParameter(Self.issuedTokenType)
        }
        guard let rawValue = value.string else {
            throw .invalidParameter(Self.issuedTokenType, reason: "must be a JSON string")
        }
        try self.init(
            token: IETF.RFC.`6749`.Token.Response(
                json: IETF.RFC.`8259`.Object(object.filter { $0.key != Self.issuedTokenType })
            ),
            issuedTokenType: IETF.RFC.`8693`.Token.Kind(rawValue, parameter: Self.issuedTokenType)
        )
    }

    public init(decoding bytes: some Swift::Sequence<UInt8>) throws(IETF.RFC.`6749`.Error) {
        try self.init(json: IETF.RFC.`6749`.Token.Response(decoding: bytes).json)
    }
}
