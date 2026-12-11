import { Compiler } from "./compiler";

export function run(node) {
  new Compiler().visitNode(node, source());
}
