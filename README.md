# ietf-rfc-8693

Use this package when an OAuth 2.0 client exchanges one security token for another at the token endpoint, or when an authorization server reads such an exchange. A client makes an `IETF.RFC.`8693`.Request` with a subject token, and optionally an actor token, resources, audiences, a scope and a requested token type, and sends its `body`. A server reads it with `init(body:)`. The answer is an `IETF.RFC.`8693`.Response`: the token response of ietf-rfc-6749 with the issued token type. Malformed input throws `IETF.RFC.`6749`.Error`. The package makes no HTTP requests; client authentication is ietf-rfc-6749 and the `resource` parameter is ietf-rfc-8707.

Class: standard.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-8693", branch: "main")`
- `.product(name: "IETF RFC 8693", package: "ietf-rfc-8693")`

## Products

- `IETF RFC 8693` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_8693

- `IETF.RFC.8693` (enum)
- `IETF.RFC.8693.Request` (struct)
- `IETF.RFC.8693.Response` (struct)
- `IETF.RFC.8693.Token` (struct)
- `IETF.RFC.8693.Token.Kind` (struct)

## Laws

- The grant type is `urn:ietf:params:oauth:grant-type:token-exchange` (section 2.1). A request with another grant type is refused as `invalidParameter`.
- A request has one subject token with its type. It has an actor token only with its type; an actor token type without an actor token is refused (section 2.1).
- Parameters are written in the order of section 2.1, then the other `extensions`. `resource` and `audience` may repeat and keep their order; every other defined parameter may appear once, and an extension with a defined name is refused as `repeatedParameter`.
- A token type identifier is an absolute URI (section 3). The six identifiers of section 3 are named.
- A response is a token response of RFC 6749 with `issued_token_type` (section 2.2.1). A response without it is refused as `missingParameter`.
- Writing a request or a response and reading it back gives an equal value.
