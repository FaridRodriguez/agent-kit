# agent-kit

My personal collection of reusable skills, agent definitions and prompts for AI assistants.

## Structure

- `skills/` contains portable skills, one directory per skill, with a `SKILL.md`
  in each directory. `skills/template/` is a starter format.
- `agents/` contains provider-neutral agent or persona definitions.
- `prompts/` contains reusable prompts and commands.
- `providers/claude/` and `providers/gemini/` contain provider-specific files.

## Install

Run `./install.sh` to symlink the shared skills, agent definitions, and prompts
into `~/.claude` and `~/.gemini`. Prompts are exposed as each provider's
`commands` directory. Claude-specific `hooks/` and `settings.json` are linked
when present.

The installer creates missing parent directories and is safe to rerun. It
updates existing symlinks, but leaves existing non-symlink files or directories
untouched and reports them as skipped.
