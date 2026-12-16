# An agent draws with a person in a pane of another program

<video src="agent-draws-in-pane.mp4" controls muted playsinline width="100%"></video>

A Claude Code session runs in a terminal pane of Telier, a terminal and editor workspace that has adopted OPCP. The person asks it to draw, sketches the start of a title by hand, and asks for the word "TELIER" in that style; then corrects the result by drawing over it, and asks for a happy face. The agent sees the drawing and draws in it through operations that Telier offers over OPCP.

## The pieces
- **Telier** publishes an instance of `io.github.rafa-capilla.telier` whose manifest offers, among others, the operations `list_panes` (the panes open, with their addresses), `read_pane` (what a pane shows, as content: for a drawing, a PNG of it), `draw_strokes` (add pen strokes to a drawing, in one change the person can undo) and `draw_undo` (undo the last changes of a drawing, whoever made them).
- **The Claude Code session** runs with a plugin ([opcp-claude-code](https://github.com/rafa-capilla/opcp-claude-code)) that starts [opcp-mcp](https://github.com/open-program-communication-protocol/opcp-mcp), whose `call` tool performs an operation of any program over OPCP.
- **The folder** of the session has a `CLAUDE.md` that tells the agent that Telier is the program it runs in, to see its panes with `list_panes` and `read_pane`, and, when the person says "I want to draw", to open a draw pane with Telier's own command, `telier pane open draw --at right`. The operations for drawing are not mentioned there; the agent finds them in the manifest.

## What happened over OPCP

1. **"I want to draw"**: `list_panes` (`POST /list_panes` on Telier's socket) shows no draw pane, so the agent opens one with `telier pane open draw --at right` (not OPCP). The person sketches "TE" with a long bar.
2. **"I want a telier title with that style but straight"**: `read_pane` returns the drawing as an `image/png` item, which the agent looks at. `opcp describe io.github.rafa-capilla.telier` (`GET /`) gives it the manifest, with `draw_strokes` and the schema of its arguments. It calls `draw_strokes` with an empty list to learn the size of the drawing, then with the strokes of the word, and reads the pane again to check the result.
3. **"preserve the inclination"**: `draw_undo` removes the upright word, `draw_strokes` draws it slanted, `read_pane` checks it.
4. **"2 corrections applied"**: the person has marked two corrections over the word with the pen. The agent reads the pane, undoes its last version (which also takes away the marks), redraws the word with both corrections, and checks it.
5. **"nice! happy face!"**: it computes the points of a circle, the eyes and the smile, and draws them with `draw_strokes`.

Every step on the drawing is an operation of Telier performed over OPCP, and every change the agent makes is one the person can undo in Telier.

## What it shows
- A program becomes something an agent can work in, beside a person, by offering a few operations: one to read what it shows and a couple to change it.
- The agent learned the drawing operations and their arguments at run time, from the program itself.
