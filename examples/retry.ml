module Delivery = struct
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
end

module _ : Stm_spec.S = Delivery

module Contract = struct
  include Delivery

  let precond state event =
    match state with In_flight _ -> true | Delivered | Exhausted -> event = Inspect

  let postcond state event { next; effects } =
    match state, event with
    | _, Inspect -> next = state && effects = []
    | In_flight _, Accepted -> next = Delivered && effects = []
    | In_flight budget, Timeout ->
        (match next with
         | In_flight left -> left >= 0 && left = budget - 1 && effects = [Resend]
         | Exhausted -> budget = 0 && effects = []
         | Delivered -> false)
    | (Delivered | Exhausted), (Accepted | Timeout) -> false

  let arb_input_event state =
    let events = match state with
      | In_flight _ -> [Accepted; Timeout; Inspect]
      | Delivered | Exhausted -> [Inspect]
    in
    QCheck.oneof_list ~print:show_input_event events
end

module _ : Stm_spec.TEST = Contract

let () =
  let open Contract in
  match initial { max_retries = 1 } with
  | Error (Negative_retry_budget budget) ->
      failwith (Printf.sprintf "negative retry budget: %d" budget)
  | Ok start ->
      ignore (List.fold_left (fun state event ->
        assert (precond state event);
        let transition = step state event in
        assert (postcond state event transition);
        let instructions = List.map (function Resend -> "resend") transition.effects in
        Printf.printf "%s -> %s; instructions=[%s]\n" (show_input_event event)
          (show transition.next) (String.concat ", " instructions);
        transition.next) start [Timeout; Accepted])
