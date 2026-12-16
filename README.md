# Open Program Communication Protocol (OPCP)

> [!WARNING]
> Draft (version 0).

OPCP lets programs find each other, send each other content and use each other's operations, without an intermediary. A program that adopts it says what it accepts and which operations it offers; any other program (an app, a script, an agent) can discover it and use them.

See it working: [four short demos](https://open-program-communication-protocol.github.io/opcp/demos/), in which an agent draws with a person in another program, an agent uses a program it has never seen, a file manager sends to programs with and without OPCP, and an agent puts a file in a pane of another program.

## Example
A running program publishes a Unix socket under `$XDG_RUNTIME_DIR/opcp/<program>/<instance>` and speaks HTTP over it:

```console
$ ls $XDG_RUNTIME_DIR/opcp/
org.example.Notes
$ S=$(ls -d $XDG_RUNTIME_DIR/opcp/org.example.Notes/* | head -1)

# What it accepts and offers
$ curl --unix-socket $S -H 'OPCP-Version: 0' http://localhost/
{"id":"org.example.Notes","name":"Notes","accepts":["text/*"],"operations":[{"name":"open",...}]}

# Perform one of its operations
$ curl --unix-socket $S -H 'OPCP-Version: 0' --json '{"path":"/home/me/notes.md"}' http://localhost/open
{"tab":"t2"}

# Hand it content
$ curl --unix-socket $S -H 'OPCP-Version: 0' --json '{"content":[{"media_type":"text/plain","text":"Hello"}]}' http://localhost/
{}
```

## Status
Implemented on Linux, except Snap and confinement other than Flatpak. macOS and Windows are open. Reference implementation: [opcp-rs](https://github.com/open-program-communication-protocol/opcp-rs) (Rust library and `opcp` CLI). [opcp-mcp](https://github.com/open-program-communication-protocol/opcp-mcp) lets an MCP client send and receive content and perform operations over OPCP.

## Principles
1. **No intermediary**: parties connect directly. Nothing has to run besides the programs themselves, and what they share is files with a convention.
2. **The receiver decides**: what to do with what it receives, whether to take it, and who may send it.
3. **No common verbs**: content is delivered without saying what to do with it, and each program names its own actions.
4. **Useful before adoption**: a program that has not adopted OPCP is reachable through the native mechanisms of its platform.
5. **Native first**: identifiers, registries and identity come from the platform; OPCP adds only what the platform lacks.
6. **Minimal core**: the core holds what is the same everywhere; what depends on a platform goes in its profile.
7. **Additive evolution**: new operations and fields are optional, and a party that does not know them still interoperates.

## Non-goals
- Embedding the user interface of one program in another.
- Shared meanings for content or actions beyond media types.
- Guaranteeing that content is processed: a receiver only takes responsibility for it.
- Providing user interface: choosers and menus belong to the sender.

## Why not…
- **D-Bus**: the closest, and OPCP borrows its activation and the trust model of its session bus. But it needs a bus daemon, is used almost only on Linux, and each program exposes its own interfaces with no common way to say what it accepts or offers.
- **Portals** (Flatpak): services of the system for sandboxed apps, with fixed verbs; one program cannot reach the actions of another.
- **"Open with" and "Share"**: closed menus that hand a file to a whole program, without knowing what is open in it or whether it took the file.
- **MCP**: made for an AI application to use tools that someone configured; it has no discovery of what is on the machine and is not meant for programs to use each other. A program that already offers MCP tools can offer the same ones as operations.

## Specification
- [Core](core.md): terms, conformance, conventions, transport requirements, types, operations, errors, permissions, resolution and activation.
- [Schema](schema/v0.json): the types of the core as JSON Schema, identified by `https://open-program-communication-protocol.github.io/opcp/schema/v0.json`. Where it and the text differ, the text applies.
- [HTTP over Unix socket](bindings/http-unix.md), the binding named `http-unix`.
- [Desktop](profiles/desktop.md), the profile named `desktop`.

## Vision
- **Programs built from programs**: programs publish their APIs over OPCP, so that each one can focus on what it does best and take the rest from the others. A code editor could show a repository's history with the Git client already on the machine; a chat app could remove the background of a photo with the image editor the user has.
- **Other devices**: programs reach each other across devices over the network. The core states what it needs from a transport as properties, so a binding and a profile for the network can add this without changing what is local.
