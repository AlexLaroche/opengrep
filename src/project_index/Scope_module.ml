module G = AST_generic
open Types

type export_target =
  | Exports_definition of definition
  | Exports_module of Names.Module_qn.t
  | Exports_object of Func_info.t list Common.SMap.t

(* Per module, the target of each export by its name ([names]), and the
   module value, the target that module.exports holds ([values]): the
   value that require gives. *)
type exports = {
  names : export_target Common.SMap.t Common.SMap.t;
  values : export_target Common.SMap.t;
  (* The modules that are ES modules: ES module source, or CommonJS that
     sets __esModule, as Babel and TypeScript output of ES modules does. *)
  es_modules : unit Common.SMap.t;
}

let empty_exports : exports =
  { names = Common.SMap.empty; values = Common.SMap.empty;
    es_modules = Common.SMap.empty }

type export_row =
  | Export_name of { exported : string; local : string }
  | Export_from of { exported : string; target : Names.Module_qn.t }
  | Export_module of { exported : string; target : Names.Module_qn.t }
  | Export_star of Names.Module_qn.t
  | Export_functions of { exported : string; funcs : Func_info.t list }
  | Export_unbound of string
  | Value_name of string
  | Value_functions of Func_info.t list
  (* The exported object holds a true __esModule marker, or the module is
     ES module source. *)
  | Es_module_marker

type file_rows = {
  fr_file : file_info;
  fr_rows : (string * export_row) list;
  fr_assigns_exports : bool;
  fr_es_module : bool;
  fr_objects : (string * string * Func_info.t list Common.SMap.t) list;
}

let cjs_exports_object (e : G.expr) : bool =
  match e.G.e with
  | G.DotAccess ({ G.e = G.N (G.Id (("module", _), _)); _ }, _,
                 G.FN (G.Id (("exports", _), _))) -> true
  | _ -> false

let is_exports_variable (e : G.expr) : bool =
  match e.G.e with
  | G.N (G.Id (("exports", _), _)) -> true
  | _ -> false

(* The receiver and the property of [o.f], or of [o["f"]], which reads the
   same property. *)
let property_access (e : G.expr) : (G.expr * string) option =
  match e.G.e with
  | G.DotAccess (receiver, _, G.FN (G.Id ((name, _), _))) ->
    Some (receiver, name)
  | G.ArrayAccess
      (receiver, (_, { G.e = G.L (G.String (_, (name, _), _)); _ }, _)) ->
    Some (receiver, name)
  | _ -> None

let cjs_exported_name (e : G.expr) : string option =
  match property_access e with
  | Some ((receiver : G.expr), (name : string))
    when cjs_exports_object receiver || is_exports_variable receiver ->
    Some name
  | Some _
  | None -> None

(* exports.f or exports["f"], written on the exports variable rather than
   module.exports *)
let exports_variable_property (e : G.expr) : bool =
  match property_access e with
  | Some ((receiver : G.expr), _) -> is_exports_variable receiver
  | None -> false

let bare_name_of (e : G.expr) : string option =
  match e.G.e with
  | G.N (G.Id ((name, _), _)) -> Some name
  | _ -> None

let defined_at ~(own_funcs : Func_info.t list) (identity : IL.name)
    : Func_info.t list =
  List.filter
    (fun (func : Func_info.t) ->
      match Func_info.bare_name func.Func_info.fn_id with
      | Some (bound : IL.name) -> Function_id.equal_il_name bound identity
      | None -> false)
    own_funcs

let funcs_of_function_expression ~(own_funcs : Func_info.t list) (rhs : G.expr)
    : Func_info.t list =
  match rhs.G.e with
  | G.Lambda (fdef : G.function_definition) ->
    defined_at ~own_funcs (Visit_function_defs.synth_lambda_il_name fdef)
  | _ -> []

(* The rows of [lhs = rhs]: [module.exports = X] gives the module value,
   or for an object literal X the export names of its fields, and an
   assignment to exports.f determines that export, as the last
   assignment to it does in JavaScript, even when its value gives no
   binding: [Export_unbound] keeps an earlier assignment of the same file
   from binding it.  Once module.exports is assigned
   ([exports_detached]), the exports variable holds an object that is no
   longer exported, so exports.f gives no row. *)
let cjs_rows ~(own_funcs : Func_info.t list) ~(exports_detached : bool)
    (lhs : G.expr) (rhs : G.expr) : export_row list =
  if exports_detached && exports_variable_property lhs then []
  else
  let functions = funcs_of_function_expression ~own_funcs rhs in
  match (cjs_exports_object lhs, cjs_exported_name lhs, bare_name_of rhs) with
  | true, _, Some (local : string) -> [ Value_name local ]
  | true, _, None -> (
    match functions with
    | _ :: _ -> [ Value_functions functions ]
    | [] ->
      List.map
        (fun (((key : string), _), (local : string)) ->
          Export_name { exported = key; local })
        (Imports.record_field_names rhs))
  | false, Some (exported : string), Some (local : string) ->
    [ Export_name { exported; local } ]
  | false, Some (exported : string), None -> (
    match functions with
    | _ :: _ -> [ Export_functions { exported; funcs = functions } ]
    | [] -> [ Export_unbound exported ])
  | false, None, _ -> []

(* The value assigned by [stmt] when its target satisfies [target]. *)
let assigned_value ~(target : G.expr -> bool) (stmt : G.stmt) : G.expr option =
  match stmt.G.s with
  | G.ExprStmt ({ G.e = G.Assign (lhs, _, rhs); _ }, _) when target lhs ->
    Some rhs
  | _ -> None

