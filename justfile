set shell := ["pwsh", "-NoProfile", "-Command"]

compiler := "../typst-zed-sumatra/.tools/tinymist.exe"

pilot:
    New-Item -ItemType Directory -Force 'migration-pilot/build' | Out-Null
    & '{{compiler}}' compile --root . --font-path fonts migration-pilot/main.typ migration-pilot/build/pilot.pdf

pilot-check:
    python migration-pilot/check_pdf.py migration-pilot/build/pilot.pdf

pilot-test:
    python migration-pilot/validate.py --compiler '{{compiler}}'
