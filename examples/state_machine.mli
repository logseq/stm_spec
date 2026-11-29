type t = private In_flight of int | Delivered | Exhausted
type input_event = Timeout | Accepted | Inspect
type output_instruction = Resend
type config = { max_retries : int }
type init_error = Negative_retry_budget of int

include Stm_spec.S
  with type t := t
   and type input_event := input_event
   and type output_instruction := output_instruction
   and type config := config
   and type init_error := init_error
