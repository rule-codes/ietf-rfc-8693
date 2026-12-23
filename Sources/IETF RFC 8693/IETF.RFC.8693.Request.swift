public import IETF_RFC_6749
public import IETF_RFC_8707
internal import WHATWG_URL_Form_Encoding

extension IETF.RFC.`8693` {

    public struct Request: Hashable, Sendable {

        public let resources: [IETF.RFC.`8707`.Resource]

        public let audiences: [String]

        public let scope: IETF.RFC.`6749`.Scope?

        public let requestedTokenType: Token.Kind?

        public let subjectToken: Token

        public let actorToken: Token?

        public let extensions: [IETF.RFC.`6749`.Parameter]

        public init(
            resources: [IETF.RFC.`8707`.Resource] = [],
            audiences: [String] = [],
            scope: IETF.RFC.`6749`.Scope? = nil,
            requestedTokenType: Token.Kind? = nil,
            subjectToken: Token,
            actorToken: Token? = nil,
            extensions: [IETF.RFC.`6749`.Parameter] = []
        ) throws(IETF.RFC.`6749`.Error) {
            for parameter in extensions
            where Self.names.contains(parameter.name) || Self.repeatable.contains(parameter.name) {
                throw .repeatedParameter(parameter.name)
            }
            for audience in audiences where audience.isEmpty {
                throw .invalidParameter("audience", reason: "must not be empty")
            }
            try subjectToken.check("subject_token")
            try actorToken?.check("actor_token")
            self.resources = resources
            self.audiences = audiences
            self.scope = scope
            self.requestedTokenType = requestedTokenType
            self.subjectToken = subjectToken
            self.actorToken = actorToken
            self.extensions = extensions
        }
    }
}

extension IETF.RFC.`8693`.Request {

    public static let grantType = "urn:ietf:params:oauth:grant-type:token-exchange"

    public static let contentType = "application/x-www-form-urlencoded"

    static let names: Set<String> = [
        "grant_type", "scope", "requested_token_type",
        "subject_token", "subject_token_type", "actor_token", "actor_token_type",
    ]

    static let repeatable: Set<String> = ["resource", "audience"]

    public var parameters: [IETF.RFC.`6749`.Parameter] {
        var parameters = [IETF.RFC.`6749`.Parameter(name: "grant_type", value: Self.grantType)]
        parameters += resources.map(\.parameter)
        parameters += audiences.map { audience in .init(name: "audience", value: audience) }
        if let scope {
            parameters.append(.init(name: "scope", value: scope.rawValue))
        }
        if let requestedTokenType {
            parameters.append(requestedTokenType.parameter("requested_token_type"))
        }
        parameters += subjectToken.parameters("subject_token")
        if let actorToken {
            parameters += actorToken.parameters("actor_token")
        }
        return parameters + extensions
    }

    public var body: String {
        WHATWG.Form_URL_Encoded.serialize(parameters.map { ($0.name, $0.value) })
    }

    public init(body: String) throws(IETF.RFC.`6749`.Error) {
        var defined: [String: String] = [:]
        var resources: [IETF.RFC.`8707`.Resource] = []
        var audiences: [String] = []
        var extensions: [IETF.RFC.`6749`.Parameter] = []
        for (name, value) in WHATWG.Form_URL_Encoded.Pairs(body) where !value.isEmpty {
            switch name {
            case "resource":
                resources.append(try IETF.RFC.`8707`.Resource(value))

            case "audience":
                audiences.append(value)

            case _ where Self.names.contains(name):
                guard defined[name] == nil else { throw .repeatedParameter(name) }
                defined[name] = value

            default:
                extensions.append(.init(name: name, value: value))
            }
        }
        func required(_ name: String) throws(IETF.RFC.`6749`.Error) -> String {
            guard let value = defined[name] else { throw .missingParameter(name) }
            return value
        }
        func kind(_ name: String) throws(IETF.RFC.`6749`.Error) -> IETF.RFC.`8693`.Token.Kind {
            try IETF.RFC.`8693`.Token.Kind(required(name), parameter: name)
        }
        let grantType = try required("grant_type")
        guard grantType == Self.grantType else {
            throw .invalidParameter("grant_type", reason: "must be '\(Self.grantType)', found '\(grantType)'")
        }
        var actorToken: IETF.RFC.`8693`.Token?
        if let value = defined["actor_token"] {
            actorToken = .init(value, kind: try kind("actor_token_type"))
        } else if defined["actor_token_type"] != nil {
            throw .invalidParameter("actor_token_type", reason: "must not be present without actor_token")
        }
        try self.init(
            resources: resources,
            audiences: audiences,
            scope: defined["scope"].map { value throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.Scope(value)
            },
            requestedTokenType: defined["requested_token_type"] == nil ? nil : kind("requested_token_type"),
            subjectToken: .init(required("subject_token"), kind: kind("subject_token_type")),
            actorToken: actorToken,
            extensions: extensions
        )
    }
}
