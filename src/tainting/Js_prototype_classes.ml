(* JS/TS classes written with a constructor function and its prototype,

       function X(a) { this.a = a; }
       X.prototype = { m: function () { ... }, k: 1 };
       X.prototype.n = function () { ... };

   as the ES class they stand for,

       class X {
         constructor(a) { this.a = a; }
         m() { ... }
         k = 1;
         n() { ... }
       }

   so that the interfile analysis, which knows ES classes, sees the methods
   of X: they share [this] with each other and with the constructor,
   [this.m()] in one of them calls another, and [new X().m()] calls m.

   A function is rewritten when it is declared once at the top level of a
   file, the top level of the same file assigns its prototype one object
   literal or members right after it (an export of it may come between),
   and the file neither calls it without [new] ([X(a)]) nor tests
   [instanceof X], the guard of a function meant to be called so:
   such a call of an ES class does not resolve. A call without [new] from
   another file, with no guard, is not seen. The assignments that made
   the class are removed, so the class spans them and nothing else. An arrow
   function member does not bind [this], so it stays a field.

   The function bodies are kept as they are. The rule patterns of the
   interfile analysis match the program as written ([as_written]): a
   pattern of the prototype form, or of the function, still matches, and
   its ranges are those of the rewritten program's functions. *)

module G = AST_generic

(* [X] of [X.prototype] *)
let prototype_of (e : G.expr) : string option =
  match e.G.e with
  | G.DotAccess
      ( { e = G.N (G.Id ((name, _), _)); _ },
        _,
        G.FN (G.Id (("prototype", _), _)) ) ->
      Some name
  | _ -> None

(* [fdef] as a method: without the TS parameter [this: T], which annotates
   [this] and takes no argument but is parsed as the first parameter. *)
let to_method (fdef : G.function_definition) : G.function_definition =
  let fparams =
    match Tok.unbracket fdef.G.fparams with
    | G.Param { pname = Some ("this", _); _ } :: rest ->
        let l, _, r = fdef.G.fparams in
        (l, rest, r)
    | _ -> fdef.G.fparams
  in
  { fdef with G.fkind = (G.Method, snd fdef.G.fkind); fparams }

(* A function that binds [this], as a method. *)
let as_method (fdef : G.function_definition) : G.function_definition option =
  match fst fdef.G.fkind with
  | G.Function
  | G.LambdaKind
  | G.Method ->
      Some (to_method fdef)
  | _ -> None

(* A property of the object assigned to the prototype, as a class member. *)
let member_of_property (G.F st as field : G.field) : G.field =
  match st.G.s with
  | G.DefStmt (ent, G.FuncDef fdef) -> (
      match as_method fdef with
      | Some meth -> G.F { st with G.s = G.DefStmt (ent, G.FuncDef meth) }
      | None -> field)
  | G.DefStmt (ent, G.FieldDefColon vdef) ->
      G.F { st with G.s = G.DefStmt (ent, G.VarDef vdef) }
  | _ -> field


(* The class and the members that a top-level statement adds to the
   prototype of a function, if it does. *)
let members_of_stmt (st : G.stmt) : (string * G.field list) option =
  match st.G.s with
  | G.ExprStmt ({ e = G.Assign (lhs, _, rhs); _ }, _) -> (
      match (prototype_of lhs, lhs.G.e, rhs.G.e) with
      | Some cls, _, G.Record (_, props, _) ->
          Some (cls, List.map member_of_property props)
      | ( None,
          G.DotAccess (proto, _, G.FN (G.Id ((name, tok), id_info))),
          G.Lambda fdef ) -> (
          match (prototype_of proto, as_method fdef) with
          | Some cls, Some meth ->
              let ent =
                {
                  G.name = G.EN (G.Id ((name, tok), id_info));
                  attrs = [];
                  tparams = None;
                }
              in
              Some
                ( cls,
                  [ G.F { st with G.s = G.DefStmt (ent, G.FuncDef meth) } ] )
          | _ -> None)
      | _ -> None)
  | _ -> None

(* A value that runs no code of the program: a literal, a name, or an
   object with plain keys or an array of them. *)
let rec is_inert (e : G.expr) : bool =
  match e.G.e with
  | G.L _
  | G.N _ ->
      true
  | G.Record (_, fields, _) ->
      List.for_all
        (function
          | G.F
              {
                G.s =
                  G.DefStmt
                    ({ name = G.EN _; _ }, G.FieldDefColon { vinit = Some v; _ });
                _;
              }
          | G.F
              {
                G.s =
                  G.DefStmt ({ name = G.EN _; _ }, G.VarDef { vinit = Some v; _ });
                _;
              } ->
              is_inert v
          | _ -> false)
        fields
  | G.Container (_, (_, es, _)) -> List.for_all is_inert es
  | _ -> false

(* Whether a statement sets a static property of [cls] to an inert value,
   [X.modes = {...}]; a new [prototype] is not one. *)
let sets_static_property (cls : string) (st : G.stmt) : bool =
  match st.G.s with
  | G.ExprStmt
      ( {
          e =
            G.Assign
              ( {
                  e =
                    G.DotAccess
                      ( { e = G.N (G.Id ((obj, _), _)); _ },
                        _,
                        G.FN (G.Id ((prop, _), _)) );
                  _;
                },
                _,
                rhs );
          _;
        },
        _ ) ->
      String.equal obj cls
      && (not (String.equal prop "prototype"))
      && is_inert rhs
  | _ -> false

(* The name of a function declared by a statement. *)
let declared_function (st : G.stmt) : string option =
  match st.G.s with
  | G.DefStmt
      ( { name = G.EN (G.Id ((name, _), _)); _ },
        G.FuncDef { fkind = (G.Function, _); _ } ) ->
      Some name
  | _ -> None

(* Whether a statement assigns an object literal to the prototype of [cls]. *)
let replaces_prototype (cls : string) (st : G.stmt) : bool =
  match st.G.s with
  | G.ExprStmt ({ e = G.Assign (lhs, _, { e = G.Record _; _ }); _ }, _) ->
      Option.equal String.equal (prototype_of lhs) (Some cls)
  | _ -> false

(* The functions the program calls without [new], [X(...)], or that test
   [instanceof X] to allow it. *)
let called_without_new (prog : G.program) : (string, unit) Hashtbl.t =
  let called = Hashtbl.create 8 in
  let visitor =
    object
      inherit [_] G.iter_no_id_info as super

      method! visit_expr () e =
        (match e.G.e with
        | G.Call ({ e = G.N (G.Id ((name, _), _)); _ }, _) ->
            Hashtbl.replace called name ()
        (* [this instanceof X], the guard of a function that a call without
           [new] constructs too *)
        | G.Call
            ( { e = G.IdSpecial (G.Instanceof, _); _ },
              (_, [ _; G.Arg { e = G.N (G.Id ((name, _), _)); _ } ], _) ) ->
            Hashtbl.replace called name ()
        | _ -> ());
        super#visit_expr () e
    end
  in
  visitor#visit_program () prog;
  called

(* The classes to make: the functions with their members. *)
let classes (prog : G.program) : (string, G.field list) Hashtbl.t =
  let stmts = Array.of_list prog in
  let declared = List.filter_map declared_function prog in
  let called = called_without_new prog in
  let classes = Hashtbl.create 8 in
  declared
  |> List.sort_uniq String.compare
  |> List.iter (fun (cls : string) ->
         let decls =
           List.filter (String.equal cls) declared |> List.length
         in
         let decl_index =
           Array.to_list stmts
           |> List.mapi (fun i st -> (i, st))
           |> List.find_map (fun (i, st) ->
                  if Option.equal String.equal (declared_function st) (Some cls)
                  then Some i
                  else None)
         in
         let member_stmts =
           Array.to_list stmts
           |> List.mapi (fun i st -> (i, st))
           |> List.filter_map (fun (i, st) ->
                  match members_of_stmt st with
                  | Some (c, fields) when String.equal c cls -> Some (i, fields)
                  | _ -> None)
         in
         let replacements =
           List.length (List.filter (replaces_prototype cls) prog)
         in
         match (decl_index, member_stmts) with
         | Some first, (_ :: _ as members)
           when Int.equal decls 1 && replacements <= 1
                && not (Hashtbl.mem called cls) ->
             let last = List.fold_left (fun acc (i, _) -> max acc i) first members in
             (* between the function and its last member: its members, an
                inert static property, an export of it, a directive or the
                [const default = X] of [export default function X] *)
             let contiguous =
               List.for_all
                 (fun (i : int) ->
                   List.exists (fun (j, _) -> Int.equal i j) members
                   || sets_static_property cls stmts.(i)
                   ||
                   match stmts.(i).G.s with
                   | G.DirectiveStmt _ -> true
                   | G.DefStmt
                       ( _,
                         G.VarDef
                           { vinit = Some { e = G.N (G.Id ((value, _), _)); _ }; _ }
                       ) ->
                       String.equal value cls
                   | _ -> false)
                 (List.init (last - first) (fun k -> first + 1 + k))
             in
             if contiguous && List.for_all (fun (i, _) -> i > first) members
             then
               Hashtbl.replace classes cls (List.concat_map snd members)
         | _ -> ())
  ;
  classes

(* The programs as written, by the rewritten ones. The parses of the
   interfile analysis run in parallel. *)
module Written = Ephemeron.K1.Make (struct
  type t = G.program

  let equal = ( == )

  (* not of the content: later passes write into the [id_info]s *)
  let hash (prog : t) = Hashtbl.hash (List.length prog)
end)

let written : G.program Written.t = Written.create 16
let written_lock = Mutex.create ()

let as_written (prog : G.program) : G.program =
  Mutex.protect written_lock (fun () ->
      Option.value ~default:prog (Written.find_opt written prog))

let classes_of_prototypes (lang : Lang.t) (prog : G.program) : G.program =
  match lang with
  | Lang.Js
  | Lang.Ts ->
      let members = classes prog in
      if Int.equal (Hashtbl.length members) 0 then prog
      else
        let consumed (st : G.stmt) : bool =
          match members_of_stmt st with
          | Some (cls, _) -> Hashtbl.mem members cls
          | None -> false
        in
        let rewritten =
          prog
          |> List.filter (fun (st : G.stmt) -> not (consumed st))
          |> List.map (fun (st : G.stmt) ->
                 match st.G.s with
                 | G.DefStmt
                     ( ({ name = G.EN (G.Id ((name, tok), _)); _ } as ent),
                       G.FuncDef fdef ) -> (
                     match Hashtbl.find_opt members name with
                     | Some fields ->
                         let ctor =
                           G.F
                             {
                               st with
                               G.s =
                                 G.DefStmt
                                   ( G.basic_entity ("constructor", tok),
                                     G.FuncDef (to_method fdef) );
                             }
                         in
                         let cdef =
                           {
                             G.ckind = (G.Class, tok);
                             cextends = [];
                             cimplements = [];
                             cmixins = [];
                             cparams = Tok.unsafe_fake_bracket [];
                             cbody = Tok.unsafe_fake_bracket (ctor :: fields);
                           }
                         in
                         { st with G.s = G.DefStmt (ent, G.ClassDef cdef) }
                     | None -> st)
                 | _ -> st)
        in
        Mutex.protect written_lock (fun () ->
            Written.replace written rewritten prog);
        rewritten
  | _ -> prog
