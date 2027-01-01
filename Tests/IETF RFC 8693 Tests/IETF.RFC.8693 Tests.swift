import IETF_RFC_8693
import Testing

enum `IETF.RFC.8693 Tests` {}

extension `IETF.RFC.8693 Tests` {
    @Suite struct `RFC Example` {}
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
}

extension `IETF.RFC.8693 Tests` {

    typealias Request = IETF.RFC.`8693`.Request

    typealias Response = IETF.RFC.`8693`.Response

    typealias Token = IETF.RFC.`8693`.Token

    static let exampleRequest =
        "grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Atoken-exchange"
        + "&resource=https%3A%2F%2Fbackend.example.com%2Fapi"
        + "&subject_token=accVkjcJyb4BWCxGsndESCJQbdFMogUC5PbRDqceLTC"
        + "&subject_token_type=urn%3Aietf%3Aparams%3Aoauth%3Atoken-type%3Aaccess_token"

    static let exampleAccessToken =
        "eyJhbGciOiJFUzI1NiIsImtpZCI6IjllciJ9.eyJhdWQiOiJodHRwczovL2JhY2tlbmQuZXhhbXBsZS5jb20iLCJpc3MiOiJodHRwczovL2FzLmV4YW1wbGUuY29tIiwiZXhwIjoxNDQxOTE3NTkzLCJpYXQiOjE0NDE5MTc1MzMsInN1YiI6ImJkY0BleGFtcGxlLmNvbSIsInNjb3BlIjoiYXBpIn0.40y3ZgQedw6rxf59WlwHDD9jryFOr0_Wh3CGozQBihNBhnXEQgU85AI9x3KmsPottVMLPIWvmDCMy5-kdXjwhw"

    static func bytes(_ text: String) -> [Byte] {
        [Byte](utf8: text)
    }
}

extension `IETF.RFC.8693 Tests`.`RFC Example` {

    @Test
    func `2.3 the client writes the example request`() throws {
        let request = try `IETF.RFC.8693 Tests`.Request(
            resources: [.init("https://backend.example.com/api")],
            subjectToken: .init("accVkjcJyb4BWCxGsndESCJQbdFMogUC5PbRDqceLTC", kind: .accessToken)
        )
        #expect(request.body == `IETF.RFC.8693 Tests`.exampleRequest)
        #expect(try `IETF.RFC.8693 Tests`.Request(body: request.body) == request)
    }

    @Test
    func `2.3 the client reads the example response`() throws {
        let response = try `IETF.RFC.8693 Tests`.Response(
            decoding: `IETF.RFC.8693 Tests`.bytes(
                """
                {
                 "access_token":"\(`IETF.RFC.8693 Tests`.exampleAccessToken)",
                 "issued_token_type":
                     "urn:ietf:params:oauth:token-type:access_token",
                 "token_type":"Bearer",
                 "expires_in":60
                }
                """
            )
        )
        #expect(response.issuedTokenType == .accessToken)
        #expect(response.token.accessToken.rawValue == `IETF.RFC.8693 Tests`.exampleAccessToken)
        #expect(response.token.tokenType == .bearer)
        #expect(response.token.expiresIn == .seconds(60))
        #expect(response.token.extensions.isEmpty)
    }
}

extension `IETF.RFC.8693 Tests`.Unit {

    @Test
    func `2.1 every parameter is written in the order of section 2.1 and read back`() throws {
        let request = try `IETF.RFC.8693 Tests`.Request(
            resources: [.init("https://a.example.com/"), .init("https://b.example.com/")],
            audiences: ["urn:example:cooperation-context", "other"],
            scope: .init("read write"),
            requestedTokenType: .jwt,
            subjectToken: .init("subject", kind: .idToken),
            actorToken: .init("actor", kind: .accessToken),
            extensions: [.init(name: "client_id", value: "c")]
        )
        #expect(
            request.parameters.map(\.name) == [
                "grant_type", "resource", "resource", "audience", "audience", "scope",
                "requested_token_type", "subject_token", "subject_token_type",
                "actor_token", "actor_token_type", "client_id",
            ]
        )
        #expect(try `IETF.RFC.8693 Tests`.Request(body: request.body) == request)
    }

    @Test
    func `2.2.1 the response writes issued_token_type and reads back to an equal response`() throws {
        let response = try `IETF.RFC.8693 Tests`.Response(
            token: .init(accessToken: .init("abc"), tokenType: .init("N_A"), refreshToken: .init("r")),
            issuedTokenType: .refreshToken
        )
        #expect(response.json["issued_token_type"]?.string == "urn:ietf:params:oauth:token-type:refresh_token")
        #expect(try `IETF.RFC.8693 Tests`.Response(decoding: response.encoded()) == response)
    }

    @Test
    func `3 a token type identifier of another URI is kept`() throws {
        let kind = try IETF.RFC.`8693`.Token.Kind("https://example.com/token-type/custom")
        #expect(kind.rawValue == "https://example.com/token-type/custom")
    }
}

extension `IETF.RFC.8693 Tests`.`Edge Case` {

