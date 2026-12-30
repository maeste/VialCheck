#!/bin/bash
set -euo pipefail
OUT="$1"
JARS="$2"
mkdir -p "$OUT"
WAT="$OUT/smoke.wat"
WASM="$OUT/smoke.wasm"
cat > "$WAT" <<'EOF'
(module (func (export "smoke") (result i32) i32.const 7))
EOF
wasm-tools parse "$WAT" -o "$WASM"
wasm-tools validate "$WASM"
WASMTIME_OUT="$(wasmtime run --invoke smoke "$WASM")"
printf '%s\n' "$WASMTIME_OUT" | tee "$OUT/wasmtime.stdout"
[ "$WASMTIME_OUT" = "7" ]
JAVA_SRC="$OUT/SmokeCheck.java"
cat > "$JAVA_SRC" <<'EOF'
import run.endive.wasm.Parser;
import run.endive.runtime.Instance;
import java.nio.file.Path;

public class SmokeCheck {
  public static void main(String[] args) throws Exception {
    var instance = Instance.builder(Parser.parse(Path.of(args[0]))).build();
    var result = instance.export("smoke").apply();
    if (result.length != 1 || result[0] != 7) {
      throw new IllegalStateException("unexpected result: " + java.util.Arrays.toString(result));
    }
    System.out.println(result[0]);
  }
}
EOF
JAVA_OUT="$(java -cp "$JARS/runtime-1.3.1.jar:$JARS/wasm-1.3.1.jar" "$JAVA_SRC" "$WASM")"
printf '%s\n' "$JAVA_OUT" | tee "$OUT/endive.stdout"
[ "$JAVA_OUT" = "7" ]
sha256sum "$WASM" | tee "$OUT/module.sha256"
