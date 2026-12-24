(* ======================================== *)
(* THE WEB MACHINE X                        *)
(* OCAML SYSTEM MODULE                      *)
(* ======================================== *)

let project_name = "THE WEB MACHINE X"
let project_version = "0.4"
let developer = "Exanumetric"

let languages = [
  "HTML";
  "CSS";
  "JavaScript";
  "TypeScript";
  "BASIC";
  "Perl";
  "OCaml";
  "Racket";
  "Haxe";
]

let print_header () =
  print_endline "================================";
  print_endline project_name;
  print_endline "OCAML SYSTEM MODULE";
  print_endline "================================"

let print_project_info () =
  Printf.printf "Project: %s\n" project_name;
  Printf.printf "Version: %s\n" project_version;
  Printf.printf "Developer: %s\n" developer

let print_languages () =
  List.iter
    (fun language -> print_endline language)
    languages
let () =
  print_header ();
  print_project_info ();
  print_endline "\nRegistered language examples:";
  print_languages ();
  print_endline "\nOCaml module initialized."
