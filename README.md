# agentic-dev

Run a coding agent in a network-walled container that builds and tests your
code inside network-walled dev containers on one or more remote hosts, all
reached over SSH.

`agentic-dev` is meant to be vendored into a project repo (as a submodule or
subtree). The project must supply source trees and an `agentic-dev.yml`; this
repo supplies the machinery.

## Getting started

1. Scaffold a project. From any agentic-dev checkout, point `setup` at a new
   (non-existent) directory:
   ```
   /path/to/agentic-dev/setup /path/to/myproject
   ```
   This initializes `/path/to/myproject` as a git repo with agentic-dev as a
   submodule and creates the initial layout:
   ```
   /path/to/myproject/
   ├── agentic-dev/          # this repo
   ├── agentic-dev.yml       # your config
   ├── agent -> agentic-dev/agent
   ├── dev   -> agentic-dev/dev
   ├── AGENTS.md             # agent instructions (mounted into the agent)
   └── src/                  # your source trees, one git submodule each
   ```
2. Edit `agentic-dev.yml`. Every option is documented inline in
   [`template/agentic-dev.yml`](template/agentic-dev.yml).
3. Add your source trees as git submodules under `src/`:
   ```
   cd /path/to/myproject && git submodule add <url> src/<name>
   ```
4. On your workstation, launch the agent:
   ```
   ./agent/run
   ```
   This first sets up the directories configured in `agentic-dev.yml` on the
   remote hosts and builds and starts every configured dev container there.
   Then it opens tmux with the agent in the first window, a shell in the
   second, and an ssh session to each dev container in the rest. The agent can
   `ssh <container-name>` into any dev container to build and test.

Talk to the local dev container directly with `dev/ssh [command...]`.

## Agents

`project.agent` names a directory with an `agent.yml` compose fragment and
whatever it needs, looked up in `~/.local/share/agentic-dev/agent/<name>`
first, then in agentic-dev's own [`agent/`](agent). Its mandatory top-level
`x-command` is what the first tmux window runs. An agent service with a
`network_mode` of its own stays off the walled network and the egress proxy.
To add one, copy the setup of an existing agent.

## One-off sandboxes

To run an agent on a directory without scaffolding a project for it, run
`/path/to/agentic-dev/agent-sandbox` from that directory. See its `--help`.
To talk to an agent without sharing any directory, run
`agent-sandbox --scratch` from anywhere: it gets an empty temporary one.
To let the agent read the directory without changing it, add `--read-only`.

## Poking at things by hand

`./run-on <container> [command...]` is the agent's own `run-on` for the
workstation shell: sync the local sources to a dev container and run a command
there, or a shell if there is none. It needs `./agent/run` going.

When an agent's browser login ends on a page like
`http://127.0.0.1:38777/callback?code=...` that fails to load, pass that URL to
`agent/curl`.

## Networking model

The agent and dev containers have no direct route out. All egress goes through
a proxy that only allows the hostnames derived from your config, the same list
for both.

Every container can reach every other container by name, so agents can
cross-build and cross-test across hosts.

The SSH tunnels from the agent and dev containers to the hosts are held open by
sidecar containers that use your own `~/.ssh`. They never prompt: `ssh <host>`
must already work unattended from the host, or the tunnel fails. `~/.ssh` is
mounted read-only, so the key must be unencrypted or loaded into your ssh agent.
The agent is forwarded to the hosts, which then need no keys of their own.
The tunnels between the dev containers come up with `./agent/run` and are not
restored once it is gone. With two or more dev containers, `./agent/run`
refuses to start unless `ssh-add -l` lists a key.
