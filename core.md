# Core

> [!WARNING]
> Draft. Anything may change.

## Terms
- **Core**: the semantics that are the same everywhere: operations, types, errors, the behavior of the party that sends, and the requirements placed on a transport, stated as properties.
- **Binding**: how the core is carried over a concrete transport: encoding, envelope, request and response pairing, error mapping, and how the binding meets each transport requirement.
- **Profile**: what is required on a group of platforms, such as the desktop: its base binding, where programs publish and are discovered, how a program that is not running is launched, and where peer identity comes from. A profile fills what the core leaves to it and MUST NOT change the semantics of the core.
- **Endpoint**, **channel** and **transport address**: as defined in [Transport requirements](#transport-requirements).
- **Native registry**: the registry of a platform in which programs are declared, with their names, how they are launched and the media ranges they open, as the profile defines.
- **Discovery**: finding programs, their live instances and their manifests, as the profile defines.
- **Party**: a program at one end of a channel. The **sender** opens the channel and makes a request; the **receiver** answers it.
- **Program**: software identified by a native identifier, as the profile defines. It is the unit of identity.
- **Instance**: a running copy of a program that accepts channels. An instance is live while it accepts channels at its transport address. A program publishes while at least one of its instances publishes.
- **Publish**: for an instance, to accept channels at the transport address that its profile defines for it, where senders find it among the live instances of its program.
- **Target**: a part of an instance that can be named as a destination, such as a panel or a conversation.
- **Manifest**: what a program offers: the content it accepts and its operations. A program declares one that is available while it is not running, and an instance can give its own.
- **Program operation**: an operation that a program defines and names, performed with `call`.
- **Unlisted endpoint**: an endpoint at which an instance accepts channels besides the one at which it publishes. Discovery does not list it.
- **Destination**: what a sender names to reach a receiver: a program and, optionally, one of its instances. A destination that names an instance can also name one of its targets and the unlisted endpoint through which the instance is reached.

## Conformance
This specification has two conformance classes. A **sender** opens channels and makes requests, and follows [Resolution and activation](#resolution-and-activation). A **receiver** publishes and answers requests, and implements the operations that [Operations](#operations) requires. An implementation states which classes it implements.

Every implementation of a profile MUST implement the base binding of that profile. Other bindings are OPTIONAL.

An implementation MAY cover only some of the platforms of a profile. It MUST state, by their names, which profiles it implements, which platforms of each profile it covers, and which optional bindings it implements. A profile states which of its platform sections are complete. An implementation MUST NOT claim to cover a platform whose section is not complete.

## Conventions
The key words "MUST", "MUST NOT", "SHOULD", "SHOULD NOT" and "MAY" in this specification are to be interpreted as described in BCP 14 (RFC 2119, RFC 8174) when, and only when, they appear in all capitals, as shown here.

Requirements are also stated without key words. A statement of what a party, a binding or a profile does, or of what a name, value, message or file is, is a requirement with the force of MUST, and its negation one with the force of MUST NOT. A requirement stated as steps or as an order is a requirement on its observable result: an implementation can meet it in any way that produces the same messages, files and outcomes. A statement of what an operating system or a platform does is a fact on which the requirements rely. "Can" and "might" state a possibility. The README, and examples introduced by "such as" or "for example", are informative.

## Transport requirements
The core places requirements on the transport as properties. Each binding states how it meets each one. The parties that the threat model trusts are defined in [Security considerations](#security-considerations).

A binding MUST provide:
1. **Endpoint**: a party can create an endpoint, and another party can open a channel to it knowing only its transport address. A transport address designates at most one endpoint at a time, and an endpoint can have several channels open at once.
2. **Channel**: bidirectional, between exactly two parties, reliable and ordered, with flow control. No party other than the two, except those that the threat model trusts, can read or alter what travels on it.
3. **Absence**: when no party accepts channels at a transport address, opening a channel to it fails, and the failure is distinguishable from other failures. On the same device, it fails without waiting for a timeout; a binding between devices states how long it can take.
4. **Identity**: each party obtains an identity of the other, from which its profile determines the user and, where it can, the program. It comes only from a mechanism that both parties trust, such as the operating system on the same device. It is available from the moment the channel opens and stays bound to the channel: no other party, except those that the threat model trusts, can assume it while the channel exists.
5. **End**: each party learns when the other end of the channel is closed, as happens when the other party ceases to exist. On the same device, it learns it without waiting for a timeout; a binding between devices states how long it can take.

A binding MAY provide:
6. **Handles**: passing open files with a message. Handles are bound to the message they travel with, the party that receives them can tell when not all of them arrived, and the transport adds no access rights to them. A binding that does not provide handles MUST state so; over it, content travels by URI or inline.

When the program of the sender cannot be determined, the receiver treats the sender as an unknown program.

## Profile requirements
A profile MUST define:
1. **Programs**: the native identifier of a program, its syntax, the native registry where programs are declared, how the programs in it are enumerated, and the media ranges that an entry in it declares.
2. **Manifests**: where manifests are stored, how they are enumerated and, when more than one declares the same `id`, which one applies.
3. **Instances**: the transport address of each instance, such that a sender can find the live instances of a program from its identifier; if a program can have live instances without having a manifest or an entry in the native registry, how the programs that have live instances are enumerated; the identifier of an instance, unique among the live instances of its program; the order in which they started; and, if instances can have unlisted endpoints, the transport address of each, such that a sender can determine the program and the instance from it.
4. **Identity**: how the user and, where possible, the program of a party are determined from the identity that the transport provides, which programs the platform confines, how a receiver determines that a sender is not confined, and which identities the platform verifies beyond the user.
5. **Launching**: how a sender launches a program that has a manifest so that it publishes, how it launches a program through the native registry with content, including which content items can be passed that way, and where and under which name a sender saves content to a file to pass it that way.
6. **Isolation**: how endpoints are protected so that other users reach a party only as the profile and the receiver allow.

A profile MAY define how a process learns the transport address of an unlisted endpoint of the instance that launched it, which the process uses as a sender in step 2 of [Resolution and activation](#resolution-and-activation).

## Types
The tables of this specification use these types, and each binding states how they are encoded:
- `string`: a sequence of Unicode characters.
- `integer`: a whole number.
- `boolean`: true or false.
- `object`: a set of fields, each with a name and a value, with distinct names.
- `array of T`: an ordered sequence of values of type `T`.
- `bytes`: a sequence of octets.
- `handle`: an open file carried with the message by the binding.
- `schema`: a JSON Schema, as [Schemas](#schemas) defines.

A type defined by a table is named as that table states, such as `Content`.

## Names
A name is a sequence of 1 to 255 characters from `A` to `Z`, `a` to `z`, `0` to `9`, `_`, `-` and `.`, whose first character is a letter or `_`. Names are compared byte by byte, so that `Pause` and `pause` are different names.

Names are given to operations, to error codes, to fields, to bindings and to profiles:
- A program names its [program operations](#program-operations) and the fields at the top level of their arguments and results, and MAY name the error codes that they fail with. The program operations of each program are in a namespace of their own, separate from the operations of the core. The error codes of a program operation are those that this specification defines, with the meaning that it gives them, and those that its program names.
- Of the other names, those that contain no `.` are reserved to this specification and are assigned only by its revisions. Any other MUST start with a reverse domain name that its author controls, such as `org.example.`. A party that does not know it ignores it, if it is a field, and otherwise treats it as unknown.
- The names that start with `_` are reserved to this specification in every namespace, including the program operations of each program, the fields at the top level of their arguments and results, and their error codes. The error codes that this specification adds after those in [Errors](#errors) start with `_`.
- The keys of the objects below the top level of the arguments and results of a program operation are data of the program and have no syntax.

Media types are named as [`media_type`](#media_type) states.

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

This type is named `Content`. `text`, `data` and `handle` are the bytes of the content. A content item travels in the arguments of a request or in the result of a response; in the rules on content items, the party that sends it is the party that sends the request or the response that carries it, and the party that receives it is the other party.

- A content item MUST contain `location`, the bytes, or both. It MUST NOT contain more than one of `text`, `data` and `handle`.
- When a content item contains both, the bytes are the content and `location` identifies its original. The bytes MAY differ from what is at `location`, for example when they contain unsaved changes.
- In the arguments of a request or the result of a response, the content items that have `data` or `handle` are those that the request or the response marks, as its binding states. It can mark values at any position of the arguments or the result. A value that is not marked is not a content item with `data` or `handle`, whatever its fields.

### `media_type`
- It MUST follow the `media-type` syntax of RFC 9110, section 8.3.1, and SHOULD be a type registered in the IANA Media Types registry when one describes the content. The type and the subtype MUST NOT be `*`.
- A directory has the media type `inode/directory`. A content item of this type MUST contain `location` and MUST NOT contain bytes.
- With `text`, it MUST NOT have a `charset` parameter.
- The party that receives the content MUST take its type from `media_type` and MUST NOT infer it from `filename`.

### `filename`
- It MUST NOT be empty, contain path separators (`/`, `\`) or NUL, or be `.` or `..`.
- A party that stores the content under this name MUST ensure that the resulting path stays inside the place it chose.

### `location`
- It MUST match the `URI` rule of RFC 3986, section 3. A local file is identified by a `file` URI (RFC 8089).
- The party that receives the content MAY keep `location` as a reference to the original instead of copying the content. It might not be able to access it.
- When the original is a local file and the content is what is at `location`, the party that sends the content SHOULD include a `handle` to it when the binding carries handles to the other party in that message, so that a party that cannot open `location` can still read it. Without handles, it SHOULD NOT include `data`, unless the other party is a confined program.

### `text`
- It is the content as a sequence of Unicode characters. The party that sends the content SHOULD only use it with media types whose content is text.
- A link to be treated as a link is sent with the media type `text/uri-list` (RFC 2483) in `text`.

### `data`
- It is the content as a sequence of bytes. The core sets no size limit; each binding states how `data` is carried, inside the message or as a separate stream.

### `handle`
- It refers to an open file carried with the message by the binding (transport requirement 6). Its value is the index of that file among those carried with the message, starting at 0. Two content items MUST NOT refer to the same handle.
- The party that sends it MUST pass it open for reading only, and does not use that open file after sending it. It stays valid for as long as the party that receives it keeps it open.
- It MAY be a pipe or another stream that cannot be repositioned. The party that receives it MUST NOT assume that it can reposition the stream or know its size in advance. When the content is in a regular file, the party that sends it SHOULD pass that file, so that the other party can know its size and reposition it.
- When a handle is a stream, the party that receives it cannot tell whether it ended because the content ended or because the writer ended.
- When a content item has bytes that are in a file and its content is not what is at `location`, the party that sends the content SHOULD carry them as `handle` when the binding carries handles to the other party in that message, and as `data` otherwise.

## Manifests
A manifest states what a program offers: the content it accepts and its operations. The manifest of a program is the one that the program declares about itself, available while it is not running; each profile defines where these are stored. The manifest of an instance is the one that the instance gives with [`describe`](#describe).

| Field | Type | Required | Meaning |
|---|---|---|---|
| `id` | string | yes | Native identifier of the program. |
| `name` | string | no | Name to display. |
| `accepts` | array of strings | no | Media ranges the program accepts in `deliver`. |
| `operations` | array of Operation | no | Operations of the program, with distinct names. |

This type is named `Manifest`.

- A manifest that does not meet a requirement that this specification or its profile places on its content, other than the requirements on the entries of `operations`, is invalid. A program whose manifest is invalid has no manifest.
- In a manifest, a party ignores each entry of `operations` that does not meet the requirements of [Program operations](#program-operations), and every entry whose `name` another entry repeats; the rest of the manifest applies. A party is not required to check that a schema is a JSON Schema of draft 2020-12; one that checks and finds that it is not ignores that entry.
- The manifest of an instance applies to that instance in place of the manifest of its program.
- A program whose `operations` is absent or empty declares no operations.

### `id`
- It is the identifier of the program in the native registry of its platform. Each profile defines which identifier it is and its syntax.
- It MUST NOT be empty and MUST NOT contain `/`.

### `name`
- A sender that displays the program SHOULD use the name from the native registry, then `name`, then `id`, since the name in the native registry is localized.

### `accepts`
- Each entry MUST be `type/subtype`, `type/*` or `*/*`, without parameters.
- A program whose `accepts` is absent or empty declares no media ranges.
- A program SHOULD write `accepts` so that it matches the content it handles under rules 1 to 3 of media type matching, so that senders on platforms without a type hierarchy also find it.

## Program operations
A program operation is an operation that a program defines, with its name, its meaning, its arguments and its result. A sender performs it with [`call`](#call).

| Field | Type | Required | Meaning |
|---|---|---|---|
| `name` | string | yes | Name of the operation. |
| `title` | string | no | Name to display. |
| `description` | string | no | What the operation does, for people. |
| `input_schema` | schema | no | Schema of the arguments. |
| `output_schema` | schema | no | Schema of the result. |
| `read_only` | boolean | no | Whether the operation changes nothing. |

This type is named `Operation`.

- `name` is a [name](#names) chosen by the program.
- Without `input_schema`, the operation takes no arguments, and its arguments are the empty object.
- Without `output_schema`, the result is an object that the manifest does not describe.
- `read_only` is `false` when absent. When it is `true`, the receiver states that the operation changes nothing, in the receiver or outside it.

### Schemas
- A schema is a JSON Schema of draft 2020-12 ([JSON-SCHEMA](#normative-references), [JSON-SCHEMA-VALIDATION](#normative-references)). When it contains `$schema`, its value MUST be `https://json-schema.org/draft/2020-12/schema`.
- `input_schema` and `output_schema` MUST describe only objects: their top level has `"type": "object"`.
- A schema MUST NOT use the keyword `$id`, and the value of every `$ref` and `$dynamicRef` keyword in it MUST be `#` followed by a JSON Pointer (RFC 6901) or by an anchor of that schema, except a `$ref` whose value is `https://open-program-communication-protocol.github.io/opcp/schema/v0.json#/$defs/Content`. A party that validates against a schema resolves that reference with the definition of `Content` in the schema of this specification, and does not validate against a schema with a reference that it cannot resolve. A party MUST NOT retrieve a schema to resolve a reference.
- A schema describes a value that is a content item with `"$ref": "https://open-program-communication-protocol.github.io/opcp/schema/v0.json#/$defs/Content"`, so that a party that presents the operation can offer content for it, such as a file. Such a value follows [Content](#content).
- The schemas of a program operation are those of the manifest that applies to the instance, as the instance gives it to that sender when it answers the request. `input_schema` describes the arguments; a receiver is not required to validate them against it, and arguments that it cannot process as the operation defines are `invalid`.
- A receiver MUST send results that validate against that `output_schema`. A sender is not required to validate them against it.

## Targets
A target is a part of an instance that can be named as a destination, such as a panel or a conversation. An instance decides which of its parts it exposes as targets.

| Field | Type | Required | Meaning |
|---|---|---|---|
| `id` | string | yes | Identifier of the target in its instance. |
| `name` | string | yes | Name to display. |
| `accepts` | array of strings | no | Media ranges the target accepts in `deliver`. |

This type is named `Target`.

- `id` is chosen by the instance, MUST NOT be empty, and is opaque to the sender. Target identifiers are compared code point by code point, without normalization. It designates the same target for as long as the target exists, and the instance MUST NOT use it for another target while it runs.
- A target exists only while its instance runs. A destination that names a target MUST also name its instance.
- `accepts` follows the rules of the manifest field of the same name. A target whose `accepts` is absent or empty accepts no content.

## Unlisted endpoints
An instance MAY accept channels at unlisted endpoints besides the endpoint at which it publishes. The transport address of an unlisted endpoint reaches a sender outside discovery, for example by the means that its profile defines, and the sender determines from it the program and the instance as the profile defines.

- A receiver MAY answer differently depending on the endpoint through which a channel arrived, such as exposing some targets only through an unlisted endpoint.
- A sender that obtained a target through an endpoint SHOULD name it through the same endpoint, since the receiver may expose that target only through it.

## Media type matching
A media range is `type/subtype`, `type/*` or `*/*`, without parameters (RFC 9110, section 12.5.1). A media type matches a media range when, after removing the parameters of the media type and comparing case-insensitively:
1. they are equal;
2. the range is `type/*` and the media type has that type; or
3. the range is `*/*` and the media type is not `inode/directory`.

A profile MAY extend matching with the type hierarchy of its platform: a media type also matches a range when a supertype that the platform declares for it, directly or through other supertypes, matches the range under rules 1 to 3. An extension only adds matches.

- A sender MAY deliver content that does not match to a receiver named explicitly.
- The receiver MAY reject any content with `not_accepted`.

## Resolution and activation
The sender resolves a destination to a channel with an instance of its program:

1. When the destination names an instance, the sender opens a channel to it, through the unlisted endpoint by which it was named, if any. If that fails, the sender reports `unreachable`.
2. Otherwise, when the sender has learned, as its profile defines, the transport address of an unlisted endpoint of the instance that launched it, and that instance is of the program of the destination, the sender opens a channel to that instance through that endpoint. If that fails, the sender continues with step 3.
3. Otherwise, when the program has live instances, the sender opens a channel to one of them. It SHOULD choose the one that started first, so that the same instance is reached for as long as it runs. If that fails, the sender treats that instance as not live and repeats this step.
4. Otherwise, the sender MAY launch the program, and reports `unreachable` if it does not:
   - When the program has a manifest, the sender launches it as the profile defines, waits for an instance for as long as it chooses, and opens a channel to it. If any of this fails, the sender reports `unreachable`.
   - When the program has no manifest and the operation is `deliver`, the sender launches it through the native registry with the content, if every content item can be passed that way, directly or after [saving it to a file](#saving-content-to-a-file), and reports `launched`. Otherwise, or if the launch fails, the sender reports `unreachable`.

The sender knows the instance, and the endpoint, with which it opened the channel.

Opening a channel to an instance also fails when the sender cannot obtain the user of the receiver, or when the program that the profile determines from the identity of the receiver is not the program of the destination. The sender then closes the channel without sending the request.

`launched` means that the program was launched with the content, without confirmation that it took it. `unreachable` means that no instance of the program was reached and the program was not launched with all the content. When a launch through the native registry passed part of the content and then failed, the sender reports `unreachable`, and the program might have taken that part. Both are reported by the sender and are not error codes: a receiver MUST NOT send them, and a sender that receives either as an error code treats it as `failed`.

### Saving content to a file
To launch a program through the native registry, the sender MAY change a content item that has bytes:

- When the bytes are the content at its `location`, the sender MAY pass the item without its bytes.
- Otherwise, the sender MAY save the bytes to a new file and pass instead a content item with the same `media_type` whose `location` is the `file` URI of that file, without bytes. An item with the media type `text/uri-list` is not saved.

A saved file:
- Is saved in the place and under the name that the profile defines, derived from `filename` when the item has it. The name MUST NOT start with `.`.
- Is created so that the creation fails when any entry, including a symbolic link, exists under that name; the sender then chooses another name. It is complete before the launch.
- Is not removed or modified by the sender once it has launched a program with it.

## Offering receivers
A sender that offers receivers to choose from, such as in a menu, finds them among the programs that have a manifest, the programs in the native registry and, when the profile defines how they are enumerated, the programs that have live instances, all enumerated as the profile defines, and among the targets that live instances list in `targets`. It MAY offer only some of them, and SHOULD include the programs in the native registry, so that it also offers programs that do not implement this specification.

- The media ranges of a program are the `accepts` of its manifest or, when it has no manifest, those that its entry in the native registry declares. A program with neither has none, and is reached through its targets or by naming it.
- A sender SHOULD NOT offer a program or a target unless every content item matches one of its media ranges.
- A sender SHOULD NOT offer a program that has no live instances and that the profile cannot launch.
- A sender SHOULD NOT offer a program that has no manifest and no live instances unless every content item can be passed to it through the native registry, directly or after saving it to a file.

## Operations
The core has four operations: `describe`, `targets`, `deliver` and `call`. Every program that publishes MUST implement `deliver`; the others are optional, and a receiver that does not implement one answers `unsupported`. The sender reaches the receiver of any of them as described in [Resolution and activation](#resolution-and-activation).

When the channel ends before the response, the sender does not know the outcome: the receiver might have performed the operation, and a sender that retries might perform it twice.

### `describe`
`describe` gives the manifest of an instance: what it offers now.

- It has no arguments.
- The result is a `Manifest`. Its `id` is the identifier of the program of the instance.
- The manifest of an instance can change while the instance runs. The receiver MAY give different manifests to different senders or through different endpoints.
- A sender that receives `unsupported` uses the manifest of the program or, when it has none, its entry in the native registry.

### `deliver`
`deliver` hands one or more content items to a program without stating what to do with them. The receiver decides: open them, store them, attach them to something, or reject them.

- A successful response means that the receiver has taken the content and is responsible for it from then on.

Arguments:

| Field | Type | Required | Meaning |
|---|---|---|---|
| `content` | array of Content | yes | One or more content items. |
| `target` | string | no | Identifier of the target of the destination. |

- Each item is a separate piece of content. Their order is the order chosen by the sender.
- An item of `content` that has `data` or `handle` and that the request does not mark makes the request `invalid`.
- On success the result is empty.
- The receiver takes all the items or rejects the delivery. When it rejects it, it MUST NOT keep any of the content.
- When the channel ends before the receiver has read the whole request, the receiver does not take any of the content.
- Without `target`, the content is delivered to the instance; the receiver decides where it goes.
- `target` MUST NOT be empty. A sender obtains target identifiers from the `targets` results of that instance.
- `not_found`: the instance has no target with that identifier that it exposes to the sender through that endpoint.
- `not_accepted`: the receiver does not accept the media types of the items, or the URI schemes in them.
- `too_large`: the receiver does not accept the size of the request or of an item. The sender MAY retry with `location` or `handle` instead of `data`.

### `targets`
`targets` lists the targets of an instance.

- It has no arguments.
- The result:

| Field | Type | Required | Meaning |
|---|---|---|---|
| `targets` | array of Target | yes | Targets of the instance, with distinct identifiers. |

- The receiver decides which targets it lists, and MAY list different targets to different senders or through different endpoints.
- A sender that receives `unsupported` treats the instance as having no targets.

### `call`
`call` performs a program operation.

Arguments:

| Field | Type | Required | Meaning |
|---|---|---|---|
| `operation` | string | yes | Name of the program operation. |
| `arguments` | object | yes | Arguments of the program operation. |

- On success the result is the result of the program operation.
- A receiver answers `unsupported` when it has no program operation with that name that it exposes to the sender through that endpoint.
- A receiver MAY have program operations that its manifest does not list, and a sender MAY call an operation that it has not found in a manifest, such as one it knows in advance.
- The error codes of a program operation are as [Names](#names) states.

## Permissions
The receiver decides, for each program of a sender and each operation, whether to allow it, deny it or ask the user. When it denies it, or the user does not allow it, the receiver answers `denied`. A program operation is decided by its name.

When the user has not decided otherwise, a receiver applies these defaults, or for an operation a stricter one, where denying is stricter than asking and asking is stricter than allowing:
1. To a sender of the same user that the profile determines is not confined, every operation is allowed.
2. To any other sender, `describe`, `targets` and `deliver` are allowed, and each program operation asks the user, or is denied when the receiver cannot ask.

- `read_only` does not change these defaults.

## Errors
An operation either succeeds with its result or fails with an error.

| Field | Type | Required | Meaning |
|---|---|---|---|
| `code` | string | yes | Error code. |
| `message` | string | no | Description for people. A party MUST NOT base decisions on it. |
| `versions` | array of integers | no | With `unsupported_version`, the major versions that the receiver implements. |

| Code | Meaning | The sender can |
|---|---|---|
| `denied` | The sender is not permitted to perform the operation. | Report it; the answer does not change until the user changes what the receiver permits. |
| `not_accepted` | The receiver does not accept the media types of the content, or the URI schemes in it. | Deliver to another receiver or in another media type. |
| `too_large` | The request exceeds a limit of the receiver, such as its size, the size of an item, or the number of items or handles. | Retry with `location` or `handle` instead of `data`, or with less content. |
| `not_found` | The request names something that the receiver does not have. | Obtain the targets or the manifest again, or deliver without `target`. |
| `unsupported` | The receiver does not implement the operation. | Use another operation; for `describe` and `targets`, as each states. |
| `unsupported_version` | The receiver does not implement the major version of the request. | Retry with one of the major versions in `versions`. |
| `invalid` | The request is malformed. | Correct the request; repeating it unchanged gives the same answer. |
| `failed` | The receiver tried and failed. | Retry later; with `deliver`, the receiver kept none of the content. |

- A receiver checks a request in this order and answers the first error it finds: the major version (`invalid` when it is absent or malformed, then `unsupported_version`), whether it can obtain the user of the sender (`denied`), the operation, including for `call` the name of the program operation (`invalid` or `unsupported`, as the binding states), whether the sender is permitted to perform it (`denied`), and then the arguments. For `deliver`, the arguments are checked in this order: `invalid`, `not_found`, and then `not_accepted` and `too_large`. For a program operation, `invalid` comes first, and the program decides the order of the rest.
- A receiver MAY answer `too_large`, and `failed` when it fails, at any step after the major version.
- A request that does not meet a requirement that this specification places on its content is `invalid`.
- A party that receives a code it does not know MUST treat it as `failed`.
- A sender that receives a result that does not meet the requirements of this specification, or that does not validate against `output_schema` when the sender validates it, does not know the outcome, as when the channel ends before the response.

## Extensibility
- A party MUST ignore fields it does not know in the types that this specification defines, including the content items in arguments and results. Names are assigned as [Names](#names) states.
- The arguments and results of a program operation are as its program defines. A party ignores the fields at their top level whose names start with `_` and that it does not know, and removes them before it validates the arguments or the result against a schema. A receiver MAY answer `invalid` to arguments with other fields that it does not know.

## Versioning
- The protocol has a major version, a non-negative integer. It changes only with a change that is not backward compatible. A change is not backward compatible when a party that implements the previous revision of the same major version, as sender or as receiver, would no longer process a request or its response correctly. A change that a receiver needs to understand to process a request, or that a sender needs to understand to process a response, is not backward compatible.
- Every request carries the major version that the sender uses. A request without it is `invalid`.
- A receiver that does not implement that version answers `unsupported_version`, and MAY include in the error the major versions it implements. The sender MAY retry with one of them.
- The way a request carries its major version, and the `unsupported_version` error with its `versions` field, are the same in every major version. Each binding states the parts of its framing that a receiver needs to read the major version of a request and that a sender needs to read that error, and those parts are the same in every major version of the protocol over that binding.
- This text defines major version 0. Major version 0 is a draft: its revisions can be incompatible with each other, and a party cannot tell from the request which revision the other implements. The first rule of this section applies from major version 1.

## Security considerations

### Threat model
Trusted:
- The operating system of each device that a party runs on.
- On a device, the processes of the same user that the platform does not confine.

Adversaries:
1. **Other users of the device**: they reach a party only as the profile and the receiver allow, cannot read or alter channels they are not a party to, and cannot assume the identity of another party.
2. **The network**: it controls the communication between devices: it can read, remove, alter and inject messages. A binding between devices MUST protect against it the confidentiality and integrity of the channel and the identity of both parties.
3. **Confined programs**: a program confined by its platform, such as one in a sandbox, has its own identity, and receivers decide what it may do.
4. **The other party**: each party treats everything it receives, requests and responses, as untrusted input, and assumes that the other party may misuse what it is given. Each party bases its decisions on the identity of the other.

Out of scope:
- Impersonation among processes of the same user that the platform does not confine. It can be detected only where the platform provides an identity stronger than the user, such as a code signature or a sandbox identifier.
- Denial of service by processes of the same user that the platform does not confine.
- A compromised operating system.
- What a party does with the URIs in the content it receives, which it accesses with its own authority.
- The security of what is built on top, such as an agent acting on what it receives.

### Unlisted endpoints
- The transport address of an unlisted endpoint does not restrict who reaches it: any process that can read the place where the profile puts it, confined or not, can find it. A receiver that restricts what is reached through it bases its decisions on the identity of the sender.
- The profile determines the instance of an unlisted endpoint from its address. The sender verifies the program of the receiver, not its instance.

### Code that a party runs for others
- The identity that a party obtains is that of the program that opened the channel. A program that runs code from others, such as web pages, extensions, plugins or an agent, decides which of that code may use OPCP with its identity and what it may send or request.

### Permissions
- Asking the user does not stop a sender that the platform does not confine: it can reach what the operation reaches by other means, such as reading the files and memory of the receiver.
- An operation that changes nothing can still expose private data.
- A sender can make a receiver ask the user repeatedly. A receiver that asks SHOULD keep the answer of the user for that sender and operation, or otherwise limit how often it asks about the same sender.

### Manifests
- A manifest, its schemas included, is written by the receiver and is untrusted input for the sender, including when the sender passes it to an agent.
- A schema can be recursive through `$ref`, and its regular expressions, in `pattern` and `patternProperties`, can take time that grows exponentially with the length of the value. A party that walks or validates a schema written by another SHOULD limit the depth to which it walks it and the time it spends.

### Targets
- An instance identifier is unique only among live instances, and a target identifier only while its instance runs. A sender that keeps a target after its instance ended can reach a new instance with the same identifier and a target with the same identifier, with a probability that depends on how the profile chooses instance identifiers.

### Privacy
- Discovery reveals to any party that can discover, confined or not, which programs have live instances and how many. A profile states which confined programs can discover.
- A handle can reveal to the party that receives it the path of the file, where the system exposes it.
- The manifest that an instance gives with `describe`, such as the values and titles in its schemas, and the `id` and `name` of a target can reveal what the user is doing, such as the title of a conversation. A receiver whose manifest or targets reveal it SHOULD decide which manifest it gives, and which targets it lists, to a sender based on the identity of the sender, as it decides what that sender may do.

### Resources
- A receiver SHOULD limit the number of channels it serves at once and the size of what it reads.
- A party SHOULD limit the number of handles it keeps. A handle can be a stream that never ends; a party SHOULD NOT let reading it block its other work, such as the handling of other requests.
- A sender SHOULD limit how long it waits for a response and the size of the response it reads. The core sets no time limit. A sender that stops waiting, or stops reading a response because of its limit, closes the channel; the outcome is then unknown, as when the channel ends before the response.
- A sender that sends requests to several instances, such as to offer their targets, SHOULD NOT let one of them delay the others.

### Content
- A `location` in content that a party received can name what that party can access and the party that sent it cannot. A party that sends that content on with a `handle` to, or the bytes of, what is at that `location` gives that access to the party that receives it.

### Saved content
- A file saved to launch a program stays on the device after the delivery, readable as its permissions allow, until the user removes it.
- A content item that is saved can be a stream that never ends. A sender that saves it SHOULD limit the size of the file.

### Text for display
- `message`, `filename`, the `name` of a manifest, the `name`, `title` and `description` of an operation, every string in its schemas, the strings in the result of a program operation other than the content items in it, and the `id` and `name` of a target are untrusted text. A party that displays them SHOULD neutralize control characters and bidirectional formatting characters.
- These texts carry no language tag; they are in the language that their author chooses.

## References

### Normative references
- [JSON-SCHEMA] Wright, A., Andrews, H., Hutton, B., and G. Dennis, "JSON Schema: A Media Type for Describing JSON Documents", Draft 2020-12, draft-bhutton-json-schema-01, June 2022.
- [JSON-SCHEMA-VALIDATION] Wright, A., Andrews, H., and B. Hutton, "JSON Schema Validation: A Vocabulary for Structural Validation of JSON", Draft 2020-12, draft-bhutton-json-schema-validation-01, June 2022.
