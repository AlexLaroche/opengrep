(* Maps of maps keyed by strings, such as module key to exported name. *)

let mem (key : string) (name : string)
    (nested : 'a Common.SMap.t Common.SMap.t) : bool =
  Option.fold ~none:false
    ~some:(fun (inner : 'a Common.SMap.t) -> Common.SMap.mem name inner)
    (Common.SMap.find_opt key nested)

let add (key : string) (name : string) (value : 'a)
    (nested : 'a Common.SMap.t Common.SMap.t) : 'a Common.SMap.t Common.SMap.t =
  Common.SMap.update key
    (fun (inner : 'a Common.SMap.t option) ->
      Some
        (Common.SMap.add name value
           (Option.value inner ~default:Common.SMap.empty)))
    nested
