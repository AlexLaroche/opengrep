import { ApplyOps, IndexOps, CallOps } from "./ops";
export function go() {
  new ApplyOps().run({ name: "literal", args: [source()] });
  new IndexOps().dispatch("literal", source());
  new CallOps().forward("literal", source());
}
