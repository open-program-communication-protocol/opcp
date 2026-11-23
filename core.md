# Core

## Transport requirements
The core places requirements on the transport as properties, not technologies. Each binding states how it meets each one.

A binding MUST provide:
1. **Connection**: a direct connection between the two parties, reliable and ordered, over which each request is paired with its response.
2. **Absence**: immediate knowledge that no party is listening at the destination.
3. **Identity**: the identity of the peer, established by the operating system and bound to the connection. It MUST NOT be taken from message content, and it MUST NOT be possible for another process to assume it while the connection exists.

A binding MAY provide:
4. **Handles**: passing open files alongside a message. A binding that does not provide handles MUST state so; over it, content travels by URI or inline.

When the identity of the sender cannot be obtained, the receiver MUST answer `denied`.

## Content
A content item is one piece of content with a media type. It identifies the original, carries the bytes, or both.

| Field | Type | Required | Meaning |
|---|---|---|---|
| `media_type` | string | yes | Media type of the content. |
| `filename` | string | no | Suggested file name. |
| `location` | string | no | URI of the original. |
| `text` | string | no | The content as Unicode text. |
| `data` | bytes | no | The content as bytes. |
| `handle` | handle | no | An open file from which the content is read. |

`text`, `data` and `handle` are the bytes of the content.

- A content item MUST contain `location`, the bytes, or both. It MUST NOT contain more than one of `text`, `data` and `handle`.
- When a content item contains both, the bytes are the content and `location` identifies its original. The bytes MAY differ from what is at `location`, for example when they contain unsaved changes.

### `media_type`
- It MUST follow the `media-type` syntax of RFC 9110, section 8.3.1, and SHOULD be a type registered in the IANA Media Types registry. Neither the type nor the subtype may be `*`.
- A directory has the media type `inode/directory`. A content item of this type MUST contain `location` and MUST NOT contain bytes.
- With `text`, it MUST NOT have a `charset` parameter.
- The receiver MUST take the type of the content from `media_type` and MUST NOT infer it from `filename`.

### `filename`
- It MUST NOT contain path separators (`/`, `\`) or NUL, and MUST NOT be `.` or `..`.
- A receiver that stores the content under this name MUST ensure that the resulting path stays inside the place it chose.

### `location`
- It MUST be a URI as defined in RFC 3986, section 3: a relative reference is not allowed, a fragment is. A local file is identified by a `file` URI (RFC 8089).
- The receiver MAY keep `location` as a reference to the original instead of copying the content. The receiver might not be able to access it.
- When the original is a local file and the binding provides handles, the sender SHOULD also include a `handle` to it.

### `text`
- It is the content as a sequence of Unicode characters. The sender SHOULD only use it with media types whose content is text.
- A link meant to be treated as a link, and not as content to fetch, is sent with the media type `text/uri-list` (RFC 2483) in `text`.

### `data`
- It is the content as a sequence of bytes. The core sets no size limit; each binding states how `data` is carried, inside the message or as a separate stream.

### `handle`
- It refers to an open file carried alongside the message by the binding (transport requirement 4). Its value is the index of that file among those carried with the message, starting at 0. Two content items MUST NOT refer to the same handle.
- The sender MUST pass it open for reading only. It stays valid for as long as the receiver keeps it open.
- It MAY be a pipe or another stream that cannot be repositioned. The receiver MUST NOT assume that it can reposition the stream or know its size in advance. When the content is in a regular file, the sender SHOULD pass that file.
- For content in a file, the sender SHOULD use `handle` when the binding provides handles, and `data` otherwise.

## Manifest
A manifest is what a program declares about itself, available while the program is not running. Each profile defines where manifests are stored.

| Field | Type | Required | Meaning |
|---|---|---|---|
| `id` | string | yes | Native identifier of the program. |
| `name` | string | no | Name to display. |
| `accepts` | array of strings | no | Media ranges the program accepts in `deliver`. |

### `id`
- It is the identifier of the program in the native registry of its platform. Each profile defines which identifier it is and its syntax.
- It MUST NOT be empty and MUST NOT contain `/`.

### `name`
- A sender that displays the program SHOULD use the name from the native registry, then `name`, then `id`.

### `accepts`
- Each entry MUST be `type/subtype`, `type/*` or `*/*`, without parameters.
- When it is absent or empty, the program accepts no content. It still answers `deliver`.
- A program SHOULD write `accepts` so that it matches the content it handles under rules 1 to 3 of media type matching alone, since profiles differ in the type hierarchy they add.

## Media type matching
A media type matches a media range when, after removing the parameters of the media type and comparing case-insensitively:
1. they are equal;
2. the range is `type/*` and the media type has that type; or
3. the range is `*/*` and the media type is not `inode/directory`.

A profile MAY extend matching with the type hierarchy of its platform: a media type also matches a range that the platform declares as one of its supertypes. An extension only adds matches.

- A sender that offers receivers to choose from MUST NOT offer a program whose `accepts` matches none of the content.
- A sender MAY deliver content that does not match to a receiver named explicitly.
- The receiver MAY reject any content with `not_accepted`, whether it matches or not.

## Operations

### `deliver`
`deliver` hands one or more content items to a program without stating what to do with them. The receiver decides: open them, store them, attach them to something, or reject them.

- Every program that publishes MUST answer `deliver`, even if only to reject it.
- A successful response means that the receiver has taken the content and is responsible for it from then on. It does not mean that the content has been processed.

Arguments:

| Field | Type | Required | Meaning |
|---|---|---|---|
| `content` | array of Content | yes | One or more content items. |

- The items are distinct pieces of content, not representations of the same content. Their order is the order chosen by the sender.
- On success the result is empty.
- The receiver takes all the items or rejects the delivery. When it rejects it, it MUST NOT keep any of the content.
- `not_accepted`: the receiver does not accept the media types of the items.
- `too_large`: the receiver does not accept the size of an item. The sender MAY retry with `location` or `handle` instead of `data`.
- When no party is listening at the destination (transport requirement 2), the sender reports `unreachable`. This result does not travel over the transport.

## Errors
An operation either succeeds with its result or fails with an error.

| Field | Type | Required | Meaning |
|---|---|---|---|
| `code` | string | yes | Error code. |
| `message` | string | no | Description for people. A party MUST NOT base decisions on it. |

| Code | Meaning |
|---|---|
| `denied` | The sender is not permitted to perform the operation. |
| `not_accepted` | The receiver does not accept the media types of the content. |
| `too_large` | The receiver does not accept the size of the content. |
| `unsupported` | The receiver does not implement the operation. |
| `invalid` | The request is malformed. |
| `failed` | The receiver tried and failed. |

- A party that receives a code it does not know MUST treat it as `failed`.

## Extensibility
- A party MUST ignore fields it does not know.
