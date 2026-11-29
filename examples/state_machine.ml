type t = In_flight of int | Delivered | Exhausted
type input_event = Timeout | Accepted | Inspect
type output_instruction = Resend
type transition = { next : t; effects : output_instruction list }
type config = { max_retries : int }
type init_error = Negative_retry_budget of int

let initial { max_retries } =
  if max_retries < 0 then Error (Negative_retry_budget max_retries)
  else Ok (In_flight max_retries)

let step state event =
  match state, event with
  | In_flight remaining, Timeout when remaining > 0 ->
      { next = In_flight (remaining - 1); effects = [Resend] }
  | In_flight _, Timeout -> { next = Exhausted; effects = [] }
  | In_flight _, Accepted -> { next = Delivered; effects = [] }
  | _, Inspect | (Delivered | Exhausted), _ -> { next = state; effects = [] }

let show = function
  | In_flight remaining -> Printf.sprintf "in flight (%d retries left)" remaining
  | Delivered -> "delivered"
  | Exhausted -> "exhausted"

let show_input_event = function
  | Timeout -> "timeout" | Accepted -> "accepted" | Inspect -> "inspect"
