# stm_spec

An interface-only OCaml package. `Stm_spec.S` describes a pure state transition and its requested output instructions. `Stm_spec.TEST` extends it with preconditions, postconditions and a state-dependent QCheck input generator.

For OCaml, build with `dune build -p stm_spec @install` or install with `opam install ./stm_spec.opam`. Add `stm_spec` to your Dune `libraries` and package dependencies, then use `include Stm_spec.S` or `include Stm_spec.TEST`.

For Melange, build with `dune build -p stm_spec_melange @install` or install with `opam install ./stm_spec_melange.opam`. Add `stm_spec_melange` to your Dune `libraries` and package dependencies, then use `include Stm_spec_melange.S`. Both packages use the same reducer signature. The QCheck contract is available through the OCaml package.

## Development

This repository uses the fixed Logseq OCaml toolchain below. Do not upgrade
these tools independently. Any toolchain change requires explicit coordinated
approval across the Logseq OCaml repositories, then refresh `toolchain.env`,
CI, any lockfiles, docs and caches together and rerun the build and test suite.

- OCaml compiler 5.5.2
- opam CLI 2.6.1
- Dune 3.24.2
- Melange 7.0.1-55

This native and interface-only Melange library does not use js_of_ocaml,
`js_of_ocaml-compiler`, `js_of_ocaml-ppx`, `dune-build-info` or
`dune-configurator`. It has no checked-in opam lockfile or OCaml CI lane, so
`toolchain.env` and `scripts/check-toolchain.sh` are the local drift guard.

Install opam CLI 2.6.1, then create a fresh local switch and pin the build tools
before installing dependencies:

```sh
opam switch create . --no-install --yes --packages=ocaml-base-compiler.5.5.2,dune.3.24.2,melange.7.0.1-55
eval "$(opam env)"
opam install . --deps-only --with-test --yes
./scripts/check-toolchain.sh
```

The switch creation pins every build tool with `--no-install`, so local packages
cannot auto-install against floating tools. If dependency solving proposes
changing any pinned tool, stop instead of upgrading and adjust the coordinated
toolchain first. Build all packages and run the tests:

```sh
dune build @all -j2
dune runtest -j2
```

## Example: retrying a webhook delivery

A network timeout requests a resend; an acknowledgement completes delivery. The reducer never sends a request itself. See [the business interface](examples/state_machine.mli) and [the test interface](examples/test_contract.mli) for how to include the signatures while sharing types.

Build the private example library from the repository root with `dune build examples/delivery_example.cma`. It has no executable and is not installed. Within this Dune project, a consumer can add `(libraries delivery_example)` and use the wrapped modules directly:

~~~ocaml
module Machine = Delivery_example.State_machine
module Contract = Delivery_example.Test_contract

let check_timeout state =
  let transition = Machine.step state Machine.Timeout in
  Contract.postcond state Machine.Timeout transition
~~~
