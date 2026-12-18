import Lake
open Lake DSL

package «curia» where
  version := v!"0.1.0"

lean_lib Curia

lean_exe curia where
  root := `Main
