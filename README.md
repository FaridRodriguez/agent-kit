# agent-kit

My personal collection of reusable skills, agent definitions and prompts for AI assistants.

## Structure

- `skills/` contains portable skills, one directory per skill, with a `SKILL.md`
  in each directory. Copy `templates/skill/` to start a new one.
- `agents/` contains provider-neutral agent or persona definitions, one Markdown
  file each. Provider-specific configuration belongs under `providers/`.
- `prompts/` contains reusable prompts and commands, one Markdown file each.
- Keep READMEs and other non-definition files out of `skills/`, `agents/` and
  `prompts/`: every `.md` file there is loaded as an agent or command.
- `providers/claude/` and `providers/gemini/` contain provider-specific files.

## Install

```bash
./install.sh            # all providers
./install.sh claude     # one provider
./install.sh --help     # list providers
```

The installer symlinks the shared skills, agents and prompts into each
provider's home (`~/.claude`, `~/.gemini`). Prompts become the provider's
`commands` directory. Claude's `hooks/` and each provider's `settings.json` are
linked when present.

Skills are linked one by one, so skills from other sources (such as Claude's
`synced/` folder) stay in place, and links to skills removed from the repo are
cleaned up. The installer is safe to rerun: it updates existing symlinks and
skips any real file or directory in the way.
