public import IETF_RFC_6749

extension IETF.RFC.`8693`.Token {

    public struct Kind: Hashable, Sendable {

        public let rawValue: String

        public init(_ rawValue: String) throws(IETF.RFC.`6749`.Error) {
            try self.init(rawValue, parameter: "token type identifier")
        }

        init(_ rawValue: String, parameter: String) throws(IETF.RFC.`6749`.Error) {
            guard IETF.RFC.`3986`.isValidURI(rawValue) else {
                throw .invalidParameter(parameter, reason: "\(IETF.RFC.`3986`.Error.invalidURI(rawValue))")
            }
            guard Self.hasScheme(rawValue) else {
                throw .invalidParameter(parameter, reason: "must be an absolute URI")
            }
            self.rawValue = rawValue
        }

        init(__unchecked rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`8693`.Token.Kind {

    public static let accessToken = Self(__unchecked: "urn:ietf:params:oauth:token-type:access_token")

    public static let refreshToken = Self(__unchecked: "urn:ietf:params:oauth:token-type:refresh_token")

    public static let idToken = Self(__unchecked: "urn:ietf:params:oauth:token-type:id_token")

    public static let saml1 = Self(__unchecked: "urn:ietf:params:oauth:token-type:saml1")

    public static let saml2 = Self(__unchecked: "urn:ietf:params:oauth:token-type:saml2")

    public static let jwt = Self(__unchecked: "urn:ietf:params:oauth:token-type:jwt")
}

extension IETF.RFC.`8693`.Token.Kind {

    private static func hasScheme(_ text: String) -> Bool {
        text.first { ":/?#".contains($0) } == ":"
    }
}

extension IETF.RFC.`8693`.Token.Kind: CustomStringConvertible {
    public var description: String { rawValue }
}

extension IETF.RFC.`8693`.Token.Kind {

    func parameter(_ name: String) -> IETF.RFC.`6749`.Parameter {
        .init(name: name, value: rawValue)
    }
}

extension IETF.RFC.`8693`.Token.Kind {

    var json: IETF.RFC.`8259`.Value {
        .string(rawValue)
    }
}
