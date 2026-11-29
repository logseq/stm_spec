include State_machine

let precond state event =
  match state with In_flight _ -> true | Delivered | Exhausted -> event = Inspect

let postcond state event { next; effects } =
  match state, event with
  | _, Inspect -> next = state && effects = []
  | In_flight _, Accepted -> (match next with Delivered -> effects = [] | In_flight _ | Exhausted -> false)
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
