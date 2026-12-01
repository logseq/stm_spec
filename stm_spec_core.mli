(** A pure reducer. *)
module type S = sig
  type t
  (** Machine state. If the concrete module exposes state constructors in its
      [.mli], declare the variant [private] so callers can match on states but
      cannot construct them directly. Otherwise, leave [t] abstract. *)

  type input_event
  type output_instruction

  type transition =
    { next : t
    ; effects : output_instruction list
    }

  type config
  type init_error

  val initial : config -> (t, init_error) result

  val step : t -> input_event -> transition
  (** Compute the next state and requested instructions without executing them. *)

  val show_input_event : input_event -> string
  val show : t -> string
end
