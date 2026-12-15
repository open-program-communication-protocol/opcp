# Binding: HTTP over Unix socket

> [!WARNING]
> Draft. Anything may change.

This binding carries the core over HTTP/1.1 (RFC 9112) on a Unix domain stream socket. Each profile that uses it states where sockets are and how peer identity is obtained.

## Transport requirements
1. **Endpoint**: a Unix domain stream socket bound to a path, which is its transport address. `bind()` fails while the path exists, and a listening socket accepts several connections. Who can connect to the path and create sockets in its directory is controlled by the permissions that the profile sets on the directory. The receiver SHOULD listen with the largest backlog that the system allows, so that a busy receiver is not taken for absent.
2. **Channel**: the connection (`SOCK_STREAM`). Only processes that hold a descriptor of it can read or write it.
3. **Absence**: when `connect()` fails because the socket does not exist, nobody is listening on it, or the sender is not permitted to connect to it, opening the channel fails, as [Resolution and activation](../core.md#resolution-and-activation) describes. When the queue of pending connections is full, `connect()` fails on some systems with `ECONNREFUSED`, and with `EAGAIN` for a non-blocking socket on Linux. A sender that gets either from a path where a socket exists MAY retry before treating the instance as not live.
4. **Identity**: each party obtains the identity of the other from the socket, by the mechanism its profile states. The sender obtains the identity of the process that called `listen()`, so the receiver MUST create and listen on its socket itself.
5. **End**: end of stream or `ECONNRESET` on reading, or `EPIPE` or `ECONNRESET` on writing.
6. **Handles**: provided where the operating system passes file descriptors over Unix sockets (`SCM_RIGHTS`). Where it does not, this binding does not provide handles.

## Connections
- A request in another version of HTTP is `invalid`.
- The sender opens one connection per request and MUST NOT send more than one request on it. The receiver sends `Connection: close` and closes the connection after the response.
- The sender MUST send a `Host` header with the value `localhost`. The receiver MUST ignore its value.
- The sender MUST send exactly one `OPCP-Version` header, whose value is the major version of the request in decimal, without leading zeros. A request in which this header is absent or appears more than once, or whose value does not have this form, is `invalid`.

## Requests
- The method and the path of a request give its operation:

| Request | Operation |
|---|---|
| `GET /` | `describe` |
| `GET /targets` | `targets` |
| `POST /` | `deliver` |
| `POST /<name>` | `call` of the program operation `<name>` |

- The receiver compares the path octet by octet, without decoding percent-encoding. A request with another method, whose target URI has a query, or with method `POST` and a path that is neither `/` nor `/` followed by a [name](../core.md#names), is `invalid`. A request with method `GET` and another path is `unsupported`, and so is a request `POST /<name>` that [`call`](../core.md#call) answers with `unsupported`. These errors are checked with the operation.
- A `GET` request has no content: one with a `Content-Length` other than `0` or with `Transfer-Encoding` is `invalid`, checked with the arguments.
- The body of a `POST` request carries its arguments: those of `deliver`, or for `call` the value of `arguments`, whose `operation` is the `<name>` of the path. A `POST` request whose content is empty, including one with neither `Content-Length` nor `Transfer-Encoding` (RFC 9112, section 6.3), has the arguments `{}`, whatever its `Content-Type`.
- Each type of the core is encoded as the JSON value of the same kind: `string` as a string, `integer` as a number without fraction or exponent, `boolean` as `true` or `false`, `object` as an object, `array of T` as an array, and `schema` as the JSON value of the schema. `bytes` and `handle` are carried as [Messages with content](#messages-with-content) and [Handles](#handles) state.
- The arguments are a JSON object (RFC 8259, restricted to I-JSON, RFC 7493), encoded in UTF-8.
- The body carries the arguments as [Messages with content](#messages-with-content) states. A `POST` request whose content is not empty and that has no `Content-Type`, or that does not meet that section, is `invalid`, checked with the arguments.
- The sender SHOULD send `Content-Length` when it knows the size of the body, and otherwise uses chunked transfer coding.
- When the body is `multipart/form-data`, the sender MUST send `Expect: 100-continue` and waits for `100 Continue` before sending the body. If it receives a final response instead, it does not send the body. If it receives neither within one second, it MAY send the body.

## Messages with content
A message is the arguments of a request or the result of a successful response.

- When the message marks no content item, the body is the message, with `Content-Type: application/json`.
- When it marks content items, the body is `multipart/form-data` (RFC 7578):
  - The first part has the name `arguments` in a request and `result` in a response, `Content-Type: application/json`, and contains the message.
  - The second part has the name `content`, `Content-Type: application/json`, and contains a JSON array of JSON Pointers (RFC 6901), evaluated against the message, one for each content item that has `data` or `handle` and for no other value. These are the content items that the message marks ([Content](../core.md#content)). Each pointer identifies an object that has `data` or `handle`, and no two pointers identify the same value.
  - In a marked content item, the value of `data` is an integer, starting at 0, that identifies a later part. That part has as name the integer in decimal, without leading zeros, and `Content-Type: application/octet-stream`, and contains the bytes. The media type of the content is the one in `media_type`.
  - The parts whose name is an integer follow the `content` part in increasing order of their integer. Two marked content items MUST NOT have the same `data`. The first two parts appear once each, and every other part has as name an integer in decimal without leading zeros.
- A party compares the media type in `Content-Type`, of the body and of each part, case-insensitively and ignores its parameters, except `boundary` for `multipart/form-data`.
- A result that does not meet this section does not meet the requirements of this specification ([Errors](../core.md#errors)).

## Handles
- The party that sends handles passes all the handles of a message in a single `SCM_RIGHTS` control message, sent in the same `sendmsg()` call as the first byte of the request, or of the final response. The value of `handle` is the position of the file descriptor in that message, starting at 0.
- A message MUST NOT carry more than 253 handles.
- Where the system passes file descriptors over Unix sockets, the receiver MUST read the first bytes of each connection with `recvmsg()`, with room for 253 file descriptors.
- A response carries handles only when its request has exactly one `OPCP-Accept-Handles` header with the value `1`. A sender that sends this header reads the response with `recvmsg()`, with room for 253 file descriptors, until it has received the file descriptors or the header section of the final response.
- If the party that receives a message did not obtain all the file descriptors, which the system indicates with `MSG_CTRUNC`, a receiver MUST answer `failed`, and for a sender the result does not meet the requirements of this specification.
- A `handle` value that does not identify a received file descriptor makes a request `invalid`, and a result one that does not meet the requirements of this specification.
- The party that receives a message closes the received file descriptors that no marked content item names, and discards the parts that no marked content item names. A sender closes all the file descriptors that it received when the response is not a result that meets the requirements of this specification.

## Responses
- On success the status is `200` and the body carries the result as [Messages with content](#messages-with-content) states.
- The result and the error are encoded as the arguments are ([Requests](#requests)).
- On failure the body is the error, a JSON object with the fields of [Errors](../core.md#errors), with `Content-Type: application/json`, and the status is:

| Code | Status |
|---|---|
| `denied` | `403` |
| `not_accepted` | `415` |
| `too_large` | `413` |
| `not_found` | `404` |
| `unsupported` | `501` |
| `unsupported_version` | `400` |
| `invalid` | `400` |
| `failed` | `500` |
| Any other code, such as one that a program defines | `422` |

- The sender takes the error code from the body. When the body does not contain an error, `400` and `405` mean `invalid`, `404` means `unsupported`, `422` and any status not in this table mean `failed`, and another status in this table means its code.

## Invariants
The following are the same in every major version over this binding: the connection is HTTP/1.1 (RFC 9112) on the socket of the endpoint, with one request per connection; the request carries its major version in the `OPCP-Version` header as stated in [Connections](#connections); and a receiver that does not implement that version answers with status `400`, `Content-Type: application/json` and a body that is a JSON object with the field `code` set to `unsupported_version` and, optionally, `versions`. A receiver that does not implement the major version of a request answers it in this form, whatever the method, path or body of the request and the identity of the sender.

## Rejecting before reading
- The receiver MUST answer `Expect: 100-continue` with `100 Continue` or with a final response.
- A sender that gets `EPIPE` or `ECONNRESET` while writing the request reads the response before treating the channel as ended. `ECONNRESET` on reading after the response is the end of the channel.
- The receiver MAY answer before reading the body when the error that [Errors](../core.md#errors) makes it answer can be determined from the request line, the header fields, the identity of the sender and the file descriptors received.
