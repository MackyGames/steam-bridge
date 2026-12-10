## What and why

<!-- One or two sentences. Link the issue: "Closes #N" or "Part of #N". -->

## Checklist

- [ ] `ctest --test-dir build --output-on-failure` green (or `tools/macky probar`)
- [ ] Touched GPU: also green with `MTL_DEBUG_LAYER=1` (0 validation errors) and `MACKY_GPU_LEGACY=1`
- [ ] Changed the MSL the translator emits: bumped `kTranslatorVersion` (or `kIrVersion` for `macky::ir`)
- [ ] New reusable symptom: row added to `macky-core/docs/sintomas.md`
- [ ] Something a game asked for: hash and `ctest` result told to that game (issue comment)
- [ ] Tested how: [ ] `ctest` / headless GPU only  [ ] in the packaged `.app` (say what you checked)
- [ ] No `.dylib`, game files, keys, tokens or personal data in the diff

<!-- Not applicable items: strike them with ~~ ~~ instead of deleting them. -->
