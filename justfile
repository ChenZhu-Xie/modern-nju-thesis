set shell := ["pwsh", "-NoProfile", "-Command"]

compiler := "../typst-zed-sumatra/.tools/tinymist.exe"
section-compiler := env_var_or_default("TYPST_SECTION_COMPILER", "../typst-zed-sumatra/.runtime/reference-repos/compiler/typst.exe")

pilot:
    New-Item -ItemType Directory -Force 'migration-pilot/build' | Out-Null
    & '{{compiler}}' compile --root . --font-path fonts migration-pilot/main.typ migration-pilot/build/pilot.pdf

pilot-check:
    python migration-pilot/check_pdf.py migration-pilot/build/pilot.pdf

pilot-test:
    python migration-pilot/validate.py --compiler '{{compiler}}'

section-prepare:
    python migration-section/prepare.py

section:
    New-Item -ItemType Directory -Force 'migration-section/build' | Out-Null
    & '{{section-compiler}}' compile --root . --font-path fonts migration-section/main.typ migration-section/build/section.pdf

section-test:
    python migration-section/validate.py --compiler '{{section-compiler}}'
