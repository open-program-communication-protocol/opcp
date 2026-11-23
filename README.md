# Open Program Communication Protocol (OPCP)

> [!WARNING]
> Work in progress. The core and the HTTP over Unix socket binding are drafts; the desktop profile and the schema are not written yet. Anything may change.

## Documents
- [Core](core.md): concepts, operations, types, errors, resolution and activation, and what the core requires from a transport.
- [Schema](schema/): machine-readable types.
- Bindings: how the core is carried over a transport.
  - [HTTP over Unix socket](bindings/http-unix.md)
- Profiles: what is required on a platform.
  - [Desktop](profiles/desktop.md)

## Terms
- **Core**: the semantics that are the same everywhere: operations, types, errors, the behavior of the party that sends, and the requirements placed on a transport, stated as properties.
- **Binding**: how the core is carried over a concrete transport: encoding, envelope, request and response pairing, error mapping, and how the binding meets each transport requirement.
- **Profile**: what is required on a platform: its base binding, where programs publish and are discovered, how a program that is not running is launched, and where peer identity comes from. A profile fills what the core leaves to it and MUST NOT change the semantics of the core.
- Every implementation of a profile MUST implement the base binding of that profile. Other bindings are OPTIONAL; they are announced in the manifest and used only when both parties implement them.

## Conventions
The key words MUST, MUST NOT, SHOULD, SHOULD NOT and MAY are to be interpreted as described in RFC 2119 and RFC 8174 when, and only when, they appear in all capitals.
