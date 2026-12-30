// Runs the chess engine for the offline coach. The page sends the line on which
// the two talk (lib/offline/device_web.dart); the engine itself only knows
// messages to and from whoever started it.
let line;
self.onmessage = ({ ports }) => {
  line = ports[0];
  self.onmessage = null;
  self.postMessage = (text) => line.postMessage(text);
  // Its script looks here for its program, and then sets `onmessage`.
  importScripts('stockfish-19-lite-single.js');
  const engine = self.onmessage;
  line.onmessage = ({ data }) => engine({ data });
};
