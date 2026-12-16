# OPCP demos

Four short recordings of OPCP on Linux, each with what happened over the protocol step by step.

## An agent draws with a person in a pane of another program

<video src="agent-draws-in-pane.mp4" controls muted playsinline width="100%"></video>

A Claude Code session in Telier is asked to draw a title in the style of a hand-made sketch. It sees the drawing and draws in it through Telier's operations, and redraws it when the person corrects it with the pen. [What happened](agent-draws-in-pane.md)

## An agent uses an operation of a program it has never seen

<video src="agent-calls-operation.mp4" controls muted playsinline width="100%"></video>

A Claude Code agent with no context is asked to add a task to "my todo list". It finds the running program, reads its manifest and calls its operation. The program is a JSON manifest and a few lines of shell. [What happened](agent-calls-operation.md)

## "Send to…" from a file manager

<video src="file-manager-send-to.mp4" controls muted playsinline width="100%"></video>

From Dolphin's context menu, a file goes to a Claude Code session, which has adopted OPCP, and then to Kate, which has not and is launched through its desktop entry. [What happened](file-manager-send-to.md)

## An agent puts a file in a pane of another program

<video src="agent-sends-to-pane.mp4" controls muted playsinline width="100%"></video>

A Claude Code agent with no context is asked to open a file in a given pane of Telier. It lists the pane as a target of the running instance and delivers the file there. [What happened](agent-sends-to-pane.md)
