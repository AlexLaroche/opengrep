(* Maps of maps keyed by strings, such as module key to exported name. *)

(* Whether [nested] binds [name] under [key]. *)
val mem : string -> string -> 'a Common.SMap.t Common.SMap.t -> bool

(* [nested] with [name] bound to [value] under [key]. *)
val add :
  string -> string -> 'a -> 'a Common.SMap.t Common.SMap.t ->
  'a Common.SMap.t Common.SMap.t