(* Whether the exports variable is still the exported object after [stmt]:
   [module.exports = X] detaches it unless X is that variable or also
   assigns it ([module.exports = exports = X]), [exports = module.exports]
   attaches it again, and any other assignment to it detaches it. *)
let exports_detached_after ~(exports_detached : bool) (stmt : G.stmt) : bool =
  let assigns (target : G.expr -> bool) (e : G.expr) : bool =
    match e.G.e with
    | G.Assign (lhs, _, _) -> target lhs
    | _ -> false
  in
  match
    ( assigned_value ~target:cjs_exports_object stmt,
      assigned_value ~target:is_exports_variable stmt )
  with
  | Some (value : G.expr), _ ->
    not (is_exports_variable value || assigns is_exports_variable value)
  | None, Some (value : G.expr) ->
    not (cjs_exports_object value || assigns cjs_exports_object value)
  | None, None -> exports_detached

(* [stmt] as its assignment to module.exports: [exports = module.exports
   = X] and [module.exports = exports = X] assign X to module.exports, as
   [module.exports = X] does.  [exports_detached_after] reads the statement
   itself, which also assigns the exports variable. *)
let module_exports_assignment (stmt : G.stmt) : G.stmt =
  match stmt.G.s with
  | G.ExprStmt
      ( ({ G.e =
             G.Assign
               ( (outer : G.expr), (tok : Tok.t),
                 ({ G.e = G.Assign ((inner : G.expr), _, (value : G.expr));
                    _ } as inner_assign) );
           _ } as assign),
        (sc : Tok.t) ) ->
    if is_exports_variable outer && cjs_exports_object inner then
      { stmt with G.s = G.ExprStmt (inner_assign, sc) }
    else if cjs_exports_object outer && is_exports_variable inner then
      { stmt with
        G.s =
          G.ExprStmt ({ assign with G.e = G.Assign (outer, tok, value) }, sc) }
    else stmt
  | _ -> stmt

(* [e] is the literal true *)
let is_true (e : G.expr) : bool =
  match e.G.e with
  | G.L (G.Bool (true, _)) -> true
  | _ -> false

(* [stmt] sets the __esModule marker of Babel and TypeScript output on the
   exported object, [Object.defineProperty(exports, "__esModule",
   { value: true })] or [exports.__esModule = true]; once the exports
   variable is detached, [exports.__esModule = true] sets the property on
   another object. *)
let sets_es_module_marker ~(exports_detached : bool) (stmt : G.stmt) : bool =
  let is_exported_object (e : G.expr) : bool =
    cjs_exports_object e || (is_exports_variable e && not exports_detached)
  in
  match stmt.G.s with
  | G.ExprStmt
      ( { G.e =
            G.Call
              ( { G.e =
                    G.DotAccess
                      ( { G.e = G.N (G.Id (("Object", _), _)); _ }, _,
                        G.FN (G.Id (("defineProperty", _), _)) );
                  _ },
                ( _,
                  [ G.Arg (target : G.expr);
                    G.Arg { G.e = G.L (G.String (_, ("__esModule", _), _)); _ };
                    G.Arg { G.e = G.Record (_, fields, _); _ } ],
                  _ ) );
          _ },
        _ ) ->
    is_exported_object target
    && List.exists
         (fun (field : G.field) ->
           match field with
           | G.F
               { G.s =
                   G.DefStmt
                     ( { G.name = G.EN (G.Id (("value", _), _)); _ },
                       G.FieldDefColon { G.vinit = Some (value : G.expr); _ } );
                 _ } -> is_true value
           | G.F _ -> false)
         fields
  | G.ExprStmt
      ({ G.e = G.Assign ((lhs : G.expr), _, (value : G.expr)); _ }, _) -> (
    match property_access lhs with
    | Some ((receiver : G.expr), "__esModule") ->
      is_exported_object receiver && is_true value
    | Some _
    | None -> false)
  | _ -> false

(* [stmt] is an ES export; outside a namespace, it makes its file ES
   module source. *)
let is_es_export (stmt : G.stmt) : bool =
  match stmt.G.s with
  | G.DirectiveStmt { G.d = G.OtherDirective (("Export", _), _); _ } -> true
  | _ -> false

let rows_of_stmt ~(own_funcs : Func_info.t list) ~(exports_detached : bool)
    (stmt : G.stmt) : export_row list =
  match stmt.G.s with
  | G.DirectiveStmt { G.d = G.OtherDirective (("Export", _), [ G.I (name, _) ]);
                      _ } ->
    [ Export_name { exported = name; local = name } ]
  | G.DirectiveStmt
      { G.d = G.OtherDirective (("ExportAssignment", _), [ G.I (name, _) ]);
        _ } ->
    [ Value_name name ]
  | G.ExprStmt ({ G.e = G.Assign (lhs, _, rhs); _ }, _) ->
    cjs_rows ~own_funcs ~exports_detached lhs rhs
  | _ -> []

let namespace_scope_key (module_path : Names.Module_qn.t) (namespace_scopes : string list list)
    : string =
  Names.Module_qn.to_string
    (Names.Module_qn.of_parts
       ((if Names.Module_qn.is_empty module_path then []
         else Names.Module_qn.parts module_path)
        @ List.concat (List.rev namespace_scopes)))

