import net from "net";
export function ping(address) {
  return new Promise(function (resolve) {
    const socket = new net.Socket();
    socket.on("data", function () {
      address = "10.0.0.1";
      resolve(address);
    });
  });
}
