generate:
    @echo "Generating code for material book"
    fvm dart run build_runner build -d

build-web:
    fvm flutter build web --release --no-tree-shake-icons

deploy: build-web
    npx --yes wrangler deploy