let object_members ~(own_funcs : Func_info.t list) (init : G.expr)
    : Func_info.t list Common.SMap.t option =
  match init.G.e with
  | G.Record (_, fields, _) ->
    let members =
      List.fold_left
        (fun (members : Func_info.t list Common.SMap.t) (field : G.field) ->
          match field with
          | G.F { G.s = G.DefStmt ((ent : G.entity),
                                   G.FuncDef (fdef : G.function_definition));
                  _ } -> (
            match
              (ent.G.name, Visit_function_defs.func_il_for_entity ent fdef)
            with
            | G.EN (gname : G.name), Some (identity : IL.name) -> (
              match
                (Ty_bare_name.bare_name_of_name gname, defined_at ~own_funcs identity)
              with
              | Some (name : string), ((_ :: _) as funcs) ->
                Common.SMap.add name funcs members
              | Some _, []
              | None, _ -> members)
            | G.EN _, None
            | G.EDynamic _, _
            | G.EPattern _, _
            | G.OtherEntity _, _ -> members)
          | _ -> members)
        Common.SMap.empty fields
    in
    if Common.SMap.is_empty members then None else Some members
  | _ -> None

let objects_of_stmt ~(own_funcs : Func_info.t list) (stmt : G.stmt)
    : (string * Func_info.t list Common.SMap.t) list =
  match stmt.G.s with
  | G.DefStmt ((ent : G.entity), G.VarDef { G.vinit = Some init; _ }) -> (
    match
      (Index_lang_rules.entity_simple_name ent, object_members ~own_funcs init)
    with
    | Some (name : string), Some (members : Func_info.t list Common.SMap.t) ->
      [ (name, members) ]
    | Some _, None
    | None, _ -> [])
  | _ -> []

let exported_of_row (row : export_row) : string option =
  match row with
  | Export_name { exported; _ }
  | Export_from { exported; _ }
  | Export_module { exported; _ }
  | Export_functions { exported; _ }
  | Export_unbound (exported : string) -> Some exported
  | Export_star _
  | Value_name _
  | Value_functions _
  | Es_module_marker -> None

(* [rows] holds the last statement first: keep, for each export, the row of
   its last assignment. *)
let last_assignments (rows : (string * export_row) list)
    : (string * export_row) list =
  let _, kept =
    List.fold_left
      (fun ((seen : unit Common.SMap.t Common.SMap.t),
            (kept : (string * export_row) list))
           (((key : string), (row : export_row)) as keyed) ->
        match exported_of_row row with
        | None -> (seen, keyed :: kept)
        | Some (exported : string) when Nested_smap.mem key exported seen ->
          (seen, kept)
        | Some (exported : string) ->
          (Nested_smap.add key exported () seen, keyed :: kept))
      (Common.SMap.empty, []) rows
  in
  List.rev kept

(* The module value rows of [module.exports = exports.f], given [rows], the
   rows of the earlier statements, last statement first: the value of the
   property f, which the right side reads before the assignment replaces
   the exported object. *)
let value_rows_of_property ~(key : string)
    (rows : (string * export_row) list) (name : string) : export_row list =
  match
    List.find_opt
      (fun ((row_key : string), (row : export_row)) ->
        String.equal row_key key
        && Option.equal String.equal (exported_of_row row) (Some name))
      rows
  with
  | Some (_, Export_name { local; _ }) -> [ Value_name local ]
  | Some (_, Export_functions { funcs; _ }) -> [ Value_functions funcs ]
  | Some
      ( _,
        ( Export_from _ | Export_module _ | Export_unbound _ | Export_star _
        | Value_name _ | Value_functions _ | Es_module_marker ) )
  | None -> []

