# Binding: HTTP over Unix socket

This binding carries the core over HTTP/1.1 (RFC 9112) on a Unix domain stream socket. Each profile that uses it states where sockets are and how peer identity is obtained.

## Transport requirements
1. **Connection**: a Unix domain stream socket (`SOCK_STREAM`). Each request is paired with its HTTP response.
2. **Absence**: when `connect()` fails because the socket does not exist, nobody is listening on it, or the sender is not permitted to connect to it, the sender reports `unreachable`.
3. **Identity**: the receiver obtains the identity of the sender from the socket, by the mechanism its profile states.
4. **Handles**: provided where the operating system passes file descriptors over Unix sockets (`SCM_RIGHTS`). Where it does not, this binding does not provide handles.

## Connections
- The sender opens one connection per request, and the connection is closed after the response.
- The sender MUST send a `Host` header with the value `localhost`. The receiver MUST ignore its value.

## Requests
- An operation is a `POST` request to `/` followed by the name of the operation: `deliver` is `POST /deliver`. A request with another method is `invalid`.
- The arguments of the operation are a JSON object (RFC 8259, restricted to I-JSON, RFC 7493), encoded in UTF-8.
- When no content item has `data`, the body is the arguments, with `Content-Type: application/json`.
- When a content item has `data`, the body is `multipart/form-data` (RFC 7578):
  - The first part has the name `arguments`, `Content-Type: application/json`, and contains the arguments.
  - In the arguments, the value of `data` is an integer, starting at 0, that identifies a later part. That part has as name the integer in decimal and `Content-Type: application/octet-stream`, and contains the bytes. The media type of the content is the one in `media_type`.
  - The parts that carry bytes follow the `arguments` part in increasing order of their integer. Each integer MUST identify exactly one part.
- The sender SHOULD send `Content-Length` when it knows the size of the body, and otherwise uses chunked transfer coding.
- When the body is `multipart/form-data`, the sender MUST send `Expect: 100-continue` and waits for `100 Continue` before sending the body. If it receives a final response instead, it does not send the body. If it receives neither within one second, it MAY send the body.

## Handles
- The sender passes all the handles of a request in a single `SCM_RIGHTS` control message, sent in the same `sendmsg()` call as the first byte of the request. The value of `handle` is the position of the file descriptor in that message, starting at 0.
- A request MUST NOT carry more than 253 handles.
- The receiver reads the first bytes of each connection with `recvmsg()`, with room for 253 file descriptors.
- If the receiver did not obtain all the file descriptors, which the system indicates with `MSG_CTRUNC`, it MUST answer `failed`.
- A `handle` value that does not identify a received file descriptor makes the request `invalid`.
- Every received file descriptor and every part that carries bytes MUST be named by a content item. Otherwise the request is `invalid`.

## Responses
- On success the status is `200` and the body is the result, a JSON object, with `Content-Type: application/json`.
- On failure the body is the error, a JSON object with `code` and optionally `message`, with `Content-Type: application/json`, and the status is:

| Code | Status |
|---|---|
| `denied` | `403` |
| `not_accepted` | `415` |
| `too_large` | `413` |
| `unsupported` | `501` |
| `invalid` | `400` |
| `failed` | `500` |

- A request for an operation that the receiver does not implement is answered with `unsupported`.
- The sender takes the error code from the body. When the body does not contain an error, it takes the code from the status in this table, and any other status means `failed`.

## Rejecting before reading
- The receiver MUST answer `Expect: 100-continue` with `100 Continue` or with a final response.
- The receiver MAY answer before reading the body. It does so, with `100 Continue` pending, when it can already decide from the identity of the sender (`denied`) or from `Content-Length` (`too_large`).
