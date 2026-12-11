import 'indent.dart';

void render() {
  // ruleid: join-separator-taints-result
  sink(indent(["a", "b"], source()));
  // ok: join-separator-taints-result
  sink(indent(["a", "b"], "  "));
}
