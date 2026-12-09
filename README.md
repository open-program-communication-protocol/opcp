# Open Program Communication Protocol (OPCP)

> [!WARNING]
> Work in progress. The core, the schema, the HTTP over Unix socket binding and the desktop profile are drafts. Anything may change.

## Introduction
OPCP lets programs find each other and hand each other content and requests: on the same device first, and on other devices later. It works without an intermediary, on any operating system, and in the same way for people, programs and agents.

### Principles
1. **No intermediary**: parties connect directly. Nothing has to run besides the programs themselves, and what they share is files with a convention.
2. **The receiver decides**: what to do with what it receives, whether to take it, and who may send it.
3. **No common verbs**: content is delivered without saying what to do with it, and each program names its own actions.
4. **Useful before adoption**: a program that has not adopted OPCP is reachable through the native mechanisms of its platform.
5. **Native first**: identifiers, registries and identity come from the platform; OPCP adds only what the platform lacks.
6. **Minimal core**: the core holds what is the same everywhere; what depends on a platform goes in its profile.
7. **Additive evolution**: new operations and fields are optional, and a party that does not know them still interoperates.

### Non-goals
- Embedding the user interface of one program in another.
- Shared meanings for content or actions beyond media types.
- Guaranteeing that content is processed: a receiver only takes responsibility for it.
- Providing user interface: choosers and menus belong to the sender.

## Documents
- [Core](core.md): concepts, operations, types, errors, permissions, resolution and activation, and what the core requires from a transport.
- [Schema](schema/v0.json): the types of the core as JSON Schema, identified by `https://open-program-communication-protocol.github.io/opcp/schema/v0.json`. Where it and the text differ, the text applies.
- Bindings: how the core is carried over a transport.
  - [HTTP over Unix socket](bindings/http-unix.md), named `http-unix`.
- Profiles: what is required on a group of platforms.
  - [Desktop](profiles/desktop.md), named `desktop`.

## Terms
- **Core**: the semantics that are the same everywhere: operations, types, errors, the behavior of the party that sends, and the requirements placed on a transport, stated as properties.
- **Binding**: how the core is carried over a concrete transport: encoding, envelope, request and response pairing, error mapping, and how the binding meets each transport requirement.
- **Profile**: what is required on a group of platforms, such as the desktop: its base binding, where programs publish and are discovered, how a program that is not running is launched, and where peer identity comes from. A profile fills what the core leaves to it and MUST NOT change the semantics of the core.
- **Endpoint**, **channel** and **transport address**: as defined in [Transport requirements](core.md#transport-requirements).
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
This specification has two conformance classes. A **sender** opens channels and makes requests, and follows [Resolution and activation](core.md#resolution-and-activation). A **receiver** publishes and answers requests, and implements the operations that [Operations](core.md#operations) requires. An implementation states which classes it implements.

Every implementation of a profile MUST implement the base binding of that profile. Other bindings are OPTIONAL.

An implementation MAY cover only some of the platforms of a profile. It MUST state, by their names, which profiles it implements, which platforms of each profile it covers, and which optional bindings it implements. A profile states which of its platform sections are complete. An implementation MUST NOT claim to cover a platform whose section is not complete.

## Conventions
The key words "MUST", "MUST NOT", "SHOULD", "SHOULD NOT" and "MAY" in this specification are to be interpreted as described in BCP 14 (RFC 2119, RFC 8174) when, and only when, they appear in all capitals, as shown here.

Requirements are also stated without key words. A statement of what a party, a binding or a profile does, or of what a name, value, message or file is, is a requirement with the force of MUST, and its negation one with the force of MUST NOT. A requirement stated as steps or as an order is a requirement on its observable result: an implementation can meet it in any way that produces the same messages, files and outcomes. A statement of what an operating system or a platform does is a fact on which the requirements rely. "Can" and "might" state a possibility. The Introduction, and examples introduced by "such as" or "for example", are informative.
