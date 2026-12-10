# "Send to…" from a file manager, to an agent session and to a program that knows nothing of OPCP

<video src="file-manager-send-to.mp4" controls muted playsinline width="100%"></video>

In Dolphin, the KDE file manager, `README.md` is sent twice through a "Send to…" entry of its context menu: first to a Claude Code session open in Dolphin's terminal panel, then to Kate, a text editor. The session has adopted OPCP through a plugin; Kate has not.

## The pieces
- **"Send to…"** is a Dolphin service menu ([`opcp-send-to.desktop`](opcp-send-to.desktop), in `~/.local/share/kio/servicemenus/`) that runs a short shell script ([`opcp-send-to`](opcp-send-to), in the `PATH`) with the selected files. The script uses the `opcp` command line client and `kdialog` for the list; Dolphin itself is unchanged.
- **The Claude Code session** runs with a plugin ([opcp-claude-code](https://github.com/rafa-capilla/opcp-claude-code)) that starts `opcp-mcp` ([opcp-mcp](https://github.com/open-program-communication-protocol/opcp-mcp)), an MCP server that publishes the session as an instance of `com.anthropic.ClaudeCode` with one target, named after its folder and start time (`opcp-demo · 12:09`).
- **Kate** has no manifest and no live instance; it is known only through its desktop entry (`org.kde.kate.desktop`, `MimeType=text/plain;…`, `Exec=kate -b %U`).

## What happened over OPCP

1. **Offering receivers**: the script runs `opcp programs --targets file:README.md`. The client gathers the candidates for one `text/markdown` file: the programs in the native registry (desktop entries) whose media types match it, here Kate, KWrite, Okular and VSCodium, and the targets of the live instances that accept it, found by listing `$XDG_RUNTIME_DIR/opcp/` and asking each instance for `targets` (`GET /targets`). The session appears as `opcp-demo · 12:09`. These are the entries of the list.
2. **To the session**: choosing it runs `opcp send --target <id> com.anthropic.ClaudeCode/<instance> file:README.md`, the `deliver` operation (`POST /` on the session's socket) with one item: media type `text/markdown`, the `file://` URI, the name, and the open file passed as a descriptor (`SCM_RIGHTS`). `opcp-mcp` takes it, keeps a private copy, and the plugin puts a mention of that copy in the prompt box, unsent ("Received via OPCP: @…/1.md"), so the person reads it before sending it.
3. **To Kate**: choosing it runs `opcp send org.kde.kate file:README.md`. Kate has no manifest and no instance publishing, so the client launches it through its desktop entry with the file, as "Open with" would, and reports `launched` (exit status 4): the content was handed over without a confirmation from the receiver.

## What it shows
- One sender reaches both a program that adopted OPCP (by a socket and a target inside it) and one that did not (through the platform's own registry), from the same list.
- The sender is a shell script; the receiver in the session is an MCP server. Neither side knows the other.
