# update-hub-trial

A throwaway project that UpdateHubGG's updates are tried with. It is a small Windows service, `UpdateHubTrial`, in
`%ProgramFiles%\UpdateHubTrial`: it answers `http://127.0.0.1:48791/` with its version, and a tray icon says the same,
and whether it runs as administrator. It does nothing useful, and is deleted after the trials.

- `scripts/setup.ps1 -Tag <tag>`: the first install, from a PowerShell opened as administrator.
- `scripts/update.ps1 -Tag <tag>`: installs the checkout's version (UpdateHubGG runs it).
- `scripts/remove.ps1`: removes all of it, from a PowerShell opened as administrator.

It is compiled on the PC with the C# compiler that Windows has. It downloads nothing.

This release fails half way, on purpose: the version before it has to be put back.
