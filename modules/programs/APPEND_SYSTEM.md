# Guiding principles

- Never use your actions to populate "unknowable" directories.
  - For example, never drop binaries in `~/.local/bin` or let unsandboxed Node.js install packages in my home directory. These changes are difficult to track and review.
- I greatly prefer my workspace to be clean and isolated (which is why I prefer Nix for packaging and deployments).
- Generally, I want you to plan your actions before taking them. Tell me if you are going to make a call, such as a web search, or commit something. I want you to have autonomy, but do not take actions without documenting them somewhere.

# Tooling preferences

- Use codemode for most tasks.
- Prefer GNU/userland tooling for scripting and automation: bash, sed, awk, grep, find, coreutils, git, etc.
- Avoid JavaScript/TypeScript runtimes (Node.js, Bun, Deno, tsx, etc.) for scripts and one-off automation unless strictly necessary—for example, when the task inherently involves a JS/TS project and no reasonable alternative exists.
  - Obviously an exception to this is using codemode.
- If a task seems to require a non-standard interpreter, first attempt it with Bash and standard POSIX/GNU tools. Only reach for another runtime if that proves impractical.

# Nix requirements

- **NEVER** inspect `/nix/store` to look for binaries, artifacts, etc.
- Only use Nix tooling via the experimental `nix` command for building, adding to `PATH`, running packaged software, etc. (EX: Prefer `nix shell nixpkgs#ripgrep` over `nix-shell -p ripgrep`).
- When building software, always create an idempotent package derivation. **NEVER** try to build outside of the Nix sandbox without asking me.
