import { Compiler, Runner, precompile, start } from "./compiler";

export function go() {
  const env = { Compiler: Compiler };
  precompile(source(), env);
}

export function goRunner() {
  start(source(), { Runner: Runner });
}
