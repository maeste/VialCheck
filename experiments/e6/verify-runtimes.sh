#!/bin/bash
set -euo pipefail
OUT="$1"
JARS="$2"

RUNTIME_JAR="$JARS/runtime-1.3.1.jar"
WASM_JAR="$JARS/wasm-1.3.1.jar"

missing=0
for jar in "$RUNTIME_JAR" "$WASM_JAR"; do
  if [ ! -f "$jar" ]; then
    echo "missing required JAR: $(basename "$jar")" >&2
    missing=1
  fi
done
if [ "$missing" -ne 0 ]; then
  exit 1
fi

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
JAVA_OUT="$(java -cp "$RUNTIME_JAR:$WASM_JAR" "$JAVA_SRC" "$WASM")"
printf '%s\n' "$JAVA_OUT" | tee "$OUT/endive.stdout"
[ "$JAVA_OUT" = "7" ]

if command -v sha256sum >/dev/null 2>&1; then
  sha256sum "$WASM" | tee "$OUT/module.sha256"
elif command -v shasum >/dev/null 2>&1; then
  shasum -a 256 "$WASM" | tee "$OUT/module.sha256"
else
  echo "no sha256 tool available (sha256sum or shasum)" >&2
  exit 1
fi
