# An agent puts a file in a pane of another program

<video src="agent-sends-to-pane.mp4" controls muted playsinline width="100%"></video>

A Claude Code agent, started in a folder with only `README.md` and no other context, is told: "Using the opcp command, open README.md in the tex-1 pane of Telier." Nothing about Telier or OPCP is explained to it beyond the name of the command. Telier is a terminal and editor workspace that has adopted OPCP; the agent and Telier share nothing else.

## What happened over OPCP

1. `opcp --help`: the agent reads the help of the command line client. This is the only documentation it uses.
2. `opcp running`: discovery. The client lists `$XDG_RUNTIME_DIR/opcp/`, where each live instance of a program publishes a Unix socket at `opcp/<program>/<instance>`, and asks each instance for its manifest. It finds one instance: `io.github.rafa-capilla.telier/nbrgokhr  Telier  describe`.
3. `opcp targets io.github.rafa-capilla.telier/nbrgokhr`: the `targets` operation (`GET /targets` over HTTP on the socket). Telier answers with the places inside it that accept content; one is the pane `Test project › Test workspace › tex-1`, with identifier `Test project:Test workspace:tex-1`, accepting `text/*`.
4. `opcp send --target "Test project:Test workspace:tex-1" io.github.rafa-capilla.telier/nbrgokhr file:README.md`: the `deliver` operation (`POST /`). The client sends one content item: media type `text/markdown` (from shared-mime-info), the file's `file://` URI, its name, and the open file itself as a descriptor passed over the socket (`SCM_RIGHTS`), so Telier reads it without needing access to the path. Telier answers with success (exit status 0) and the file appears in tex-1.

Four commands and no failed attempts; about 9 seconds of work.

## What is not in the video
- No integration between Claude Code and Telier: no plugin, no MCP server, no configuration. The agent only has a shell with `opcp` in it.
- Telier runs isolated (its own runtime directory), so it is the only program the agent finds.
