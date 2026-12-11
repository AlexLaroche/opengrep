var generate = require("./generate");

exports.compile = function (alt) {
  (alt ?? generate)({ pretty: source(), doctype: "html" });
};
