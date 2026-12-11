export function Widget() {}

const value = source();
// ruleid: prototype-class-keeps-top-level-code-between
sink(value);

Widget.prototype.render = function () {
  return "<div/>";
};
