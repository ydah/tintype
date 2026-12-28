(* Count the items in a list *)
let rec length (items : 'a list) =
  match items with
  | [] -> 0
  | _ :: rest -> 1 + length rest

let () = Printf.printf "%d\n" (length [1; 2; 3])
