# j3hn's Nix-flake! ❄️

>"The Nix expression language is a simple, untyped, purely functional language. It is not a
general purpose programming language. Its only purpose is to describe components and
compositions. A component is created through the derivation primitive operation, which
accepts all information necessary to build the component. This includes its dependencies,
which are other derivations or sources."[^dolstra]

[^dolstra]: Eelco Dolstra, *The Purely Functional Software Deployment Model* (PhD thesis, Utrecht University, 2006). https://nixos.org/~eelco/pubs/phd-thesis.pdf

---

My NixOS configuration. It is organized around the dendritic pattern so that
configuration is split into small, self-contained modules rather than one large
per-host file, with support for multiple hosts as I add machines.

## Layout

`flake.nix` uses `flake-parts` and `import-tree` to automatically load the
module tree. Nothing needs to be registered by hand, and modules can be moved
without breaking their consumers.

- **Host modules** (`nixosConfigurations.<name>`): one per machine, listing
  which modules that host uses. Files prefixed with `_` (such as
  `_macbook-pro-hardware-configuration.nix`) are ignored by `import-tree` and imported
  explicitly where needed. Adding a machine only means adding a host module
  and choosing which program modules to import.
- **Program modules** (`flake.nixosModules.*`): reusable NixOS modules, plus
  any packages (`perSystem.packages.*`) or flake apps (`perSystem.apps.*`)
  those programs need.
- **Library modules** (`flake.lib.*`): shared helper functions.
- **Dotfiles** (`dots/`): plain configuration files. Wrappers can either read
  these directly from a local checkout during development (via `nixtow`) or
  fall back to the copies inside the store.

## Hosts

| Host | Platform | Rebuild Command |
| --- | --- | --- |
| `macbook-pro` | `aarch64-linux` | `sudo nixos-rebuild switch --flake <flake-input>#macbook-pro --impure` |
| `main-rig` | `x86_64-linux` | `sudo nixos-rebuild switch --flake <flake-input>#main-rig` |

## Running packages

Packages exposed by modules can be run or built directly without installing
them on a host first. The current runnable packages are:

| Name | Description | Run Command |
| --- | --- | --- |
| Helix | Modal text editor | `nix run .#helix` |
| Niri | Scrolling Wayland window manager | `nix run .#niri` |
| Pi | Highly customizable agentic harness | `nix run .#pi` |

## Updating pi extensions

Pi extensions are bundled into the Nix store rather than downloaded by pi at
runtime. The npm packages live in the `pi-extensions` module's `package.json`.

1. Add new packages or bump versions in the `pi-extensions` module's
   `package.json`.
2. Run the updater:

   ```bash
   nix run <flake-input>#update-pi-extensions
   ```

   It regenerates `package-lock.json` using a temporary npm cache, updates
   `npmDepsHash`, stages the files, and verifies the build. If the lockfile has
   not changed, it exits early.
3. If you added a new package, add its name to the `packages` list in the
   `ai-tooling` module (`pi.coding-agent.settings.packages`).
4. Rebuild Pi.
