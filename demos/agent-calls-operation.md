# An agent uses an operation of a program it has never seen

<video src="agent-calls-operation.mp4" controls muted playsinline width="100%"></video>

A Claude Code agent, started in an empty folder with no context, is told: "Using the opcp command, add "Buy milk" to my todo list." On the right, a todo list is running. The agent is told nothing about it.

## The program
The todo list is a few lines of shell ([`todo.sh`](todo.sh)) around `opcp listen`, the listening side of the command line client, given a manifest ([`todo.json`](todo.json)):

```json
{
  "id": "org.example.Todo",
  "name": "Todo",
  "operations": [
    {
      "name": "add_task",
      "title": "Add task",
      "description": "Add a task to the end of the todo list.",
      "input_schema": {
        "type": "object",
        "properties": {"text": {"type": "string", "description": "The task"}},
        "required": ["text"]
      }
    }
  ]
}
```

`opcp listen --manifest todo.json org.example.Todo` publishes an instance, answers `describe` with that manifest, and prints each call it receives; the script adds the task to a file and redraws the list. That is all the program does to be reachable.

## What happened over OPCP

1. `opcp --help`: the agent reads the help of the client.
2. `opcp programs text:"Buy milk"` and `opcp running`: discovery. No program offers to take that text as content, but `running` lists one live instance, `org.example.Todo/qhumjgq3  org.example.Todo  describe`, found as a Unix socket under `$XDG_RUNTIME_DIR/opcp/org.example.Todo/`.
3. `opcp describe org.example.Todo/qhumjgq3`: the `describe` operation (`GET /` over HTTP on the socket). The answer is the manifest above: the agent learns the operation `add_task`, what it does, and the schema of its arguments. It also asks for `targets`; there are none.
4. `opcp call org.example.Todo/qhumjgq3 add_task '{"text":"Buy milk"}'`: the `call` operation (`POST /add_task` with the JSON arguments). The program answers `{}` (success) and "Buy milk" appears in the list.

About 10 seconds of work, with no failed attempts.

## What it shows
- A program becomes usable by an agent, or by any other program, by declaring its operations in JSON; no SDK, no server to configure, no integration on the agent's side.
- The agent found the operation and its arguments at run time, from the program itself.
