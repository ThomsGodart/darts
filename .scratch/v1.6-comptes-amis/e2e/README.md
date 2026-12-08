Run: `flutter build web --release`, serve `build/web` (`npx http-server build/web -p 8765`), then
`NODE_PATH=<dir with playwright-core> node flows.cjs [fr|en|all] [size|all] [flow]` (system Chrome, `channel: 'chrome'`).