let rows_of_file ~(file_funcs_index : (string, Func_info.t list) Hashtbl.t)
    (fi : file_info) : file_rows =
  let module_key = Names.Module_qn.to_string fi.fi_module_path in
  let own_funcs =
    Option.value
      (Hashtbl.find_opt file_funcs_index (Fpath.to_string fi.fi_file))
      ~default:[]
  in
  (* [rows] holds the last statement first.  An assignment to module.exports
     replaces the exported object, so it drops the rows that earlier
     statements gave for properties of the old one, unless its value is that
     object (module.exports = exports). *)
  let rec walk (namespace_scopes : string list list) ~(exports_detached : bool)
      ((rows : (string * export_row) list), (assigns_exports : bool),
       (objects : (string * string * Func_info.t list Common.SMap.t) list))
      (stmts : G.stmt list) :
      (string * export_row) list * bool
      * (string * string * Func_info.t list Common.SMap.t) list =
    match stmts with
    | [] -> (rows, assigns_exports, objects)
    | (stmt : G.stmt) :: rest -> (
      match stmt.G.s with
      | G.DirectiveStmt { G.d = G.Package (_, parts); _ } ->
        walk (List.map fst parts :: namespace_scopes) ~exports_detached
          (rows, assigns_exports, objects) rest
      | G.DirectiveStmt { G.d = G.PackageEnd _; _ } ->
        walk
          (match namespace_scopes with _ :: outer -> outer | [] -> [])
          ~exports_detached (rows, assigns_exports, objects) rest
      | _ ->
        let key = namespace_scope_key fi.fi_module_path namespace_scopes in
        let assignment = module_exports_assignment stmt in
        let module_value =
          assigned_value ~target:cjs_exports_object assignment
        in
        (* Once the exports variable is detached, [exports.f] reads an
           object other than the one the rows describe, so
           [module.exports = exports.f] gives no row. *)
        (* An export inside a namespace is no export of the module. *)
        let marker =
          if
            sets_es_module_marker ~exports_detached assignment
            || (List.is_empty namespace_scopes && is_es_export stmt)
          then [ Es_module_marker ]
          else []
        in
        let own_rows =
          marker
          @
          match module_value with
          | Some (value : G.expr)
            when exports_detached && exports_variable_property value -> []
          | Some _
          | None -> (
            match Option.bind module_value cjs_exported_name with
            | Some (name : string) -> value_rows_of_property ~key rows name
            | None -> rows_of_stmt ~own_funcs ~exports_detached assignment)
        in
        let earlier_rows =
          match module_value with
          | Some (value : G.expr)
            when not (is_exports_variable value && not exports_detached) ->
            List.filter
              (fun ((row_key : string), (_ : export_row)) ->
                not (String.equal row_key key))
              rows
          | Some _
          | None -> rows
        in
        walk namespace_scopes
          ~exports_detached:(exports_detached_after ~exports_detached stmt)
          ( List.map (fun (row : export_row) -> (key, row)) own_rows
            @ earlier_rows,
            assigns_exports
            || Option.is_some
                 (assigned_value
                    ~target:(fun (lhs : G.expr) ->
                      cjs_exports_object lhs
                      || Option.is_some (cjs_exported_name lhs))
                    assignment)
            || not (List.is_empty own_rows),
            List.map
              (fun ((name : string),
                    (members : Func_info.t list Common.SMap.t)) ->
                (key, name, members))
              (objects_of_stmt ~own_funcs stmt)
            @ objects )
          rest)
  in
  let from_imports =
    List.filter_map
      (fun (imp : import) ->
        match imp.im_role with
        | Role_binds -> None
        | Role_reexports
        | Role_binds_and_reexports -> (
          match (Imports.binding_of imp, imp.im_binds) with
          | Imports.Wildcard_from (target : Names.Module_qn.t), _ ->
            Some (module_key, Export_star target)
          | Imports.Named_binding { local; target }, Binds_module ->
            Some (module_key, Export_module { exported = local; target })
          | Imports.Named_binding { local; target }, Binds_any ->
            Some (module_key, Export_from { exported = local; target })
          | Imports.Named_binding _, (Binds_function | Binds_constant
                                     | Binds_type
                                     | Binds_module_with_default) -> None))
      fi.fi_imports
  in
  let rows, assigns_exports, objects =
    walk [] ~exports_detached:false ([], false, []) fi.fi_ast
  in
  let es_module =
    List.exists
      (fun ((_ : string), (row : export_row)) ->
        match row with
        | Es_module_marker -> true
        | Export_name _ | Export_from _ | Export_module _ | Export_functions _
        | Export_unbound _ | Export_star _ | Value_name _ | Value_functions _ ->
          false)
      rows
    || List.exists
         (fun (imp : import) ->
           match imp.im_role with
           | Role_reexports -> true
           | Role_binds
           | Role_binds_and_reexports -> false)
         fi.fi_imports
  in
  { fr_file = fi; fr_rows = from_imports @ last_assignments rows;
    fr_assigns_exports = assigns_exports;
    fr_es_module = es_module;
    fr_objects = objects }

let bound_in (exports : exports) (module_qn : Names.Module_qn.t)
    (name : string) : export_target option =
  Option.bind
    (Common.SMap.find_opt (Names.Module_qn.to_string module_qn) exports.names)
    (Common.SMap.find_opt name)

let module_value_of (exports : exports) (module_qn : Names.Module_qn.t)
    : export_target option =
  Common.SMap.find_opt (Names.Module_qn.to_string module_qn) exports.values

(* The target of the import of [name] from a module: its export [name], or
   for [default], when the module exports no such name, the module value.
   That is the interop of Babel and TypeScript output, whose default import
   reads the default property of a module that sets __esModule and the
   module value of any other; Node gives the module value of a CommonJS
   module in every case. *)
let export_of_target (exports : exports) (target : Names.Module_qn.t)
    : export_target option =
  Option.bind (Names.Module_qn.split_last target)
    (fun ((module_qn : Names.Module_qn.t), (name : string)) ->
      match bound_in exports module_qn name with
      | Some _ as found -> found
      | None when String.equal name "default" ->
        module_value_of exports module_qn
      | None -> None)

let import_target_of (fi : file_info) (name : string) : import option =
  List.find_opt
    (fun (imp : import) ->
      String.equal imp.im_local name
      && (match imp.im_role with
          | Role_binds
          | Role_binds_and_reexports -> true
          | Role_reexports -> false))
    fi.fi_imports

