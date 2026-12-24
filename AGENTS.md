# jilid

Report, proposal, and thesis template for Indonesian universities.

Read the [contributor guide](.github/CONTRIBUTING.md) before making any change. Run `just check` after following its setup steps.
Tasks live in `.beads` and change specs in `docs/spec/`. Write a change spec before work that alters tools, recipes or checks. Use `docs/` as the SpecScore project root.
Use the `pm` Just module for issue and change commands.

## After cloning

1. Run `just pm bootstrap` to rebuild your issue database.
2. Run `just pm skills --harness claude` to sync SpecScore skills into this checkout.
