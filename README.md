# stm_spec

An interface-only OCaml package. `Stm_spec.S` describes a pure state transition and its requested output instructions. `Stm_spec.TEST` extends it with preconditions, postconditions and a state-dependent QCheck input generator.

Build with `dune build @install` or install locally with `opam install .`. Add `stm_spec` to your Dune `libraries` and package dependencies. A consumer interface can use `include Stm_spec.S` or `include Stm_spec.TEST`. There is no implementation to select or link.