let module_level_name ~(definitions_by_qn : definition Common.SMap.t)
    ~(value_alias_index : (string * string, G.expr) Hashtbl.t)
    ~(objects : Func_info.t list Common.SMap.t Common.SMap.t Common.SMap.t)
    ~(exports : exports) ~(module_qn : Names.Module_qn.t) (fi : file_info)
    (name : string) : export_target option =
  let module_key = Names.Module_qn.to_string fi.fi_module_path in
  let rec resolve (seen : string list) (name : string) : export_target option =
    if List.exists (String.equal name) seen then None
    else
      let within = Names.Module_qn.concat module_qn name in
      let own =
        Common.SMap.find_opt (Names.Module_qn.to_string within)
          definitions_by_qn
      in
      match own with
      | Some (found : definition) -> Some (Exports_definition found)
      | None when List.exists (Names.Module_qn.equal within)
                    fi.fi_namespace_scopes -> Some (Exports_module within)
      | None -> (
        match
          Option.bind
            (Common.SMap.find_opt (Names.Module_qn.to_string module_qn) objects)
            (Common.SMap.find_opt name)
        with
        | Some (members : Func_info.t list Common.SMap.t) ->
          Some (Exports_object members)
        | None -> (
        match import_target_of fi name with
        | Some (imp : import) -> (
          match imp.im_binds with
          | Binds_module -> Some (Exports_module imp.im_target)
          (* The helper's value is the module or an object around it. *)
          | Binds_module_with_default
          | Binds_type -> None
          | Binds_any
          | Binds_function
          | Binds_constant -> export_of_target exports imp.im_target)
        | None -> (
          match
            Option.bind (Hashtbl.find_opt value_alias_index (module_key, name))
              bare_name_of
          with
          | Some (alias : string) -> resolve (name :: seen) alias
          | None -> None)))
  in
  resolve [] name

let add_export (module_key : string) (name : string)
    (target : export_target) (exports : exports) : exports =
  { exports with names = Nested_smap.add module_key name target exports.names }

let one_pass ~(definitions_by_qn : definition Common.SMap.t)
    ~(value_alias_index : (string * string, G.expr) Hashtbl.t)
    ~(objects : Func_info.t list Common.SMap.t Common.SMap.t Common.SMap.t)
    (rows : file_rows list) (exports : exports) : exports * int =
  List.fold_left
    (fun ((exports : exports), (added : int)) (file : file_rows) ->
      List.fold_left
        (fun ((exports : exports), (added : int))
             ((module_key : string), (row : export_row)) ->
          (* The first binding of an export name or of the module value is
             kept: rows come last assignment first. *)
          let bind_if_absent ~(bound : bool) (add : export_target -> exports)
              (target : export_target option) : exports * int =
            match target with
            | Some (target : export_target) when not bound ->
              (add target, added + 1)
            | Some _
            | None -> (exports, added)
          in
          let bind (name : string) : export_target option -> exports * int =
            bind_if_absent
              ~bound:(Nested_smap.mem module_key name exports.names)
              (fun (target : export_target) ->
                add_export module_key name target exports)
          in
          let bind_value : export_target option -> exports * int =
            bind_if_absent ~bound:(Common.SMap.mem module_key exports.values)
              (fun (target : export_target) ->
                { exports with
                  values = Common.SMap.add module_key target exports.values })
          in
          match row with
          | Export_name { exported; local } ->
            bind exported
              (module_level_name ~definitions_by_qn ~value_alias_index ~objects
                 ~exports ~module_qn:(Names.Module_qn.of_string module_key)
                 file.fr_file local)
          | Export_from { exported; target } ->
            bind exported (export_of_target exports target)
          | Export_module { exported; target } ->
            bind exported (Some (Exports_module target))
          | Export_functions { exported; funcs } ->
            bind exported (Some (Exports_definition (Function_definitions funcs)))
          | Export_unbound _
          | Es_module_marker -> (exports, added)
          | Value_name (local : string) ->
            bind_value
              (module_level_name ~definitions_by_qn ~value_alias_index ~objects
                 ~exports ~module_qn:(Names.Module_qn.of_string module_key)
                 file.fr_file local)
          | Value_functions (funcs : Func_info.t list) ->
            bind_value (Some (Exports_definition (Function_definitions funcs)))
          | Export_star (target : Names.Module_qn.t) ->
            Common.SMap.fold
              (fun (name : string) (bound : export_target)
                   ((exports : exports), (added : int)) ->
                if String.equal name "default" then (exports, added)
                else if Nested_smap.mem module_key name exports.names then
                  (exports, added)
                else (add_export module_key name bound exports, added + 1))
              (Option.value
                 (Common.SMap.find_opt (Names.Module_qn.to_string target)
                    exports.names)
                 ~default:Common.SMap.empty)
              (exports, added))
        (exports, added) file.fr_rows)
    (exports, 0) rows

let build_exports ~(definitions_by_qn : definition Common.SMap.t)
    ~(value_alias_index : (string * string, G.expr) Hashtbl.t)
    ~(objects : Func_info.t list Common.SMap.t Common.SMap.t Common.SMap.t)
    (rows : file_rows list) : exports =
  let rec fixpoint (exports : exports) : exports =
    match
      one_pass ~definitions_by_qn ~value_alias_index ~objects rows exports
    with
    | exports, 0 -> exports
    | exports, _ -> fixpoint exports
  in
  let es_modules =
    List.fold_left
      (fun (es_modules : unit Common.SMap.t) (file : file_rows) ->
        if file.fr_es_module then
          Common.SMap.add
            (Names.Module_qn.to_string file.fr_file.fi_module_path) ()
            es_modules
        else es_modules)
      Common.SMap.empty rows
  in
  fixpoint { empty_exports with es_modules }

let is_script (rows : file_rows) : bool =
  match rows.fr_file.fi_imports with
  | [] -> not rows.fr_assigns_exports
  | _ :: _ -> false

let objects_by_module (rows : file_rows list)
    : Func_info.t list Common.SMap.t Common.SMap.t Common.SMap.t =
  List.fold_left
    (fun (by_module :
            Func_info.t list Common.SMap.t Common.SMap.t Common.SMap.t)
         (file : file_rows) ->
      List.fold_left
        (fun (by_module :
                Func_info.t list Common.SMap.t Common.SMap.t Common.SMap.t)
             (((module_key : string), (name : string),
               (members : Func_info.t list Common.SMap.t))) ->
          Nested_smap.add module_key name members by_module)
        by_module file.fr_objects)
    Common.SMap.empty rows

let entries_of_positioned (bindings : Scope_binding.positioned_binding list)
    (entries : Func_lookup.scope_entry list Common.SMap.t)
    : Func_lookup.scope_entry list Common.SMap.t =
  List.fold_left
    (fun (entries : Func_lookup.scope_entry list Common.SMap.t)
         (binding : Scope_binding.positioned_binding) ->
      let bound =
        List.map
          (fun (kind : Func_lookup.scope_kind) ->
            { Func_lookup.kind;
              parent_path = binding.Scope_binding.pb_parent_path })
          binding.Scope_binding.pb_kinds
      in
      Common.SMap.update binding.Scope_binding.pb_name
        (function
          | None -> Some bound
          | Some (already : Func_lookup.scope_entry list) ->
            Some (bound @ already))
        entries)
    entries bindings

let exported_names (exports : exports) : unit Common.SMap.t Common.SMap.t =
  Common.SMap.map (Common.SMap.map (fun _ -> ())) exports.names

type project_scope = {
  pj_exports : exports;
  pj_scripts : Func_lookup.scope_entry list Common.SMap.t;
  pj_script_files : unit Common.SMap.t;
  pj_class_aliases : (Names.Class_qn.t * string * Func_info.t list) list;
  pj_objects : Func_info.t list Common.SMap.t Common.SMap.t Common.SMap.t;
}

let no_project_scope : project_scope =
  { pj_exports = empty_exports;
    pj_scripts = Common.SMap.empty;
    pj_script_files = Common.SMap.empty;
    pj_class_aliases = [];
    pj_objects = Common.SMap.empty }

let class_aliases_of (scope : project_scope)
    : (Names.Class_qn.t * string * Func_info.t list) list =
  scope.pj_class_aliases

let exports_of (scope : project_scope) : exports = scope.pj_exports

let own_bindings ~(classes_by_file : class_info list Common.SMap.t)
    ~(class_parent_paths :
        (Function_id.t * IL.name option list) list Common.SMap.t)
    ~(file_funcs_index : (string, Func_info.t list) Hashtbl.t)
    (fi : file_info) : Scope_binding.positioned_binding list =
  let fi_file_str = Fpath.to_string fi.fi_file in
  let namespace_scope_keys =
    List.fold_left
      (fun (keys : unit Common.SMap.t) (namespace_scope : Names.Module_qn.t) ->
        Common.SMap.add (Names.Module_qn.to_string namespace_scope) () keys)
      Common.SMap.empty fi.fi_namespace_scopes
  in
  Scope_binding.own_definitions_of_file ~file_funcs_index ~fi_file_str
  @ Scope_binding.own_alias_bindings ~file_funcs_index ~fi_file_str
  @ Scope_binding.own_class_bindings ~companion:Scope_binding.no_companion
      ~class_parent_paths
      ~binds_at_file_scope:(fun (owner : Names.Class_qn.t) ->
        Common.SMap.mem (Names.Class_qn.to_string owner) namespace_scope_keys)
      ~scope_of_owner:(fun _ -> None)
      (Option.value (Common.SMap.find_opt fi_file_str classes_by_file)
         ~default:[])

let field_alias_target (field : G.field) : (string * string) option =
  match field with
  | G.F { G.s = G.DefStmt ((ent : G.entity),
                           (G.FieldDefColon vd | G.VarDef vd)); _ } -> (
    match (Index_lang_rules.entity_simple_name ent, vd.G.vinit) with
    | Some (alias : string), Some (init : G.expr) ->
      Option.map (fun (target : string) -> (alias, target)) (bare_name_of init)
    | Some _, None
    | None, _ -> None)
  | _ -> None

let class_field_aliases ~(definitions_by_qn : definition Common.SMap.t)
    ~(value_alias_index : (string * string, G.expr) Hashtbl.t)
    ~(objects : Func_info.t list Common.SMap.t Common.SMap.t Common.SMap.t)
    ~(exports : exports)
    ~(classes_by_file : class_info list Common.SMap.t) (fi : file_info)
    : (Names.Class_qn.t * string * Func_info.t list) list =
  let own_classes =
    Option.value
      (Common.SMap.find_opt (Fpath.to_string fi.fi_file) classes_by_file)
      ~default:[]
  in
  List.concat_map
    (fun (obs : Walker.Observation.t) ->
      match obs with
      | Walker.Observation.Class_def { ent; cdef } -> (
        match ent.G.name with
        | G.EN (gname : G.name) -> (
          let class_id = Function_id.of_il_name (AST_to_IL.var_of_name gname) in
          match
            List.find_opt
              (fun (ci : class_info) -> Function_id.equal ci.ci_id class_id)
              own_classes
          with
          | None -> []
          | Some (ci : class_info) ->
            let _, fields, _ = cdef.G.cbody in
            List.filter_map
              (fun (field : G.field) ->
                match field_alias_target field with
                | None -> None
                | Some ((alias : string), (target : string)) -> (
                  match
                    module_level_name ~definitions_by_qn ~value_alias_index
                      ~objects ~exports ~module_qn:fi.fi_module_path fi target
                  with
                  | Some (Exports_definition
                            (Function_definitions (funcs : Func_info.t list))) ->
                    Some (ci.ci_qn, alias, funcs)
                  | Some (Exports_definition (Class_definition _))
                  | Some (Exports_object _)
                  | Some (Exports_module _)
                  | None -> None))
              fields)
        | G.EDynamic _
        | G.EPattern _
        | G.OtherEntity _ -> [])
      | _ -> [])
    fi.fi_observations

(* Per module, the definition that each export binds, by export name,
   after re-exports and [export *] are resolved: [exports.go = run] and
   [export { run as go }] bind run to go, and [exports.default = run] binds
   run to default.  The module value is not an export name, so it is not
   listed. *)
let definition_exports (exports : exports)
    : definition Common.SMap.t Common.SMap.t =
  Common.SMap.map
    (fun (bound : export_target Common.SMap.t) ->
      Common.SMap.filter_map
        (fun (_ : string) (target : export_target) ->
          match target with
          | Exports_definition (definition : definition) -> Some definition
          | Exports_module _
          | Exports_object _ -> None)
        bound)
    exports.names

let definition_exports_of (scope : project_scope)
    : definition Common.SMap.t Common.SMap.t =
  definition_exports scope.pj_exports

let build_project_scope ~(definitions_by_qn : definition Common.SMap.t)
    ~(value_alias_index : (string * string, G.expr) Hashtbl.t)
    ~(classes_by_file : class_info list Common.SMap.t)
    ~(class_parent_paths :
        (Function_id.t * IL.name option list) list Common.SMap.t)
    ~(file_funcs_index : (string, Func_info.t list) Hashtbl.t)
    ~(file_infos : file_info list) : project_scope =
  let rows = List.map (rows_of_file ~file_funcs_index) file_infos in
  let objects = objects_by_module rows in
  let scripts, script_files =
    List.fold_left
      (fun ((scripts : Func_lookup.scope_entry list Common.SMap.t),
            (script_files : unit Common.SMap.t)) (file : file_rows) ->
        if not (is_script file) then (scripts, script_files)
        else
          ( entries_of_positioned
              (own_bindings ~classes_by_file ~class_parent_paths
                 ~file_funcs_index file.fr_file)
              scripts,
            Common.SMap.add (Fpath.to_string file.fr_file.fi_file) ()
              script_files ))
      (Common.SMap.empty, Common.SMap.empty) rows
  in
  let exports =
    build_exports ~definitions_by_qn ~value_alias_index ~objects rows
  in
  { pj_exports = exports;
    pj_objects = objects;
    pj_scripts = scripts;
    pj_script_files = script_files;
    pj_class_aliases =
      List.concat_map
        (class_field_aliases ~definitions_by_qn ~value_alias_index ~objects
           ~exports ~classes_by_file)
        file_infos }

type file_bindings = {
  fb_scope : Func_lookup.scope_entry list Common.SMap.t;
  fb_class_files : (Names.Class_name.t * Fpath.t) list;
  fb_module_aliases : (string, Names.Module_qn.t) Hashtbl.t;
  fb_own_modules : Names.Module_qn.t list;
}

let object_binding_of ~(pos : Pos.t option)
    ~(parent_path : IL.name option list) (name : string)
    (members : Func_info.t list Common.SMap.t)
    : Scope_binding.positioned_binding =
  { Scope_binding.pb_pos = pos; pb_name = name; pb_parent_path = parent_path;
    pb_kinds = [ Func_lookup.Scope_object members ] }

let binding_of_export ~(pos : Pos.t option) (local : string)
    (target : export_target)
    : Scope_binding.positioned_binding list
      * (Names.Class_name.t * Fpath.t) list
      * (string * Names.Module_qn.t) list =
  match target with
  | Exports_module (module_qn : Names.Module_qn.t) ->
    ([], [], [ (local, module_qn) ])
  | Exports_object (members : Func_info.t list Common.SMap.t) ->
    ([ object_binding_of ~pos ~parent_path:[] local members ], [], [])
  | Exports_definition (Function_definitions (funcs : Func_info.t list)) ->
    (Scope_binding.function_binding_of ~pos ~parent_path:[] local funcs, [], [])
  | Exports_definition (Class_definition { class_file; class_qn; _ }) ->
    ( [ Scope_binding.class_binding_of ~pos ~parent_path:[] local class_qn ],
      [ (Names.Class_name.of_string (Names.Class_qn.bare_name class_qn),
         class_file) ],
      [] )

let alias_rows (fi : file_info) : (string * string * Pos.t option) list =
  List.filter_map
    (fun (stmt : G.stmt) ->
      match stmt.G.s with
      | G.DefStmt ((ent : G.entity), G.VarDef { G.vinit = Some init; _ }) -> (
        match
          (ent.G.name, bare_name_of init)
        with
        | G.EN (G.Id ((name, tok), _)), Some (target : string) ->
          Some (name, target, Scope_binding.position_of_tok tok)
        | _ -> None)
      | G.ExprStmt ({ G.e = G.Assign ({ G.e = G.N (G.Id ((name, tok), _)); _ },
                                      _, init); _ }, _) ->
        Option.map
          (fun (target : string) ->
            (name, target, Scope_binding.position_of_tok tok))
          (bare_name_of init)
      | _ -> None)
    fi.fi_ast

let build ~(scope : project_scope)
    ~(classes_by_file : class_info list Common.SMap.t)
    ~(class_parent_paths :
        (Function_id.t * IL.name option list) list Common.SMap.t)
    ~(file_funcs_index : (string, Func_info.t list) Hashtbl.t)
    (fi : file_info) : file_bindings =
  let exports = scope.pj_exports in
  let own_modules =
    List.sort_uniq Names.Module_qn.compare fi.fi_namespace_scopes
  in
  let own =
    own_bindings ~classes_by_file ~class_parent_paths ~file_funcs_index fi
    @ List.concat_map
        (fun (namespace_scope : Names.Module_qn.t) ->
          Common.SMap.fold
            (fun (name : string) (members : Func_info.t list Common.SMap.t)
                 (bindings : Scope_binding.positioned_binding list) ->
              object_binding_of ~pos:None ~parent_path:[] name members
              :: bindings)
            (Option.value
               (Common.SMap.find_opt (Names.Module_qn.to_string namespace_scope)
                  scope.pj_objects)
               ~default:Common.SMap.empty)
            [])
        own_modules
  in
  let imported, class_files, aliases =
    List.fold_left
      (fun ((imported : Scope_binding.positioned_binding list),
            (class_files : (Names.Class_name.t * Fpath.t) list),
            (aliases : (string * Names.Module_qn.t) list))
           (imp : import) ->
        match imp.im_role with
        | Role_reexports -> (imported, class_files, aliases)
        | Role_binds
        | Role_binds_and_reexports -> (
          let pos = Scope_binding.position_of_tok imp.im_tok in
          match (Imports.binding_of imp, imp.im_binds) with
          | Imports.Wildcard_from _, _
          | _, Binds_type -> (imported, class_files, aliases)
          | Imports.Named_binding { local; target }, Binds_module ->
            let bindings, files, _ =
              match module_value_of exports target with
              | Some (found : export_target) ->
                binding_of_export ~pos local found
              | None -> ([], [], [])
            in
            (bindings @ imported, files @ class_files,
             (local, target) :: aliases)
          | Imports.Named_binding { local; target }, Binds_module_with_default
            ->
            (* The local is no module value: the helper returns the module
               or an object around it. *)
            let default, files =
              match
                ( Common.SMap.mem (Names.Module_qn.to_string target)
                    exports.es_modules,
                  module_value_of exports target )
              with
              | true, (Some _ | None) -> (Func_lookup.Default_export, [])
              | false, Some (found : export_target) ->
                let bindings, files, _ = binding_of_export ~pos local found in
                ( Func_lookup.Default_value
                    (List.concat_map
                       (fun (binding : Scope_binding.positioned_binding) ->
                         binding.Scope_binding.pb_kinds)
                       bindings),
                  files )
              | false, None -> (Func_lookup.Default_module, [])
            in
            ({ Scope_binding.pb_pos = pos; pb_name = local; pb_parent_path = [];
               pb_kinds =
                 [ Func_lookup.Scope_module_with_default
                     { module_qn = target; default } ] }
             :: imported,
             files @ class_files, (local, target) :: aliases)
          | Imports.Named_binding { local; target },
            (Binds_any | Binds_function | Binds_constant) -> (
            match export_of_target exports target with
            | None -> (imported, class_files, aliases)
            | Some (found : export_target) ->
              let bindings, files, module_aliases =
                binding_of_export ~pos local found
              in
              (bindings @ imported, files @ class_files,
               module_aliases @ aliases))))
      ([], [], []) fi.fi_imports
  in
  (* Filled in source order, so the head of a dotted target ([Svc] of
     [import S = Svc.Inner]) is read from the aliases that the imports
     above it bound. *)
  let module_aliases : (string, Names.Module_qn.t) Hashtbl.t =
    Hashtbl.create (List.length aliases)
  in
  List.iter
    (fun ((local : string), (target : Names.Module_qn.t)) ->
      Hashtbl.replace module_aliases local
        (match Names.Module_qn.parts target with
         | head :: (_ :: _ as rest) -> (
           match Hashtbl.find_opt module_aliases head with
           | Some (bound : Names.Module_qn.t) ->
             Names.Module_qn.of_parts (Names.Module_qn.parts bound @ rest)
           | None -> target)
         | []
         | [ _ ] -> target))
    (List.rev aliases);
  let bound_before =
    Scope_binding.bindings_of_positioned (own @ List.rev imported)
  in
  let alias_bindings =
    List.filter_map
      (fun (((name : string), (target : string), (pos : Pos.t option))) ->
        if String.equal name target then None
        else
          match Common.SMap.find_opt target bound_before with
          | None -> None
          | Some (entries : Func_lookup.scope_entry list) ->
            Some
              { Scope_binding.pb_pos = pos; pb_name = name;
                pb_parent_path = [];
                pb_kinds =
                  List.map
                    (fun (entry : Func_lookup.scope_entry) ->
                      entry.Func_lookup.kind)
                    entries })
      (alias_rows fi)
  in
  let bound =
    Scope_binding.bindings_of_positioned
      (own @ List.rev imported @ alias_bindings)
  in
  { fb_scope =
      (if Common.SMap.mem (Fpath.to_string fi.fi_file) scope.pj_script_files
       then
         Common.SMap.union
           (fun _ (own : Func_lookup.scope_entry list) _ -> Some own)
           bound scope.pj_scripts
       else bound);
    fb_class_files = class_files;
    fb_module_aliases = module_aliases;
    fb_own_modules = own_modules }
