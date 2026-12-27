---
name: friction-feedback
description: Use whenever you hit friction in your tooling or environment while working, so it gets fixed instead of silently worked around. Examples include tool calls that fail repeatedly, an MCP server that is awkward to use (many calls for one simple task), missing access that forces a workaround (e.g. no access to the user's browser), or a command that only works with a hacky wrapper. Applies to feedback for the user or for another agent.
user-invocable: false
---

Do not silently work around friction. At the end of your reply, add a short **Friction** section that lists each issue you ran into:

- **What happened:** the awkward, failing, or hacky thing, and how often it occurred.
- **Workaround:** what you did instead, if anything.
- **Suggested fix:** what should change, and where (tool, MCP server, config, instructions, or environment).

Keep it concise, one or two lines per item. Leave the section out if nothing came up.
