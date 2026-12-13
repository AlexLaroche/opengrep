import net from "net";
export function ping(address) {
  return new Promise(function (resolve) {
    const socket = new net.Socket();
    socket.on("connect", function () {
      socket.on("data", function () {
        resolve(address);
      });
    });
  });
}
