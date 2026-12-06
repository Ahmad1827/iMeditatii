// Runs compiled C++ programs (WebAssembly + WASI) with the given input, one
// at a time. It stays up between runs; the page stops it if a run takes too
// long and starts a new one.
//   in:  {module, stdin, file}   module: a compiled WebAssembly.Module
//        file: a problem with files: stdin goes in <file>.in in the program's
//        folder (in memory) and the keyboard is empty
//   out: {stdout, stderr, exit, seconds}, and with file: {file} (what it wrote
//        in <file>.out, null if it didn't create it)
import { WASI, File, OpenFile, ConsoleStdout, PreopenDirectory, WASIProcExit, wasi as W } from 'https://cdn.jsdelivr.net/npm/@bjorn3/browser_wasi_shim@0.4.2/dist/index.js';

const LIMIT = 4 << 20; // keep at most 4 MB of output

// The screen, told to the program as a file rather than a terminal: the C
// library then writes it in blocks instead of line by line, as with a judge's
// pipe (a program printing many lines runs about 2.5 times faster).
class Output extends ConsoleStdout {
  fd_fdstat_get() {
    const s = new W.Fdstat(W.FILETYPE_REGULAR_FILE, 0);
    s.fs_rights_base = BigInt(W.RIGHTS_FD_WRITE);
    return { ret: 0, fdstat: s };
  }
  fd_filestat_get() {
    return { ret: 0, filestat: new W.Filestat(this.ino, W.FILETYPE_REGULAR_FILE, 0n) };
  }
}

const decoder = new TextDecoder();
function text(s) {
  const all = new Uint8Array(s.size);
  let at = 0;
  for (const b of s.parts) { all.set(b, at); at += b.length; }
  return decoder.decode(all);
}

onmessage = async (e) => {
  const { module, stdin, file } = e.data;
  const sink = () => {
    const parts = [];
    const s = {
      parts,
      size: 0,
      write: (b) => { if (s.size < LIMIT) { parts.push(b.slice()); s.size += b.length; } },
    };
    return s;
  };
  const out = sink(), err = sink();
  const enc = new TextEncoder();
  const dir = file ? new PreopenDirectory('.', new Map([[`${file}.in`, new File(enc.encode(stdin))]])) : null;
  const wasi = new WASI(
    ['main'],
    [],
    [
      new OpenFile(new File(file ? new Uint8Array() : enc.encode(stdin))),
      new Output(out.write),
      new ConsoleStdout(err.write), // stderr: unbuffered, as always
      ...(dir ? [dir] : []),
    ],
    { debug: false },
  );
  const t = performance.now();
  let exit = 0;
  try {
    const inst = await WebAssembly.instantiate(module, { wasi_snapshot_preview1: wasi.wasiImport });
    exit = wasi.start(inst);
  } catch (x) {
    if (x instanceof WASIProcExit) {
      exit = x.code;
    } else {
      exit = -1;
      err.write(new TextEncoder().encode(`\n${x && x.message ? x.message : x}`)); // a crash: out of bounds, abort...
    }
  }
  const written = dir?.dir.contents.get(`${file}.out`);
  postMessage({
    stdout: text(out),
    stderr: text(err).trim(),
    exit,
    seconds: (performance.now() - t) / 1000,
    ...(file ? { file: written instanceof File ? new TextDecoder().decode(written.data) : null } : {}),
  });
};