    @Test
    func `2.1 another grant type is refused`() {
        #expect(
            throws: IETF.RFC.`6749`.Error.invalidParameter(
                "grant_type",
                reason: "must be 'urn:ietf:params:oauth:grant-type:token-exchange', found 'authorization_code'"
            )
        ) {
            try `IETF.RFC.8693 Tests`.Request(body: "grant_type=authorization_code&code=abc")
        }
    }

    @Test
    func `2.1 a request without subject_token_type is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.missingParameter("subject_token_type")) {
            try `IETF.RFC.8693 Tests`.Request(
                body: "grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Atoken-exchange&subject_token=s"
            )
        }
    }

    @Test
    func `2.1 an actor token without its type is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.missingParameter("actor_token_type")) {
            try `IETF.RFC.8693 Tests`.Request(
                body: `IETF.RFC.8693 Tests`.exampleRequest + "&actor_token=a"
            )
        }
    }

    @Test
    func `2.1 an actor token type without an actor token is refused`() {
        #expect(
            throws: IETF.RFC.`6749`.Error.invalidParameter(
                "actor_token_type",
                reason: "must not be present without actor_token"
            )
        ) {
            try `IETF.RFC.8693 Tests`.Request(
                body: `IETF.RFC.8693 Tests`.exampleRequest
                    + "&actor_token_type=urn%3Aietf%3Aparams%3Aoauth%3Atoken-type%3Ajwt"
            )
        }
    }

    @Test
    func `2.1 a repeated subject token is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("subject_token")) {
            try `IETF.RFC.8693 Tests`.Request(
                body: `IETF.RFC.8693 Tests`.exampleRequest + "&subject_token=again"
            )
        }
    }

    @Test
    func `2.1 an empty subject token is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.invalidParameter("subject_token", reason: "must not be empty")) {
            try `IETF.RFC.8693 Tests`.Request(subjectToken: .init("", kind: .accessToken))
        }
    }

    @Test
    func `2.1 an empty actor token is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.invalidParameter("actor_token", reason: "must not be empty")) {
            try `IETF.RFC.8693 Tests`.Request(
                subjectToken: .init("s", kind: .accessToken),
                actorToken: .init("", kind: .accessToken)
            )
        }
    }

    @Test
    func `2.1 an empty audience is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.invalidParameter("audience", reason: "must not be empty")) {
            try `IETF.RFC.8693 Tests`.Request(
                audiences: ["a", ""],
                subjectToken: .init("s", kind: .accessToken)
            )
        }
    }

    @Test
    func `2.1 an extension that names a defined parameter is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("audience")) {
            try `IETF.RFC.8693 Tests`.Request(
                subjectToken: .init("s", kind: .accessToken),
                extensions: [.init(name: "audience", value: "a")]
            )
        }
    }

    @Test
    func `2.1 a relative token type identifier is refused`() {
        #expect(
            throws: IETF.RFC.`6749`.Error.invalidParameter("subject_token_type", reason: "must be an absolute URI")
        ) {
            try `IETF.RFC.8693 Tests`.Request(
                body: "grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Atoken-exchange"
                    + "&subject_token=s&subject_token_type=access_token"
            )
        }
    }

    @Test(arguments: ["", "a", "a/b:c", "//host:80/a", "?a:b", "#a:b"])
    func `3 a URI reference without a scheme is refused as a token type identifier`(text: String) {
        #expect(
            throws: IETF.RFC.`6749`.Error.invalidParameter(
                "token type identifier",
                reason: "must be an absolute URI"
            )
        ) {
            try `IETF.RFC.8693 Tests`.Token.Kind(text)
        }
    }

    @Test(arguments: [":a", "1a:b", "urn:a b"])
    func `3 text that is not a URI is refused as a token type identifier`(text: String) {
        #expect(
            throws: IETF.RFC.`6749`.Error.invalidParameter(
                "token type identifier",
                reason: "\(IETF.RFC.`3986`.Error.invalidURI(text))"
            )
        ) {
            try `IETF.RFC.8693 Tests`.Token.Kind(text)
        }
    }

    @Test
    func `2.2.1 a response whose extensions repeat issued_token_type is refused`() throws {
        let token = try IETF.RFC.`6749`.Token.Response(
            accessToken: .init("a"),
            tokenType: .bearer,
            extensions: ["issued_token_type": .string("urn:ietf:params:oauth:token-type:jwt")]
        )
        #expect(throws: IETF.RFC.`6749`.Error.repeatedParameter("issued_token_type")) {
            try `IETF.RFC.8693 Tests`.Response(token: token, issuedTokenType: .accessToken)
        }
    }

    @Test
    func `2.2.1 an issued_token_type that is not a string is refused`() {
        #expect(
            throws: IETF.RFC.`6749`.Error.invalidParameter("issued_token_type", reason: "must be a JSON string")
        ) {
            try `IETF.RFC.8693 Tests`.Response(
                decoding: `IETF.RFC.8693 Tests`.bytes(
                    #"{"access_token":"a","issued_token_type":1,"token_type":"Bearer"}"#
                )
            )
        }
    }

    @Test
    func `2.2.1 a response without issued_token_type is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.missingParameter("issued_token_type")) {
            try `IETF.RFC.8693 Tests`.Response(
                decoding: `IETF.RFC.8693 Tests`.bytes(#"{"access_token":"a","token_type":"Bearer"}"#)
            )
        }
    }

    @Test
    func `2.2.1 a response that is not one JSON object is refused`() {
        #expect(throws: IETF.RFC.`6749`.Error.notAnObject) {
            try `IETF.RFC.8693 Tests`.Response(decoding: `IETF.RFC.8693 Tests`.bytes("[]"))
        }
        let error = #expect(throws: IETF.RFC.`6749`.Error.self) {
            try `IETF.RFC.8693 Tests`.Response(decoding: `IETF.RFC.8693 Tests`.bytes("{"))
        }
        guard case .invalidJSON = error else {
            Issue.record("expected the error of the parser, got \(String(describing: error))")
            return
        }
    }
}
